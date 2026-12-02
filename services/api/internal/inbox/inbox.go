// Package inbox lists a user's notifications (plan 21.1) and marks them read.
// Delivery by push comes later; the apps show the list.
package inbox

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
)

// Service implements the inbox.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
}

// Notification is one item of the caller's inbox.
type Notification struct {
	ID        uuid.UUID
	Type      string
	Payload   map[string]any
	CreatedAt time.Time
	ReadAt    *time.Time
}

// List returns the caller's latest notifications, newest first.
func (s *Service) List(ctx context.Context, userID uuid.UUID) ([]Notification, error) {
	var out []Notification
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		rows, err := db.New(tx).MyNotifications(ctx)
		if err != nil {
			return fmt.Errorf("notifications: %w", err)
		}
		for _, r := range rows {
			n := Notification{ID: r.ID, Type: r.Type, CreatedAt: r.CreatedAt, ReadAt: r.ReadAt, Payload: map[string]any{}}
			if err := json.Unmarshal(r.Payload, &n.Payload); err != nil {
				return fmt.Errorf("payload: %w", err)
			}
			out = append(out, n)
		}
		return nil
	})
	return out, err
}

// MarkRead marks the caller's notifications up to a time as read; repeating
// it changes nothing.
func (s *Service) MarkRead(ctx context.Context, userID uuid.UUID, upTo time.Time) error {
	return app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		if err := db.New(tx).MarkNotificationsRead(ctx, db.MarkNotificationsReadParams{Now: new(s.Now()), UpTo: upTo}); err != nil {
			return fmt.Errorf("mark read: %w", err)
		}
		return nil
	})
}
