package craft

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/db"
)

// Transcriber turns a recording into text (an AI service; it may be down).
type Transcriber interface {
	Transcribe(ctx context.Context, audio []byte, contentType string) (string, error)
}

// transcribeAttempts is how often a note is tried before it is given up.
const transcribeAttempts = 3

// TranscribePending transcribes up to limit waiting voice notes. A failure
// leaves the note waiting for the next sweep, and after a few tries marks it
// failed; the recording itself is never touched (A7, CLAUDE.md rule 7).
func (s *Service) TranscribePending(ctx context.Context, t Transcriber, limit int) (int, error) {
	done := 0
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		notes, err := q.ClaimVoiceNotes(ctx, int32(limit))
		if err != nil {
			return fmt.Errorf("claim voice notes: %w", err)
		}
		for _, n := range notes {
			set := db.SetTranscriptParams{ID: n.ID, TranscriptStatus: "pending"}
			text, err := s.transcribe(ctx, t, n.StorageKey, n.ContentType)
			switch {
			case err == nil:
				now := s.Now()
				set.TranscriptStatus, set.Transcript, set.TranscribedAt = "done", &text, &now
				done++
			case ctx.Err() != nil:
				return ctx.Err()
			case int(n.TranscriptAttempts)+1 >= transcribeAttempts:
				set.TranscriptStatus = "failed"
			}
			if err := q.SetTranscript(ctx, set); err != nil {
				return fmt.Errorf("set transcript: %w", err)
			}
		}
		return nil
	})
	return done, err
}

func (s *Service) transcribe(ctx context.Context, t Transcriber, key, contentType string) (string, error) {
	if s.Blob == nil {
		return "", errors.New("transcribe: no blob store")
	}
	audio, err := s.Blob.GetLimited(ctx, key, MaxVoiceBytes)
	if err != nil {
		return "", fmt.Errorf("read voice: %w", err)
	}
	return t.Transcribe(ctx, audio, contentType)
}
