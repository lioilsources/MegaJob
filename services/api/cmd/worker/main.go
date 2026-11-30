// Command worker runs MegaJob's background jobs (River). Its failure never
// blocks a user's action (CLAUDE.md rule 7): it moves held shifts to firm
// on time and transcribes voice notes when a transcription service is set.
package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/config"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/jobs"
	"github.com/lioilsources/megajob/services/api/internal/transcribe"
)

func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	if err := run(log); err != nil {
		log.Error("worker", "err", err)
		os.Exit(1)
	}
}

func run(log *slog.Logger) error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	pool, err := tenancy.Open(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := jobs.Migrate(ctx, pool); err != nil {
		return err
	}
	blob, err := cfg.Blob(log)
	if err != nil {
		return err
	}
	svc := &craft.Service{Pool: pool, Now: time.Now, Blob: blob}
	freeze := &jobs.FreezeWorker{Freezer: svc, Now: time.Now, Log: log}
	var tw *jobs.TranscribeWorker
	if cfg.TranscribeURL != "" {
		tc := &transcribe.Client{BaseURL: cfg.TranscribeURL, APIKey: cfg.TranscribeKey, Model: cfg.TranscribeModel,
			Language: cfg.TranscribeLanguage}
		tw = &jobs.TranscribeWorker{Transcriber: sweep{svc, tc}, Log: log}
	} else {
		log.Info("TRANSCRIBE_URL is empty: voice notes stay as recordings")
	}
	rc, err := jobs.NewClient(pool, log, freeze, tw)
	if err != nil {
		return err
	}
	if err := rc.Start(ctx); err != nil {
		return err
	}
	log.Info("worker started")
	<-ctx.Done()
	stopCtx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	return rc.Stop(stopCtx)
}

// sweep transcribes a few notes per run.
type sweep struct {
	svc *craft.Service
	t   craft.Transcriber
}

func (s sweep) TranscribePending(ctx context.Context) (int, error) {
	return s.svc.TranscribePending(ctx, s.t, 5)
}
