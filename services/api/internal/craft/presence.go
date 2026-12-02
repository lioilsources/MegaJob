package craft

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/contacts"
	"github.com/lioilsources/megajob/services/api/internal/db"
)

// Presence kinds (plan 12).
const (
	EnRoute  = "en_route"
	CheckIn  = "check_in"
	CheckOut = "check_out"
	Ping     = "ping"
)

// Capture is what the app sends. Lat and Lon exist only for the radius
// check: they are never stored, logged, audited or returned (hard rule 1).
// Do not add them to errors or log lines.
type Capture struct {
	Kind         string
	Lat, Lon     *float64
	AccuracyM    *int
	CapturedAt   time.Time
	MockLocation bool
}

// Presence is a verified event, without the place.
type Presence struct {
	ID, ShiftID            uuid.UUID
	Kind                   string
	CapturedAt, ReceivedAt time.Time
	Within                 *bool
	Bucket                 *string
	AccuracyM              *int
	LateSync, MockLocation bool
	AttestationOK          *bool
	ShiftStatus            string
}

const (
	// accuracySlack caps how much a poor fix widens the radius.
	accuracySlack = 100
	// nearMetres is the edge of the "near" bucket.
	nearMetres = 500
	// lateAfter marks a capture that waited in the app's queue.
	lateAfter = 10 * time.Minute
	// futureSkew is how far ahead of the server a device clock may be.
	futureSkew = 5 * time.Minute
)

// Verdict decides the radius check (plan "Ověření přítomnosti", steps 3–4).
func Verdict(metres float64, radius, accuracy int) (bool, string) {
	slack := min(max(accuracy, 0), accuracySlack)
	within := metres <= float64(radius+slack)
	switch {
	case within:
		return true, "in"
	case metres <= nearMetres:
		return false, "near"
	default:
		return false, "far"
	}
}

// rank orders the shift statuses that presence moves through; status only
// moves forward, so a late en_route never undoes a check-in.
var rank = map[string]int{"held": 0, "firm": 0, "en_route": 1, "checked_in": 2, "checked_out": 3}

var next = map[string]string{EnRoute: "en_route", CheckIn: "checked_in", CheckOut: "checked_out"}

func validCapture(c Capture) error {
	switch c.Kind {
	case EnRoute, CheckIn, CheckOut, Ping:
	default:
		return apperr.New(http.StatusBadRequest, "invalid_kind")
	}
	if c.Kind == EnRoute {
		return nil
	}
	if c.Lat == nil || c.Lon == nil {
		return apperr.New(http.StatusBadRequest, "position_required")
	}
	if math.IsNaN(*c.Lat) || math.IsNaN(*c.Lon) || math.Abs(*c.Lat) > 90 || math.Abs(*c.Lon) > 180 {
		return apperr.New(http.StatusBadRequest, "invalid_position")
	}
	if c.AccuracyM != nil && *c.AccuracyM < 0 {
		return apperr.New(http.StatusBadRequest, "invalid_accuracy")
	}
	return nil
}

// Record verifies and stores one capture of the caller's shift. The
// Idempotency-Key makes a retry from the app's queue answer the stored event.
func (s *Service) Record(ctx context.Context, userID, shiftID uuid.UUID, key string, c Capture) (Presence, error) {
	if err := validCapture(c); err != nil {
		return Presence{}, err
	}
	now := s.Now()
	if c.CapturedAt.After(now.Add(futureSkew)) {
		return Presence{}, apperr.New(http.StatusBadRequest, "captured_in_future")
	}
	var out Presence
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if done, err := replay(ctx, q, userID, shiftID, key, c.Kind); err != nil || done != nil {
			if done != nil {
				out = *done
			}
			return err
		}
		cur, err := q.LockCraftShift(ctx, db.LockCraftShiftParams{ID: shiftID, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("lock shift: %w", err)
		}
		// Only the craftsman on the shift reports being there.
		if cur.MemberUserID != userID {
			return apperr.New(http.StatusForbidden, "not_your_shift")
		}
		if _, ok := rank[cur.Status]; !ok {
			return apperr.New(http.StatusConflict, "shift_not_taken")
		}
		day := c.CapturedAt.In(Prague)
		day = time.Date(day.Year(), day.Month(), day.Day(), 0, 0, 0, 0, time.UTC)
		if d := day.Sub(cur.PlannedDate); d < -24*time.Hour || d > 24*time.Hour {
			return apperr.New(http.StatusConflict, "shift_not_today")
		}

		ev := db.InsertPresenceParams{OrgID: cur.OrgID, ShiftID: cur.ID, MemberID: cur.MemberID, UserID: userID,
			Kind: c.Kind, CapturedAt: c.CapturedAt, ReceivedAt: now, AccuracyM: i32(c.AccuracyM),
			MockLocation: c.MockLocation, LateSync: now.Sub(c.CapturedAt) > lateAfter, IdempotencyKey: key}
		if c.Kind != EnRoute {
			d, err := q.SiteDistance(ctx, db.SiteDistanceParams{ShiftID: cur.ID, Lat: *c.Lat, Lon: *c.Lon})
			if err != nil {
				return fmt.Errorf("site distance: %w", err)
			}
			acc := 0
			if c.AccuracyM != nil {
				acc = *c.AccuracyM
			}
			within, bucket := Verdict(d.Metres, int(d.GeofenceRadiusM), acc)
			ev.WithinGeofence, ev.DistanceBucket = &within, &bucket
		}
		id, err := q.InsertPresence(ctx, ev)
		if err != nil {
			return fmt.Errorf("presence: %w", err)
		}

		status := cur.Status
		if to, ok := next[c.Kind]; ok && rank[to] > rank[cur.Status] {
			status = to
		}
		if err := q.SetShiftPresence(ctx, db.SetShiftPresenceParams{ID: cur.ID, Status: status, Kind: c.Kind,
			CapturedAt: c.CapturedAt, Within: ev.WithinGeofence}); err != nil {
			return fmt.Errorf("shift presence: %w", err)
		}
		diff := map[string]any{"kind": c.Kind, "captured_at": c.CapturedAt, "late_sync": ev.LateSync}
		if ev.WithinGeofence != nil {
			diff["within_geofence"], diff["distance_bucket"] = *ev.WithinGeofence, *ev.DistanceBucket
		}
		if status != cur.Status {
			diff["status"] = []any{cur.Status, status}
		}
		if err := record(ctx, tx, userID, cur, "shift.presence", diff); err != nil {
			return err
		}
		if err := s.tell(ctx, q, cur, c, ev.WithinGeofence, now); err != nil {
			return err
		}
		out = Presence{ID: id, ShiftID: cur.ID, Kind: c.Kind, CapturedAt: c.CapturedAt, ReceivedAt: now,
			Within: ev.WithinGeofence, Bucket: ev.DistanceBucket, AccuracyM: c.AccuracyM, LateSync: ev.LateSync,
			MockLocation: c.MockLocation, ShiftStatus: status}
		return nil
	})
	return out, err
}

// replay answers a key the caller already used. The same key for another
// shift or kind is a client bug.
func replay(ctx context.Context, q *db.Queries, userID, shiftID uuid.UUID, key, kind string) (*Presence, error) {
	r, err := q.PresenceByKey(ctx, db.PresenceByKeyParams{UserID: userID, IdempotencyKey: key})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	} else if err != nil {
		return nil, fmt.Errorf("presence by key: %w", err)
	}
	if r.ShiftID != shiftID || r.Kind != kind {
		return nil, apperr.KeyReused
	}
	return &Presence{ID: r.ID, ShiftID: r.ShiftID, Kind: r.Kind, CapturedAt: r.CapturedAt, ReceivedAt: r.ReceivedAt,
		Within: r.WithinGeofence, Bucket: r.DistanceBucket, AccuracyM: fromI32(r.AccuracyM), LateSync: r.LateSync,
		MockLocation: r.MockLocation, AttestationOK: r.AttestationOk, ShiftStatus: r.ShiftStatus}, nil
}

// tell lets people know: customers who follow presence learn of arrivals and
// departures (A1), coordinators learn of an arrival outside the radius (A2).
// Times only, never a place.
func (s *Service) tell(ctx context.Context, q *db.Queries, cur db.LockCraftShiftRow, c Capture, within *bool, now time.Time) error {
	if c.Kind != CheckIn && c.Kind != CheckOut {
		return nil
	}
	extra := map[string]any{"at": c.CapturedAt}
	if within != nil {
		extra["verified"] = *within
	}
	typ := "presence_" + c.Kind
	ids, err := q.ContactRecipients(ctx, db.ContactRecipientsParams{ProjectID: cur.ProjectID, Event: contacts.Presence})
	if err != nil {
		return fmt.Errorf("recipients: %w", err)
	}
	if err := notifyUsers(ctx, q, cur, ids, typ, now, extra); err != nil {
		return err
	}
	if c.Kind == CheckOut {
		if err := s.summary(ctx, q, cur, now); err != nil {
			return err
		}
	}
	if c.Kind == CheckIn && within != nil && !*within {
		return notify(ctx, q, cur, "presence_unverified", now, extra)
	}
	return nil
}

// summary tells the contacts who follow it how the day went (A9): times,
// whether the arrival was verified, the percent done and photo counts.
func (s *Service) summary(ctx context.Context, q *db.Queries, cur db.LockCraftShiftRow, now time.Time) error {
	d, err := q.DaySummary(ctx, cur.ID)
	if err != nil {
		return fmt.Errorf("day summary: %w", err)
	}
	ids, err := q.ContactRecipients(ctx, db.ContactRecipientsParams{ProjectID: cur.ProjectID, Event: contacts.DailySummary})
	if err != nil {
		return fmt.Errorf("recipients: %w", err)
	}
	extra := map[string]any{"check_in_at": d.CheckInAt, "check_out_at": d.CheckOutAt, "verified": d.CheckInVerified,
		"percent_done": d.PercentDone, "diary_closed": d.ClosedAt != nil, "photos_before": d.PhotosBefore,
		"photos_after": d.PhotosAfter}
	return notifyUsers(ctx, q, cur, ids, "day_summary", now, extra)
}

func i32(v *int) *int32 {
	if v == nil {
		return nil
	}
	x := int32(min(*v, math.MaxInt32))
	return &x
}

func fromI32(v *int32) *int {
	if v == nil {
		return nil
	}
	x := int(*v)
	return &x
}
