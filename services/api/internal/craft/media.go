package craft

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/phash"
	"github.com/lioilsources/megajob/services/api/internal/photoclean"
)

// MaxPhotoBytes is the largest photo the app may upload.
const MaxPhotoBytes = 12 << 20

var mediaKinds = map[string]bool{"before": true, "after": true, "problem": true, "other": true}

// Photo is an upload from the app's camera.
type Photo struct {
	Kind       string
	CapturedAt time.Time
	Body       []byte
}

// Media is a stored photo of a shift.
type Media struct {
	ID, ShiftID            uuid.UUID
	Kind                   string
	CapturedAt, ReceivedAt time.Time
	SHA256                 string
	PHash                  uint64
	Width, Height, Bytes   int
	LateSync               bool
}

// UploadMedia stores a photo of the caller's shift (A5) and marks a match
// with a photo of another shift (A6). The Idempotency-Key makes a retry from
// the app's queue answer the stored media.
//
// What is stored is the picture only: the camera's metadata (GPS position,
// the phone's make and model, thumbnails, anything behind the image) is
// taken out first, whatever build of the app sent the photo. A photo that
// cannot be cleaned is refused; its original bytes are never stored. The
// fingerprints and the size are those of the stored file.
func (s *Service) UploadMedia(ctx context.Context, userID, shiftID uuid.UUID, key string, p Photo) (Media, error) {
	if !mediaKinds[p.Kind] {
		return Media{}, apperr.New(http.StatusBadRequest, "invalid_kind")
	}
	if len(p.Body) == 0 {
		return Media{}, apperr.New(http.StatusBadRequest, "file_required")
	}
	if len(p.Body) > MaxPhotoBytes {
		return Media{}, apperr.New(http.StatusRequestEntityTooLarge, "file_too_large")
	}
	now := s.Now()
	if p.CapturedAt.After(now.Add(futureSkew)) {
		return Media{}, apperr.New(http.StatusBadRequest, "captured_in_future")
	}
	if s.Blob == nil {
		return Media{}, errors.New("media: no blob store")
	}
	var out Media
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if r, err := q.MediaByKey(ctx, db.MediaByKeyParams{UserID: userID, IdempotencyKey: key}); err == nil {
			if r.ShiftID != shiftID || r.Kind != p.Kind {
				return apperr.KeyReused
			}
			out = Media{ID: r.ID, ShiftID: r.ShiftID, Kind: r.Kind, CapturedAt: r.CapturedAt, ReceivedAt: r.ReceivedAt,
				SHA256: r.Sha256, PHash: uint64(r.Phash), Width: int(r.Width), Height: int(r.Height),
				Bytes: int(r.Bytes), LateSync: r.LateSync}
			return nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return fmt.Errorf("media by key: %w", err)
		}
		// A photo belongs to the shift's day: an old picture from elsewhere
		// (a gallery) does not pass (A5).
		cur, err := onShift(ctx, q, userID, shiftID, p.CapturedAt)
		if err != nil {
			return err
		}
		body, err := photoclean.Clean(p.Body)
		if err != nil {
			return apperr.New(http.StatusUnsupportedMediaType, "unsupported_media")
		}
		pr, err := phash.Fingerprint(body)
		if err != nil {
			return apperr.New(http.StatusUnsupportedMediaType, "unsupported_media")
		}

		id, err := uuid.NewV7()
		if err != nil {
			return fmt.Errorf("media id: %w", err)
		}
		row := db.InsertMediaParams{ID: id, OrgID: cur.OrgID, ProjectID: cur.ProjectID, ShiftID: cur.ID,
			MemberID: cur.MemberID, UserID: userID, Kind: p.Kind, ContentType: "image/jpeg", Bytes: int32(len(body)),
			Width: int32(pr.Width), Height: int32(pr.Height), Sha256: pr.SHA256, Phash: int64(pr.PHash),
			StorageKey: fmt.Sprintf("media/%s/%s.jpg", cur.OrgID, id), CapturedAt: p.CapturedAt, ReceivedAt: now,
			LateSync: now.Sub(p.CapturedAt) > lateAfter, IdempotencyKey: key}
		m, err := q.MediaMatch(ctx, db.MediaMatchParams{Sha256: pr.SHA256, ShiftID: cur.ID, Phash: int64(pr.PHash),
			MaxDistance: phash.Similar})
		switch {
		case err == nil:
			kind := "similar"
			if m.Exact {
				kind = "exact"
			}
			row.MatchMediaID, row.MatchKind = &m.ID, &kind
		case !errors.Is(err, pgx.ErrNoRows):
			return fmt.Errorf("media match: %w", err)
		}
		// The object goes first; should the transaction fail after this, an
		// unreferenced object is left behind, never a row without its photo.
		if err := s.Blob.Put(ctx, row.StorageKey, row.ContentType, body); err != nil {
			return fmt.Errorf("store photo: %w", err)
		}
		if err := q.InsertMedia(ctx, row); err != nil {
			return fmt.Errorf("media: %w", err)
		}
		diff := map[string]any{"media_id": id, "kind": p.Kind, "captured_at": p.CapturedAt, "sha256": pr.SHA256,
			"late_sync": row.LateSync}
		if row.MatchKind != nil {
			diff["match"] = *row.MatchKind
		}
		if err := record(ctx, tx, userID, cur, "shift.media", diff); err != nil {
			return err
		}
		if row.MatchKind != nil {
			if err := notify(ctx, q, cur, "media_match", now, map[string]any{"media_id": id, "match": *row.MatchKind}); err != nil {
				return err
			}
		}
		out = Media{ID: id, ShiftID: cur.ID, Kind: p.Kind, CapturedAt: p.CapturedAt, ReceivedAt: now,
			SHA256: pr.SHA256, PHash: pr.PHash, Width: pr.Width, Height: pr.Height, Bytes: len(body),
			LateSync: row.LateSync}
		return nil
	})
	return out, err
}

// onShift locks the caller's taken shift for a capture made at the given
// time, which must fall on the shift's day (in Prague, ±1 day for night work).
func onShift(ctx context.Context, q *db.Queries, userID, shiftID uuid.UUID, at time.Time) (db.LockCraftShiftRow, error) {
	cur, err := q.LockCraftShift(ctx, db.LockCraftShiftParams{ID: shiftID, UserID: userID})
	if errors.Is(err, pgx.ErrNoRows) {
		return cur, apperr.NotFound
	} else if err != nil {
		return cur, fmt.Errorf("lock shift: %w", err)
	}
	if cur.MemberUserID != userID {
		return cur, apperr.New(http.StatusForbidden, "not_your_shift")
	}
	if _, ok := rank[cur.Status]; !ok {
		return cur, apperr.New(http.StatusConflict, "shift_not_taken")
	}
	day := at.In(Prague)
	day = time.Date(day.Year(), day.Month(), day.Day(), 0, 0, 0, 0, time.UTC)
	if d := day.Sub(cur.PlannedDate); d < -24*time.Hour || d > 24*time.Hour {
		return cur, apperr.New(http.StatusConflict, "shift_not_today")
	}
	return cur, nil
}
