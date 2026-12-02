package media

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/storage"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
)

// CustomerPhoto is a photo of a shift as the customer lists it.
type CustomerPhoto struct {
	ID         uuid.UUID
	Kind       string
	CapturedAt time.Time
}

// CustomerShift is a shift as the customer sees it: times, never places (A8).
type CustomerShift struct {
	ID                     uuid.UUID
	PlannedDate            time.Time
	WindowStart, WindowEnd string
	MemberName             string
	NodeTitle              *string
	Status                 string
	CheckInAt, CheckOutAt  *time.Time
	CheckInVerified        *bool
	PercentDone            *int
	Note                   *string
	TasksDone              []string
	DiaryClosed            bool
	Photos                 []CustomerPhoto
	Transcripts            []string
}

// contact checks that the caller follows the job; any other job is not found.
func contact(ctx context.Context, q *db.Queries, userID, projectID uuid.UUID) error {
	if _, err := q.ContactOf(ctx, db.ContactOfParams{ProjectID: projectID, UserID: userID}); errors.Is(err, pgx.ErrNoRows) {
		return apperr.NotFound
	} else if err != nil {
		return fmt.Errorf("contact: %w", err)
	}
	return nil
}

// CustomerShifts returns a followed job's shifts between two days with what
// was done on them. It runs as system code filtered by the caller's contact
// role, like the craftsman's side.
func (s *Service) CustomerShifts(ctx context.Context, userID, projectID uuid.UUID, from, to time.Time) ([]CustomerShift, error) {
	var out []CustomerShift
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := contact(ctx, q, userID, projectID); err != nil {
			return err
		}
		rows, err := q.CustomerShifts(ctx, db.CustomerShiftsParams{ProjectID: projectID, FromDay: from, ToDay: to})
		if err != nil {
			return fmt.Errorf("shifts: %w", err)
		}
		ids := make([]uuid.UUID, 0, len(rows))
		at := map[uuid.UUID]int{}
		for i, r := range rows {
			x := CustomerShift{ID: r.ID, PlannedDate: r.PlannedDate, WindowStart: r.WindowStart, WindowEnd: r.WindowEnd,
				MemberName: r.MemberName, NodeTitle: r.NodeTitle, Status: r.Status, CheckInAt: r.CheckInAt,
				CheckOutAt: r.CheckOutAt, CheckInVerified: r.CheckInVerified, Note: r.Note, DiaryClosed: r.ClosedAt != nil,
				Photos: []CustomerPhoto{}, Transcripts: []string{}}
			if r.PercentDone != nil {
				p := int(*r.PercentDone)
				x.PercentDone = &p
			}
			if r.TasksDone != nil {
				if err := json.Unmarshal(r.TasksDone, &x.TasksDone); err != nil {
					return fmt.Errorf("tasks: %w", err)
				}
			}
			out = append(out, x)
			ids = append(ids, r.ID)
			at[r.ID] = i
		}
		photos, err := q.CustomerPhotos(ctx, ids)
		if err != nil {
			return fmt.Errorf("photos: %w", err)
		}
		for _, p := range photos {
			i := at[p.ShiftID]
			out[i].Photos = append(out[i].Photos, CustomerPhoto{ID: p.ID, Kind: p.Kind, CapturedAt: p.CapturedAt})
		}
		texts, err := q.CustomerTranscripts(ctx, ids)
		if err != nil {
			return fmt.Errorf("transcripts: %w", err)
		}
		for _, t := range texts {
			i := at[t.ShiftID]
			out[i].Transcripts = append(out[i].Transcripts, t.Transcript)
		}
		return nil
	})
	return out, err
}

// CustomerPhotoContent returns a photo of a job the caller follows.
func (s *Service) CustomerPhotoContent(ctx context.Context, userID, projectID, mediaID uuid.UUID) ([]byte, error) {
	var key string
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		k, err := db.New(tx).CustomerPhotoObject(ctx, db.CustomerPhotoObjectParams{UserID: userID, ID: mediaID, ProjectID: projectID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("photo object: %w", err)
		}
		key = k
		return nil
	})
	if err != nil {
		return nil, err
	}
	b, err := s.Blob.GetLimited(ctx, key, MaxObjectBytes)
	if errors.Is(err, storage.ErrNotFound) {
		return nil, apperr.NotFound
	} else if err != nil {
		return nil, fmt.Errorf("read photo: %w", err)
	}
	return b, nil
}
