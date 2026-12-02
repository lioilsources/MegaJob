// Package jobs holds the background jobs of cmd/worker (River): the freeze
// of held shifts to firm (plan: Závazek šichty), late arrival alerts (A10)
// and the transcription of voice notes.
package jobs

import (
	"context"
	"fmt"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"
	"github.com/riverqueue/river/riverdriver/riverpgxv5"
	"github.com/riverqueue/river/rivermigrate"
)

// Freezer makes due held shifts firm and warns of late arrivals (craft.Service).
type Freezer interface {
	FreezeDue(ctx context.Context, now time.Time) (int, error)
	LateDue(ctx context.Context, now time.Time) (int, error)
}

// FreezeArgs is the periodic freeze sweep.
type FreezeArgs struct{}

// Kind names the job in River.
func (FreezeArgs) Kind() string { return "shift_freeze" }

// FreezeWorker runs the sweep. Repeating it changes nothing, so a missed or
// doubled run is harmless.
type FreezeWorker struct {
	river.WorkerDefaults[FreezeArgs]
	Freezer Freezer
	Now     func() time.Time
	Log     *slog.Logger
}

// Work freezes what is due and warns of shifts nobody arrived to (A10).
func (w *FreezeWorker) Work(ctx context.Context, _ *river.Job[FreezeArgs]) error {
	now := w.Now()
	n, err := w.Freezer.FreezeDue(ctx, now)
	if err != nil {
		return fmt.Errorf("freeze: %w", err)
	}
	if n > 0 {
		w.Log.Info("shifts firm", "count", n)
	}
	late, err := w.Freezer.LateDue(ctx, now)
	if err != nil {
		return fmt.Errorf("late: %w", err)
	}
	if late > 0 {
		w.Log.Info("late arrivals", "count", late)
	}
	return nil
}

// Transcriber transcribes waiting voice notes (craft.Service with an AI client).
type Transcriber interface {
	TranscribePending(ctx context.Context) (int, error)
}

// TranscribeArgs is the periodic sweep of voice notes.
type TranscribeArgs struct{}

// Kind names the job in River.
func (TranscribeArgs) Kind() string { return "voice_transcribe" }

// TranscribeWorker runs the sweep. When the AI service is down the notes
// wait as recordings; nothing a user does waits for this (rule 7).
type TranscribeWorker struct {
	river.WorkerDefaults[TranscribeArgs]
	Transcriber Transcriber
	Log         *slog.Logger
}

// Work transcribes what waits.
func (w *TranscribeWorker) Work(ctx context.Context, _ *river.Job[TranscribeArgs]) error {
	n, err := w.Transcriber.TranscribePending(ctx)
	if err != nil {
		return fmt.Errorf("transcribe: %w", err)
	}
	if n > 0 {
		w.Log.Info("voice notes transcribed", "count", n)
	}
	return nil
}

// Migrate creates or upgrades River's tables.
func Migrate(ctx context.Context, pool *pgxpool.Pool) error {
	m, err := rivermigrate.New(riverpgxv5.New(pool), nil)
	if err != nil {
		return fmt.Errorf("river migrator: %w", err)
	}
	if _, err := m.Migrate(ctx, rivermigrate.DirectionUp, nil); err != nil {
		return fmt.Errorf("river migrate: %w", err)
	}
	return nil
}

// NewClient builds the worker's River client with its periodic jobs; a nil
// transcribe worker leaves voice notes untranscribed.
func NewClient(pool *pgxpool.Pool, log *slog.Logger, freeze *FreezeWorker, transcribe *TranscribeWorker) (*river.Client[pgx.Tx], error) {
	workers := river.NewWorkers()
	river.AddWorker(workers, freeze)
	periodic := []*river.PeriodicJob{
		river.NewPeriodicJob(river.PeriodicInterval(time.Minute),
			func() (river.JobArgs, *river.InsertOpts) { return FreezeArgs{}, nil },
			&river.PeriodicJobOpts{RunOnStart: true}),
	}
	if transcribe != nil {
		river.AddWorker(workers, transcribe)
		periodic = append(periodic, river.NewPeriodicJob(river.PeriodicInterval(time.Minute),
			func() (river.JobArgs, *river.InsertOpts) { return TranscribeArgs{}, nil },
			&river.PeriodicJobOpts{RunOnStart: true}))
	}
	return river.NewClient(riverpgxv5.New(pool), &river.Config{
		Logger:                      log,
		Queues:                      map[string]river.QueueConfig{river.QueueDefault: {MaxWorkers: 4}},
		Workers:                     workers,
		CompletedJobRetentionPeriod: time.Hour,
		PeriodicJobs:                periodic,
	})
}
