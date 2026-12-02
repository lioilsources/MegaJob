package media

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Diary returns a job's diary: one entry per shift with an entry, a photo
// or a voice note.
func (s *Service) Diary(ctx context.Context, userID, orgID, projectID uuid.UUID) ([]craft.Diary, error) {
	var out []craft.Diary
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
		rows, err := q.ListDiary(ctx, db.ListDiaryParams{OrgID: orgID, ProjectID: projectID})
		if err != nil {
			return fmt.Errorf("diary: %w", err)
		}
		ids := make([]uuid.UUID, 0, len(rows))
		at := map[uuid.UUID]int{}
		for i, r := range rows {
			d := craft.Diary{ShiftID: r.ShiftID, PlannedDate: r.PlannedDate, MemberName: r.MemberName,
				Note: r.Note, Material: r.Material, CapturedAt: r.CapturedAt, ClosedAt: r.ClosedAt,
				PhotosBefore: int(r.PhotosBefore), PhotosAfter: int(r.PhotosAfter)}
			if r.PercentDone != nil {
				p := int(*r.PercentDone)
				d.PercentDone = &p
			}
			if err := json.Unmarshal(r.TasksDone, &d.TasksDone); err != nil {
				return fmt.Errorf("tasks: %w", err)
			}
			out = append(out, d)
			ids = append(ids, r.ShiftID)
			at[r.ShiftID] = i
		}
		vs, err := q.ShiftVoiceNotes(ctx, ids)
		if err != nil {
			return fmt.Errorf("voice notes: %w", err)
		}
		for _, v := range vs {
			i := at[v.ShiftID]
			out[i].VoiceNotes = append(out[i].VoiceNotes, craft.VoiceOf(db.VoiceByKeyRow(v)))
		}
		return nil
	})
	return out, err
}

// Voice returns a recording of the caller's workspace.
func (s *Service) Voice(ctx context.Context, userID, orgID, voiceID uuid.UUID) ([]byte, error) {
	var key string
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		r, err := q.GetVoiceObject(ctx, db.GetVoiceObjectParams{OrgID: orgID, ID: voiceID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("voice object: %w", err)
		}
		key = r.StorageKey
		return nil
	})
	if err != nil {
		return nil, err
	}
	b, err := s.Blob.GetLimited(ctx, key, MaxObjectBytes)
	if errors.Is(err, storage.ErrNotFound) {
		return nil, apperr.NotFound
	} else if err != nil {
		return nil, fmt.Errorf("read voice: %w", err)
	}
	return b, nil
}
