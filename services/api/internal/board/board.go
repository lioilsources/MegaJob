// Package board is the coordinator's Nástěnka (increment 1.10, A10): the
// workspace's shifts of one day across its jobs and the unread alerts.
package board

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/inbox"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Prague is where the jobs are; a board day is a day there.
var Prague = func() *time.Location {
	l, err := time.LoadLocation("Europe/Prague")
	if err != nil {
		panic(err)
	}
	return l
}()

// Service implements the board.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
}

// Shift is a line of the board.
type Shift struct {
	ID, ProjectID             uuid.UUID
	ProjectTitle              string
	WindowStart, WindowEnd    string
	MemberName                string
	NodeTitle                 *string
	Status                    string
	CheckInAt, CheckOutAt     *time.Time
	CheckInVerified           *bool
	Late                      bool
	PercentDone               *int
	DiaryClosed               bool
	PhotosBefore, PhotosAfter int
}

// Board is one day of a workspace.
type Board struct {
	Day    time.Time
	Shifts []Shift
	Alerts []inbox.Notification
}

// Today is the current day in Prague.
func (s *Service) Today() time.Time {
	n := s.Now().In(Prague)
	return time.Date(n.Year(), n.Month(), n.Day(), 0, 0, 0, 0, time.UTC)
}

// Get returns the board of a day for a member of the workspace.
func (s *Service) Get(ctx context.Context, userID, orgID uuid.UUID, day time.Time) (Board, error) {
	out := Board{Day: day, Shifts: []Shift{}, Alerts: []inbox.Notification{}}
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		rows, err := q.Board(ctx, db.BoardParams{OrgID: orgID, Day: day, Now: s.Now()})
		if err != nil {
			return fmt.Errorf("board: %w", err)
		}
		for _, r := range rows {
			x := Shift{ID: r.ID, ProjectID: r.ProjectID, ProjectTitle: r.ProjectTitle, WindowStart: r.WindowStart,
				WindowEnd: r.WindowEnd, MemberName: r.MemberName, NodeTitle: r.NodeTitle, Status: r.Status,
				CheckInAt: r.CheckInAt, CheckOutAt: r.CheckOutAt, CheckInVerified: r.CheckInVerified, Late: r.Late,
				DiaryClosed: r.DiaryClosed, PhotosBefore: int(r.PhotosBefore), PhotosAfter: int(r.PhotosAfter)}
			if r.PercentDone != nil {
				p := int(*r.PercentDone)
				x.PercentDone = &p
			}
			out.Shifts = append(out.Shifts, x)
		}
		alerts, err := q.BoardAlerts(ctx, &orgID)
		if err != nil {
			return fmt.Errorf("alerts: %w", err)
		}
		for _, a := range alerts {
			n := inbox.Notification{ID: a.ID, Type: a.Type, CreatedAt: a.CreatedAt, ReadAt: a.ReadAt, Payload: map[string]any{}}
			if err := json.Unmarshal(a.Payload, &n.Payload); err != nil {
				return fmt.Errorf("payload: %w", err)
			}
			out.Alerts = append(out.Alerts, n)
		}
		return nil
	})
	return out, err
}
