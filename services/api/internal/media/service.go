// Package media is what a workspace sees of its shifts' photos, voice notes
// and diary entries (increments 1.7–1.8).
package media

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// MaxObjectBytes bounds what Content reads from storage.
const MaxObjectBytes = 16 << 20

// Service is what a workspace sees of its photos.
type Service struct {
	Pool *pgxpool.Pool
	Blob storage.Blob
	Now  func() time.Time
}

// Match is an earlier photo of another shift. Project and time are known
// only when the match is in the caller's workspace (RLS decides).
type Match struct {
	Kind          string
	SameWorkspace bool
	ProjectID     *uuid.UUID
	ProjectTitle  *string
	CapturedAt    *time.Time
}

// Item is a photo of a job.
type Item struct {
	ID, ShiftID            uuid.UUID
	Kind                   string
	CapturedAt, ReceivedAt time.Time
	SHA256                 string
	PHash                  uint64
	LateSync               bool
	MemberName             string
	Match                  *Match
}

// List returns a job's photos with their matches (A6).
func (s *Service) List(ctx context.Context, userID, orgID, projectID uuid.UUID) ([]Item, error) {
	var out []Item
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		if _, err := q.GetProject(ctx, db.GetProjectParams{OrgID: orgID, ID: projectID}); errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("project: %w", err)
		}
		rows, err := q.ListProjectMedia(ctx, db.ListProjectMediaParams{OrgID: orgID, ProjectID: projectID})
		if err != nil {
			return fmt.Errorf("media: %w", err)
		}
		for _, r := range rows {
			it := Item{ID: r.ID, ShiftID: r.ShiftID, Kind: r.Kind, CapturedAt: r.CapturedAt, ReceivedAt: r.ReceivedAt,
				SHA256: r.Sha256, PHash: uint64(r.Phash), LateSync: r.LateSync, MemberName: r.MemberName}
			if r.MatchKind != nil {
				it.Match = &Match{Kind: *r.MatchKind, SameWorkspace: r.MatchProjectID != nil,
					ProjectID: r.MatchProjectID, ProjectTitle: r.MatchProjectTitle, CapturedAt: r.MatchCapturedAt}
			}
			out = append(out, it)
		}
		return nil
	})
	return out, err
}

// Content returns a photo of the caller's workspace.
func (s *Service) Content(ctx context.Context, userID, orgID, mediaID uuid.UUID) ([]byte, string, error) {
	var key, ct string
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		r, err := q.GetMediaObject(ctx, db.GetMediaObjectParams{OrgID: orgID, ID: mediaID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("media object: %w", err)
		}
		key, ct = r.StorageKey, r.ContentType
		return nil
	})
	if err != nil {
		return nil, "", err
	}
	b, err := s.Blob.GetLimited(ctx, key, MaxObjectBytes)
	if errors.Is(err, storage.ErrNotFound) {
		return nil, "", apperr.NotFound
	} else if err != nil {
		return nil, "", fmt.Errorf("read photo: %w", err)
	}
	return b, ct, nil
}
