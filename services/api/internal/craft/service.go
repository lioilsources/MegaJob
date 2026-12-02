// Package craft is the craftsman's side of shifts (increment 1.5a): one
// list across every workspace (B2), take or decline an offer, release a
// taken shift, the freeze from held to firm, and what coordinators may see
// of the craftsman's other work.
//
// A craftsman is not a member of the workspaces that offer them work, so
// this package runs as system code and filters every query by the caller.
package craft

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"
	_ "time/tzdata" // Europe/Prague on minimal images

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"
	"github.com/lioilsources/ol1n_platform_kit/storage"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Prague is the time zone of shift dates and windows.
var Prague = mustZone("Europe/Prague")

func mustZone(name string) *time.Location {
	l, err := time.LoadLocation(name)
	if err != nil {
		panic(err)
	}
	return l
}

// Service implements the craftsman's side.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
	// Blob keeps the photos (increment 1.7).
	Blob storage.Blob
}

// Shift is a shift as its craftsman sees it.
type Shift struct {
	ID, WorkspaceID         uuid.UUID
	WorkspaceName           string
	ProjectTitle, NodeTitle string
	AddressText, AccessNote *string // once the shift is taken
	PlannedDate             time.Time
	WindowStart, WindowEnd  string
	Kind, TaskSummary       string
	Tasks                   []string
	Status                  string
	FreezeAt                time.Time
	FirmAt                  *time.Time
}

// taken: the craftsman has said yes, so the place is theirs to know.
var taken = map[string]bool{"held": true, "firm": true, "en_route": true, "checked_in": true, "checked_out": true}

func shift(r db.CraftShiftsRow) (Shift, error) {
	out := Shift{ID: r.ID, WorkspaceID: r.OrgID, WorkspaceName: r.WorkspaceName, ProjectTitle: r.ProjectTitle,
		NodeTitle: r.NodeTitle, PlannedDate: r.PlannedDate, WindowStart: r.WindowStart, WindowEnd: r.WindowEnd,
		Kind: r.Kind, TaskSummary: r.TaskSummary, Status: r.Status, FreezeAt: r.FreezeAt, FirmAt: r.FirmAt}
	if taken[r.Status] {
		out.AddressText, out.AccessNote = &r.AddressText, &r.AccessNote
	}
	if err := json.Unmarshal(r.Tasks, &out.Tasks); err != nil {
		return out, fmt.Errorf("tasks: %w", err)
	}
	return out, nil
}

// Range is the default list window: today and two weeks on.
func (s *Service) Range(from, to *time.Time) (time.Time, time.Time, error) {
	f := s.Now().In(Prague)
	f = time.Date(f.Year(), f.Month(), f.Day(), 0, 0, 0, 0, time.UTC)
	if from != nil {
		f = *from
	}
	t := f.AddDate(0, 0, 14)
	if to != nil {
		t = *to
	}
	if t.Before(f) || t.Sub(f) > 62*24*time.Hour {
		return f, t, apperr.New(http.StatusBadRequest, "invalid_range")
	}
	return f, t, nil
}

// Shifts lists the caller's shifts across all workspaces.
func (s *Service) Shifts(ctx context.Context, userID uuid.UUID, from, to *time.Time) ([]Shift, error) {
	f, t, err := s.Range(from, to)
	if err != nil {
		return nil, err
	}
	rows, err := db.New(s.Pool).CraftShifts(ctx, db.CraftShiftsParams{UserID: userID, FromDate: f, ToDate: t})
	if err != nil {
		return nil, fmt.Errorf("shifts: %w", err)
	}
	out := make([]Shift, 0, len(rows))
	for _, r := range rows {
		x, err := shift(r)
		if err != nil {
			return nil, err
		}
		out = append(out, x)
	}
	return out, nil
}

// step runs one transition of the caller's shift: the assigned member or
// the crew's lead. Other shifts look missing.
func (s *Service) step(ctx context.Context, userID, shiftID uuid.UUID, fn func(q *db.Queries, tx pgx.Tx, cur db.LockCraftShiftRow, now time.Time) error) (Shift, error) {
	var out Shift
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		cur, err := q.LockCraftShift(ctx, db.LockCraftShiftParams{ID: shiftID, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("lock shift: %w", err)
		}
		if err := fn(q, tx, cur, s.Now()); err != nil {
			return err
		}
		r, err := q.CraftShift(ctx, db.CraftShiftParams{ID: shiftID, UserID: userID})
		if err != nil {
			return fmt.Errorf("shift: %w", err)
		}
		out, err = shift(db.CraftShiftsRow(r))
		return err
	})
	return out, err
}

func record(ctx context.Context, tx pgx.Tx, userID uuid.UUID, cur db.LockCraftShiftRow, action string, diff map[string]any) error {
	if err := audit.Record(ctx, tx, audit.Event{OrgID: &cur.OrgID, Entity: "shift", EntityID: &cur.ID, Action: action,
		Diff: diff, ActorID: &userID}); err != nil {
		return fmt.Errorf("audit: %w", err)
	}
	return nil
}

// notify tells the workspace's owners and coordinators.
func notify(ctx context.Context, q *db.Queries, cur db.LockCraftShiftRow, typ string, now time.Time, extra map[string]any) error {
	ids, err := q.Managers(ctx, cur.OrgID)
	if err != nil {
		return fmt.Errorf("managers: %w", err)
	}
	return notifyUsers(ctx, q, cur, ids, typ, now, extra)
}

// notifyUsers stores one notification of the shift for each user.
func notifyUsers(ctx context.Context, q *db.Queries, cur db.LockCraftShiftRow, ids []uuid.UUID, typ string, now time.Time, extra map[string]any) error {
	payload := map[string]any{"shift_id": cur.ID, "project_id": cur.ProjectID, "member": cur.DisplayName,
		"planned_date": cur.PlannedDate.Format(time.DateOnly)}
	for k, v := range extra {
		payload[k] = v
	}
	b, err := json.Marshal(payload)
	if err != nil {
		return fmt.Errorf("payload: %w", err)
	}
	for _, id := range ids {
		if err := q.InsertNotification(ctx, db.InsertNotificationParams{UserID: id, OrgID: &cur.OrgID, Type: typ,
			Payload: b, CreatedAt: now}); err != nil {
			return fmt.Errorf("notification: %w", err)
		}
	}
	return nil
}

// Accept takes an offered shift: held, or firm right away when the freeze
// time has passed (C2). Taking it again answers the same.
func (s *Service) Accept(ctx context.Context, userID, shiftID uuid.UUID) (Shift, error) {
	return s.step(ctx, userID, shiftID, func(q *db.Queries, tx pgx.Tx, cur db.LockCraftShiftRow, now time.Time) error {
		switch {
		case cur.Status == "held" || cur.Status == "firm":
			return nil
		case cur.Status != "offered":
			return apperr.New(http.StatusConflict, "shift_not_offered")
		case !now.Before(cur.EndsAt):
			return apperr.New(http.StatusConflict, "shift_past")
		}
		next, firmAt := "held", (*time.Time)(nil)
		if !now.Before(cur.FreezeAt) {
			next, firmAt = "firm", &now
		}
		if err := q.SetShiftStatus(ctx, db.SetShiftStatusParams{ID: cur.ID, Status: next, FirmAt: firmAt}); err != nil {
			return fmt.Errorf("accept: %w", err)
		}
		return record(ctx, tx, userID, cur, "shift.accept", map[string]any{"status": []any{cur.Status, next}})
	})
}

// Decline turns an offer down. It has no effect on the craftsman beyond the
// audit record (C1); coordinators learn they need someone else.
func (s *Service) Decline(ctx context.Context, userID, shiftID uuid.UUID) (Shift, error) {
	return s.step(ctx, userID, shiftID, func(q *db.Queries, tx pgx.Tx, cur db.LockCraftShiftRow, now time.Time) error {
		switch cur.Status {
		case "declined":
			return nil
		case "offered":
		default:
			return apperr.New(http.StatusConflict, "shift_not_offered")
		}
		if err := q.SetShiftStatus(ctx, db.SetShiftStatusParams{ID: cur.ID, Status: "declined"}); err != nil {
			return fmt.Errorf("decline: %w", err)
		}
		if err := record(ctx, tx, userID, cur, "shift.decline", map[string]any{"status": []any{cur.Status, "declined"}}); err != nil {
			return err
		}
		return notify(ctx, q, cur, "shift_declined", now, nil)
	})
}

// Release gives a taken shift back: from held with one tap, from firm only
// with a reason. Coordinators are notified and can offer it again (C3).
func (s *Service) Release(ctx context.Context, userID, shiftID uuid.UUID, reason string) (Shift, error) {
	reason = strings.TrimSpace(reason)
	if len([]rune(reason)) > 500 {
		return Shift{}, apperr.New(http.StatusBadRequest, "invalid_reason")
	}
	return s.step(ctx, userID, shiftID, func(q *db.Queries, tx pgx.Tx, cur db.LockCraftShiftRow, now time.Time) error {
		switch cur.Status {
		case "released":
			return nil
		case "held":
		case "firm":
			if reason == "" {
				return apperr.New(http.StatusBadRequest, "reason_required")
			}
		default:
			return apperr.New(http.StatusConflict, "shift_not_taken")
		}
		var r *string
		if reason != "" {
			r = &reason
		}
		if err := q.SetShiftStatus(ctx, db.SetShiftStatusParams{ID: cur.ID, Status: "released", ReleaseReason: r}); err != nil {
			return fmt.Errorf("release: %w", err)
		}
		if err := record(ctx, tx, userID, cur, "shift.release", map[string]any{"status": []any{cur.Status, "released"},
			"reason": r}); err != nil {
			return err
		}
		return notify(ctx, q, cur, "shift_released", now, map[string]any{"was": cur.Status, "reason": r})
	})
}

// FreezeDue makes held shifts firm once their freeze time has come
// (window start minus the workspace's shift_freeze_hours). System code for
// the worker; repeating it changes nothing.
func (s *Service) FreezeDue(ctx context.Context, now time.Time) (int, error) {
	var n int
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		rows, err := db.New(tx).FreezeDue(ctx, now)
		if err != nil {
			return fmt.Errorf("freeze: %w", err)
		}
		for _, r := range rows {
			if err := audit.Record(ctx, tx, audit.Event{OrgID: &r.OrgID, Entity: "shift", EntityID: &r.ID,
				Action: "shift.firm", Diff: map[string]any{"status": []any{"held", "firm"}, "firm_at": now}}); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
		}
		n = len(rows)
		return nil
	})
	return n, err
}

// Privacy is what coordinators see of the craftsman's other work.
type Privacy struct {
	BusyVisible, ShareNetwork bool
}

// Privacy returns the caller's settings.
func (s *Service) Privacy(ctx context.Context, userID uuid.UUID) (Privacy, error) {
	r, err := db.New(s.Pool).MyPrivacy(ctx, userID)
	if err != nil {
		return Privacy{}, fmt.Errorf("privacy: %w", err)
	}
	return Privacy{BusyVisible: r.BusyVisible, ShareNetwork: r.ShareNetwork}, nil
}

// SetPrivacy changes the caller's settings in every crew they belong to.
func (s *Service) SetPrivacy(ctx context.Context, userID uuid.UUID, busy, share *bool) (Privacy, error) {
	if err := db.New(s.Pool).SetPrivacy(ctx, db.SetPrivacyParams{UserID: userID, BusyVisible: busy, ShareNetwork: share}); err != nil {
		return Privacy{}, fmt.Errorf("set privacy: %w", err)
	}
	return s.Privacy(ctx, userID)
}

// Busy is a slot of other work, without where or for whom.
type Busy struct {
	PlannedDate            time.Time
	WindowStart, WindowEnd string
}

// BusyElsewhere shows a workspace member when a craftsman of its network
// works for other workspaces, only as time and only if the craftsman
// allows it (B2).
func (s *Service) BusyElsewhere(ctx context.Context, userID, orgID, providerID uuid.UUID, from, to *time.Time) ([]Busy, error) {
	f, t, err := s.Range(from, to)
	if err != nil {
		return nil, err
	}
	err = app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		ok, err := q.InNetwork(ctx, db.InNetworkParams{OrgID: orgID, ProviderID: providerID})
		if err != nil {
			return fmt.Errorf("network: %w", err)
		}
		if !ok {
			return apperr.NotFound
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	rows, err := db.New(s.Pool).BusyElsewhere(ctx, db.BusyElsewhereParams{ProviderID: providerID, OrgID: orgID, FromDate: f, ToDate: t})
	if err != nil {
		return nil, fmt.Errorf("busy: %w", err)
	}
	out := make([]Busy, 0, len(rows))
	for _, r := range rows {
		out = append(out, Busy{PlannedDate: r.PlannedDate, WindowStart: r.WindowStart, WindowEnd: r.WindowEnd})
	}
	return out, nil
}

// lateAfterStart is how long after a window starts a missing check-in warns.
const lateAfterStart = 20 * time.Minute

// LateDue warns the coordinators of every shift still without a check-in 20
// minutes after its window started (A10), once per shift. System code for
// the worker; repeating it changes nothing.
func (s *Service) LateDue(ctx context.Context, now time.Time) (int, error) {
	var n int
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		rows, err := q.LateDue(ctx, now)
		if err != nil {
			return fmt.Errorf("late: %w", err)
		}
		for _, r := range rows {
			cur := db.LockCraftShiftRow{ID: r.ID, OrgID: r.OrgID, ProjectID: r.ProjectID, PlannedDate: r.PlannedDate,
				DisplayName: r.DisplayName}
			if err := audit.Record(ctx, tx, audit.Event{OrgID: &r.OrgID, Entity: "shift", EntityID: &r.ID,
				Action: "shift.late", Diff: map[string]any{"window_start": r.WindowStart, "after": lateAfterStart.String()}}); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
			if err := notify(ctx, q, cur, "shift_late", now, map[string]any{"window_start": r.WindowStart}); err != nil {
				return err
			}
		}
		n = len(rows)
		return nil
	})
	return n, err
}
