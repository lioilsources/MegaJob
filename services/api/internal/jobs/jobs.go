// Package jobs holds the background jobs of cmd/worker (River). In phase 1
// that is the freeze of held shifts to firm (plan: Závazek šichty).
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

// Freezer makes due held shifts firm (craft.Service).
type Freezer interface {
	FreezeDue(ctx context.Context, now time.Time) (int, error)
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

// Work freezes what is due.
func (w *FreezeWorker) Work(ctx context.Context, _ *river.Job[FreezeArgs]) error {
	n, err := w.Freezer.FreezeDue(ctx, w.Now())
	if err != nil {
		return fmt.Errorf("freeze: %w", err)
	}
	if n > 0 {
		w.Log.Info("shifts firm", "count", n)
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

// NewClient builds the worker's River client with its periodic jobs.
func NewClient(pool *pgxpool.Pool, log *slog.Logger, freeze *FreezeWorker) (*river.Client[pgx.Tx], error) {
	workers := river.NewWorkers()
	river.AddWorker(workers, freeze)
	return river.NewClient(riverpgxv5.New(pool), &river.Config{
		Logger:                      log,
		Queues:                      map[string]river.QueueConfig{river.QueueDefault: {MaxWorkers: 4}},
		Workers:                     workers,
		CompletedJobRetentionPeriod: time.Hour,
		PeriodicJobs: []*river.PeriodicJob{
			river.NewPeriodicJob(river.PeriodicInterval(time.Minute),
				func() (river.JobArgs, *river.InsertOpts) { return FreezeArgs{}, nil },
				&river.PeriodicJobOpts{RunOnStart: true}),
		},
	})
}
