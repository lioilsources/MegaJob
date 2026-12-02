package craft

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
)

// MaxVoiceBytes is the largest voice note (about ten minutes of AAC).
const MaxVoiceBytes = 10 << 20

// Photos a closed diary entry needs of each kind (A7).
const closePhotos = 2

// Voice is a recording from the app.
type Voice struct {
	CapturedAt time.Time
	DurationMs *int
	Body       []byte
}

// VoiceNote is a stored recording; its transcript comes later.
type VoiceNote struct {
	ID, ShiftID            uuid.UUID
	CapturedAt, ReceivedAt time.Time
	DurationMs             *int
	Bytes                  int
	LateSync               bool
	TranscriptStatus       string
	Transcript             *string
}

// isMP4 accepts what the app records: AAC in an MP4 container (m4a).
func isMP4(b []byte) bool { return len(b) > 12 && bytes.Equal(b[4:8], []byte("ftyp")) }

// UploadVoice keeps a voice note of the caller's shift as sound at once;
// the worker transcribes it later and nothing waits for that (A7).
func (s *Service) UploadVoice(ctx context.Context, userID, shiftID uuid.UUID, key string, v Voice) (VoiceNote, error) {
	if len(v.Body) == 0 {
		return VoiceNote{}, apperr.New(http.StatusBadRequest, "file_required")
	}
	if len(v.Body) > MaxVoiceBytes {
		return VoiceNote{}, apperr.New(http.StatusRequestEntityTooLarge, "file_too_large")
	}
	if !isMP4(v.Body) {
		return VoiceNote{}, apperr.New(http.StatusUnsupportedMediaType, "unsupported_media")
	}
	if v.DurationMs != nil && (*v.DurationMs < 0 || *v.DurationMs > 3_600_000) {
		return VoiceNote{}, apperr.New(http.StatusBadRequest, "invalid_duration")
	}
	now := s.Now()
	if v.CapturedAt.After(now.Add(futureSkew)) {
		return VoiceNote{}, apperr.New(http.StatusBadRequest, "captured_in_future")
	}
	if s.Blob == nil {
		return VoiceNote{}, errors.New("voice: no blob store")
	}
	var out VoiceNote
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if r, err := q.VoiceByKey(ctx, db.VoiceByKeyParams{UserID: userID, IdempotencyKey: key}); err == nil {
			if r.ShiftID != shiftID {
				return apperr.KeyReused
			}
			out = VoiceOf(r)
			return nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return fmt.Errorf("voice by key: %w", err)
		}
		cur, err := onShift(ctx, q, userID, shiftID, v.CapturedAt)
		if err != nil {
			return err
		}
		id, err := uuid.NewV7()
		if err != nil {
			return fmt.Errorf("voice id: %w", err)
		}
		sum := sha256.Sum256(v.Body)
		row := db.InsertVoiceParams{ID: id, OrgID: cur.OrgID, ProjectID: cur.ProjectID, ShiftID: cur.ID,
			MemberID: cur.MemberID, UserID: userID, ContentType: "audio/mp4", Bytes: int32(len(v.Body)),
			DurationMs: i32(v.DurationMs), Sha256: hex.EncodeToString(sum[:]),
			StorageKey: fmt.Sprintf("voice/%s/%s.m4a", cur.OrgID, id), CapturedAt: v.CapturedAt, ReceivedAt: now,
			LateSync: now.Sub(v.CapturedAt) > lateAfter, IdempotencyKey: key}
		if err := s.Blob.Put(ctx, row.StorageKey, row.ContentType, v.Body); err != nil {
			return fmt.Errorf("store voice: %w", err)
		}
		if err := q.InsertVoice(ctx, row); err != nil {
			return fmt.Errorf("voice: %w", err)
		}
		if err := record(ctx, tx, userID, cur, "shift.voice", map[string]any{"voice_id": id,
			"captured_at": v.CapturedAt, "sha256": row.Sha256, "late_sync": row.LateSync}); err != nil {
			return err
		}
		out = VoiceNote{ID: id, ShiftID: cur.ID, CapturedAt: v.CapturedAt, ReceivedAt: now, DurationMs: v.DurationMs,
			Bytes: len(v.Body), LateSync: row.LateSync, TranscriptStatus: "pending"}
		return nil
	})
	return out, err
}

// DiaryWrite is the craftsman's entry of a shift.
type DiaryWrite struct {
	PercentDone *int
	Note        *string
	Material    *string
	TasksDone   []string
	CapturedAt  time.Time
	Close       bool
}

// Diary is a shift's entry as stored.
type Diary struct {
	ShiftID                   uuid.UUID
	PlannedDate               time.Time
	MemberName                string
	PercentDone               *int
	Note, Material            string
	TasksDone                 []string
	CapturedAt                *time.Time
	ClosedAt                  *time.Time
	PhotosBefore, PhotosAfter int
	VoiceNotes                []VoiceNote
}

func validDiary(w DiaryWrite) error {
	if w.PercentDone != nil && (*w.PercentDone < 0 || *w.PercentDone > 100) {
		return apperr.New(http.StatusBadRequest, "invalid_percent")
	}
	if w.Note != nil && utf8.RuneCountInString(*w.Note) > 4000 || w.Material != nil && utf8.RuneCountInString(*w.Material) > 2000 {
		return apperr.New(http.StatusBadRequest, "text_too_long")
	}
	if len(w.TasksDone) > 100 {
		return apperr.New(http.StatusBadRequest, "too_many_tasks")
	}
	for _, t := range w.TasksDone {
		if utf8.RuneCountInString(t) > 200 {
			return apperr.New(http.StatusBadRequest, "text_too_long")
		}
	}
	return nil
}

// WriteDiary stores the shift's entry. Fields left out keep their value; a
// write captured before the stored one changes nothing, so an old retry
// from the app's queue cannot undo a newer entry. Closing needs two photos
// before, two after and the percent done (A7); a closed entry stays.
func (s *Service) WriteDiary(ctx context.Context, userID, shiftID uuid.UUID, key string, w DiaryWrite) (Diary, error) {
	if err := validDiary(w); err != nil {
		return Diary{}, err
	}
	now := s.Now()
	if w.CapturedAt.After(now.Add(futureSkew)) {
		return Diary{}, apperr.New(http.StatusBadRequest, "captured_in_future")
	}
	var out Diary
	var cur db.LockCraftShiftRow
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		var err error
		if cur, err = onShift(ctx, q, userID, shiftID, w.CapturedAt); err != nil {
			return err
		}
		row := db.UpsertDiaryParams{ShiftID: cur.ID, OrgID: cur.OrgID, ProjectID: cur.ProjectID,
			MemberID: cur.MemberID, UserID: userID, TasksDone: []byte("[]"), CapturedAt: w.CapturedAt,
			ReceivedAt: now, IdempotencyKey: key}
		old, err := q.DiaryForUpdate(ctx, cur.ID)
		switch {
		case err == nil:
			if old.IdempotencyKey == key {
				return nil // a retry: answer what is stored
			}
			if old.ClosedAt != nil {
				return apperr.New(http.StatusConflict, "diary_closed")
			}
			if w.CapturedAt.Before(old.CapturedAt) {
				return nil // older than what is stored
			}
			row.PercentDone, row.Note, row.Material, row.TasksDone = old.PercentDone, old.Note, old.Material, old.TasksDone
		case !errors.Is(err, pgx.ErrNoRows):
			return fmt.Errorf("diary: %w", err)
		}
		if w.PercentDone != nil {
			row.PercentDone = i32(w.PercentDone)
		}
		if w.Note != nil {
			row.Note = *w.Note
		}
		if w.Material != nil {
			row.Material = *w.Material
		}
		if w.TasksDone != nil {
			b, err := json.Marshal(w.TasksDone)
			if err != nil {
				return fmt.Errorf("tasks: %w", err)
			}
			row.TasksDone = b
		}
		if w.Close {
			n, err := q.ShiftPhotoCounts(ctx, cur.ID)
			if err != nil {
				return fmt.Errorf("photo counts: %w", err)
			}
			if n.Before < closePhotos || n.After < closePhotos || row.PercentDone == nil {
				return apperr.New(http.StatusConflict, "diary_incomplete")
			}
			row.ClosedAt = &now
		}
		if err := q.UpsertDiary(ctx, row); err != nil {
			return fmt.Errorf("diary: %w", err)
		}
		diff := map[string]any{"captured_at": w.CapturedAt, "closed": w.Close}
		if row.PercentDone != nil {
			diff["percent_done"] = *row.PercentDone
		}
		return record(ctx, tx, userID, cur, "shift.diary", diff)
	})
	if err != nil {
		return Diary{}, err
	}
	err = tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		out, err = diaryOf(ctx, db.New(tx), shiftID)
		return err
	})
	out.PlannedDate, out.MemberName = cur.PlannedDate, cur.DisplayName
	return out, err
}

// diaryOf reads the stored entry of a shift with its counts and notes.
func diaryOf(ctx context.Context, q *db.Queries, shiftID uuid.UUID) (Diary, error) {
	d, err := q.DiaryForUpdate(ctx, shiftID)
	if err != nil {
		return Diary{}, fmt.Errorf("diary: %w", err)
	}
	n, err := q.ShiftPhotoCounts(ctx, shiftID)
	if err != nil {
		return Diary{}, fmt.Errorf("photo counts: %w", err)
	}
	out := Diary{ShiftID: shiftID, PercentDone: fromI32(d.PercentDone), Note: d.Note, Material: d.Material,
		CapturedAt: &d.CapturedAt, ClosedAt: d.ClosedAt, PhotosBefore: int(n.Before), PhotosAfter: int(n.After)}
	if err := json.Unmarshal(d.TasksDone, &out.TasksDone); err != nil {
		return Diary{}, fmt.Errorf("tasks: %w", err)
	}
	vs, err := q.ShiftVoiceNotes(ctx, []uuid.UUID{shiftID})
	if err != nil {
		return Diary{}, fmt.Errorf("voice notes: %w", err)
	}
	for _, v := range vs {
		out.VoiceNotes = append(out.VoiceNotes, VoiceOf(db.VoiceByKeyRow(v)))
	}
	return out, nil
}

// VoiceOf converts a stored note.
func VoiceOf(r db.VoiceByKeyRow) VoiceNote {
	return VoiceNote{ID: r.ID, ShiftID: r.ShiftID, CapturedAt: r.CapturedAt, ReceivedAt: r.ReceivedAt,
		DurationMs: fromI32(r.DurationMs), Bytes: int(r.Bytes), LateSync: r.LateSync,
		TranscriptStatus: r.TranscriptStatus, Transcript: r.Transcript}
}
