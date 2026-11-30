// Package shifts lets coordinators offer shifts (šichty) to craftsmen of
// their network (increment 1.4d). The system offers work, it never assigns
// it: a new shift is offered (C1); acceptance, release and the freeze to
// firm belong to the craftsman app (1.5). Every change is audited (A12).
package shifts

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"regexp"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Statuses a coordinator acts on.
const (
	Offered   = "offered"
	Cancelled = "cancelled"
)

var (
	kinds     = map[string]bool{"micro": true, "half": true, "day": true, "block_day": true}
	clock     = regexp.MustCompile(`^([01][0-9]|2[0-3]):[0-5][0-9]$`)
	editable  = map[string]bool{"offered": true, "declined": true, "released": true}                             // nobody holds it
	cancellab = map[string]bool{"offered": true, "held": true, "firm": true, "declined": true, "released": true} // not started
)

// Service implements shifts.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
}

// Shift is a shift as the workspace sees it.
type Shift struct {
	ID, ProjectID          uuid.UUID
	NodeID                 *uuid.UUID
	NodeTitle              string
	ProviderID, MemberID   uuid.UUID
	MemberName             string
	PlannedDate            time.Time
	WindowStart, WindowEnd string
	Kind, TaskSummary      string
	Tasks                  []string
	Status                 string
	FirmAt                 *time.Time
	ReleaseReason          *string
	// Presence: times only (plan 12).
	CheckInAt, CheckOutAt *time.Time
	CheckInVerified       *bool
	CreatedAt             time.Time
}

func shift(r db.GetShiftRow) (Shift, error) {
	out := Shift{ID: r.ID, ProjectID: r.ProjectID, NodeID: r.NodeID, NodeTitle: r.NodeTitle, ProviderID: r.ProviderID,
		MemberID: r.MemberID, MemberName: r.MemberName, PlannedDate: r.PlannedDate, WindowStart: r.WindowStart,
		WindowEnd: r.WindowEnd, Kind: r.Kind, TaskSummary: r.TaskSummary, Status: r.Status, FirmAt: r.FirmAt,
		ReleaseReason: r.ReleaseReason, CheckInAt: r.CheckInAt, CheckOutAt: r.CheckOutAt,
		CheckInVerified: r.CheckInVerified, CreatedAt: r.CreatedAt}
	if err := json.Unmarshal(r.Tasks, &out.Tasks); err != nil {
		return out, fmt.Errorf("tasks: %w", err)
	}
	return out, nil
}

func get(ctx context.Context, q *db.Queries, orgID, projectID, id uuid.UUID) (Shift, error) {
	r, err := q.GetShift(ctx, db.GetShiftParams{OrgID: orgID, ProjectID: projectID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return Shift{}, apperr.NotFound
	} else if err != nil {
		return Shift{}, fmt.Errorf("shift: %w", err)
	}
	return shift(r)
}

func project(ctx context.Context, q *db.Queries, orgID, projectID uuid.UUID) error {
	if _, err := q.GetProject(ctx, db.GetProjectParams{OrgID: orgID, ID: projectID}); errors.Is(err, pgx.ErrNoRows) {
		return apperr.NotFound
	} else if err != nil {
		return fmt.Errorf("project: %w", err)
	}
	return nil
}

// List returns a job's shifts by day and time.
func (s *Service) List(ctx context.Context, userID, orgID, projectID uuid.UUID) ([]Shift, error) {
	var out []Shift
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		if err := project(ctx, q, orgID, projectID); err != nil {
			return err
		}
		rows, err := q.ListShifts(ctx, db.ListShiftsParams{OrgID: orgID, ProjectID: projectID})
		if err != nil {
			return fmt.Errorf("shifts: %w", err)
		}
		for _, r := range rows {
			x, err := shift(db.GetShiftRow(r))
			if err != nil {
				return err
			}
			out = append(out, x)
		}
		return nil
	})
	return out, err
}

// Input is a new shift.
type Input struct {
	NodeID                 *uuid.UUID
	ProviderID             uuid.UUID
	MemberID               *uuid.UUID
	PlannedDate            time.Time
	WindowStart, WindowEnd string
	Kind, TaskSummary      string
	Tasks                  []string
}

func checkWindow(from, to string) error {
	if !clock.MatchString(from) || !clock.MatchString(to) || to <= from {
		return apperr.New(http.StatusBadRequest, "invalid_window")
	}
	return nil
}

func cleanTasks(in []string) ([]byte, []string, error) {
	out := make([]string, 0, len(in))
	for _, t := range in {
		if t = strings.TrimSpace(t); t != "" {
			if len([]rune(t)) > 200 {
				return nil, nil, apperr.New(http.StatusBadRequest, "invalid_task")
			}
			out = append(out, t)
		}
	}
	if len(out) > 50 {
		return nil, nil, apperr.New(http.StatusBadRequest, "too_many_tasks")
	}
	b, err := json.Marshal(out)
	return b, out, err
}

func crew(ctx context.Context, q *db.Queries, orgID, providerID uuid.UUID, memberID *uuid.UUID) (uuid.UUID, error) {
	id, err := q.CrewMember(ctx, db.CrewMemberParams{OrgID: orgID, ProviderID: providerID, MemberID: memberID})
	if errors.Is(err, pgx.ErrNoRows) {
		return id, apperr.New(http.StatusBadRequest, "unknown_member")
	} else if err != nil {
		return id, fmt.Errorf("crew: %w", err)
	}
	return id, nil
}

func nodeOf(ctx context.Context, q *db.Queries, projectID uuid.UUID, nodeID *uuid.UUID) error {
	if nodeID == nil {
		return nil
	}
	ok, err := q.NodeInProject(ctx, db.NodeInProjectParams{ProjectID: projectID, ID: *nodeID})
	if err != nil {
		return fmt.Errorf("node: %w", err)
	}
	if !ok {
		return apperr.New(http.StatusBadRequest, "unknown_node")
	}
	return nil
}

type record struct {
	ID uuid.UUID `json:"id"`
}

// Create offers a shift to a member of a crew in the workspace's network.
func (s *Service) Create(ctx context.Context, userID, orgID, projectID uuid.UUID, key string, in Input) (Shift, error) {
	if !kinds[in.Kind] {
		return Shift{}, apperr.New(http.StatusBadRequest, "invalid_kind")
	}
	if err := checkWindow(in.WindowStart, in.WindowEnd); err != nil {
		return Shift{}, err
	}
	summary := strings.TrimSpace(in.TaskSummary)
	if len([]rune(summary)) > 500 {
		return Shift{}, apperr.New(http.StatusBadRequest, "invalid_task_summary")
	}
	tasks, list, err := cleanTasks(in.Tasks)
	if err != nil {
		return Shift{}, err
	}
	scope := idem.UserScope(userID, "shift.create:"+projectID.String())
	reqHash := auth.Hash(fmt.Sprintf("%v|%s|%v|%s|%s|%s|%s|%s|%s", in.NodeID, in.ProviderID, in.MemberID,
		in.PlannedDate.Format(time.DateOnly), in.WindowStart, in.WindowEnd, in.Kind, summary, tasks))
	var out Shift
	err = app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if err := project(ctx, q, orgID, projectID); err != nil {
			return err
		}
		var rec record
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec); err != nil {
			return err
		} else if replay {
			out, err = get(ctx, q, orgID, projectID, rec.ID)
			return err
		}
		if err := nodeOf(ctx, q, projectID, in.NodeID); err != nil {
			return err
		}
		member, err := crew(ctx, q, orgID, in.ProviderID, in.MemberID)
		if err != nil {
			return err
		}
		id, err := q.InsertShift(ctx, db.InsertShiftParams{OrgID: orgID, ProjectID: projectID, NodeID: in.NodeID,
			ProviderID: in.ProviderID, MemberID: member, PlannedDate: in.PlannedDate, WindowStart: in.WindowStart,
			WindowEnd: in.WindowEnd, Kind: in.Kind, TaskSummary: summary, Tasks: tasks})
		if err != nil {
			return fmt.Errorf("insert shift: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "shift", EntityID: &id, Action: "shift.create",
			Diff: map[string]any{"project_id": projectID, "node_id": in.NodeID, "provider_id": in.ProviderID, "member_id": member,
				"planned_date": in.PlannedDate.Format(time.DateOnly), "window": in.WindowStart + "-" + in.WindowEnd,
				"kind": in.Kind, "tasks": len(list), "status": Offered}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		if out, err = get(ctx, q, orgID, projectID, id); err != nil {
			return err
		}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, record{ID: id}, s.Now())
	})
	return out, err
}

// Patch changes a shift; nil fields stay.
type Patch struct {
	NodeID                 *uuid.UUID
	ClearNode              bool
	ProviderID, MemberID   *uuid.UUID
	PlannedDate            *time.Time
	WindowStart, WindowEnd *string
	Kind, TaskSummary      *string
	Tasks                  []string // nil keeps
	Cancel                 bool
	Reason                 string
}

func (p Patch) changes() bool {
	return p.NodeID != nil || p.ClearNode || p.ProviderID != nil || p.MemberID != nil || p.PlannedDate != nil ||
		p.WindowStart != nil || p.WindowEnd != nil || p.Kind != nil || p.TaskSummary != nil || p.Tasks != nil
}

// Update changes a shift nobody holds, offers it again, or cancels it. A
// declined or released shift that changes goes back to offered (C3: it can
// be filled again). Repeating a patch changes nothing more.
func (s *Service) Update(ctx context.Context, userID, orgID, projectID, shiftID uuid.UUID, p Patch) (Shift, error) {
	if p.Cancel && p.changes() {
		return Shift{}, apperr.New(http.StatusBadRequest, "cancel_alone")
	}
	reason := strings.TrimSpace(p.Reason)
	if p.Cancel && (reason == "" || len([]rune(reason)) > 500) {
		return Shift{}, apperr.New(http.StatusBadRequest, "reason_required")
	}
	var out Shift
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		cur, err := q.LockShift(ctx, db.LockShiftParams{OrgID: orgID, ProjectID: projectID, ID: shiftID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("lock shift: %w", err)
		}
		next := db.UpdateShiftParams{OrgID: orgID, ID: shiftID, NodeID: cur.NodeID, ProviderID: cur.ProviderID,
			MemberID: cur.MemberID, PlannedDate: cur.PlannedDate, WindowStart: cur.WindowStart, WindowEnd: cur.WindowEnd,
			Kind: cur.Kind, TaskSummary: cur.TaskSummary, Tasks: cur.Tasks, Status: cur.Status,
			ReleaseReason: cur.ReleaseReason}
		diff := map[string]any{}
		action := "shift.update"
		switch {
		case p.Cancel:
			if cur.Status == Cancelled {
				break
			}
			if !cancellab[cur.Status] {
				return apperr.New(http.StatusConflict, "shift_started")
			}
			next.Status, diff["status"], diff["reason"] = Cancelled, []any{cur.Status, Cancelled}, reason
			action = "shift.cancel"
		case p.changes():
			if !editable[cur.Status] {
				return apperr.New(http.StatusConflict, "shift_held")
			}
			if err := s.apply(ctx, q, orgID, projectID, cur, &next, p, diff); err != nil {
				return err
			}
			if len(diff) > 0 && cur.Status != Offered {
				next.Status, diff["status"], action = Offered, []any{cur.Status, Offered}, "shift.reoffer"
				next.ReleaseReason = nil
			}
		}
		if len(diff) > 0 {
			if err := q.UpdateShift(ctx, next); err != nil {
				return fmt.Errorf("update shift: %w", err)
			}
			if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "shift", EntityID: &shiftID,
				Action: action, Diff: diff}); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
		}
		out, err = get(ctx, q, orgID, projectID, shiftID)
		return err
	})
	return out, err
}

func (s *Service) apply(ctx context.Context, q *db.Queries, orgID, projectID uuid.UUID, cur db.LockShiftRow,
	next *db.UpdateShiftParams, p Patch, diff map[string]any) error {
	if p.ClearNode {
		next.NodeID = nil
	}
	if p.NodeID != nil {
		if err := nodeOf(ctx, q, projectID, p.NodeID); err != nil {
			return err
		}
		next.NodeID = p.NodeID
	}
	if !sameID(next.NodeID, cur.NodeID) {
		diff["node_id"] = []any{cur.NodeID, next.NodeID}
	}
	if p.ProviderID != nil || p.MemberID != nil {
		provider := cur.ProviderID
		if p.ProviderID != nil {
			provider = *p.ProviderID
		}
		member := p.MemberID
		if member == nil && provider == cur.ProviderID {
			member = &cur.MemberID
		}
		m, err := crew(ctx, q, orgID, provider, member)
		if err != nil {
			return err
		}
		next.ProviderID, next.MemberID = provider, m
		if m != cur.MemberID {
			diff["member_id"] = []any{cur.MemberID, m}
		}
		if provider != cur.ProviderID {
			diff["provider_id"] = []any{cur.ProviderID, provider}
		}
	}
	if p.PlannedDate != nil && !p.PlannedDate.Equal(cur.PlannedDate) {
		next.PlannedDate = *p.PlannedDate
		diff["planned_date"] = []any{cur.PlannedDate.Format(time.DateOnly), p.PlannedDate.Format(time.DateOnly)}
	}
	if p.WindowStart != nil {
		next.WindowStart = *p.WindowStart
	}
	if p.WindowEnd != nil {
		next.WindowEnd = *p.WindowEnd
	}
	if err := checkWindow(next.WindowStart, next.WindowEnd); err != nil {
		return err
	}
	if next.WindowStart != cur.WindowStart || next.WindowEnd != cur.WindowEnd {
		diff["window"] = []any{cur.WindowStart + "-" + cur.WindowEnd, next.WindowStart + "-" + next.WindowEnd}
	}
	if p.Kind != nil && *p.Kind != cur.Kind {
		if !kinds[*p.Kind] {
			return apperr.New(http.StatusBadRequest, "invalid_kind")
		}
		next.Kind, diff["kind"] = *p.Kind, []any{cur.Kind, *p.Kind}
	}
	if p.TaskSummary != nil {
		t := strings.TrimSpace(*p.TaskSummary)
		if len([]rune(t)) > 500 {
			return apperr.New(http.StatusBadRequest, "invalid_task_summary")
		}
		if t != cur.TaskSummary {
			next.TaskSummary, diff["task_summary"] = t, true
		}
	}
	if p.Tasks != nil {
		b, list, err := cleanTasks(p.Tasks)
		if err != nil {
			return err
		}
		var old []string
		if err := json.Unmarshal(cur.Tasks, &old); err != nil {
			return fmt.Errorf("tasks: %w", err)
		}
		if strings.Join(old, "\x00") != strings.Join(list, "\x00") {
			next.Tasks, diff["tasks"] = b, len(list)
		}
	}
	return nil
}

func sameID(a, b *uuid.UUID) bool {
	return (a == nil && b == nil) || (a != nil && b != nil && *a == *b)
}
