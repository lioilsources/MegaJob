// Command api serves the MegaJob HTTP API.
package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/storage"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/api"
	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/config"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/media"
	"github.com/lioilsources/megajob/services/api/internal/messages"
	"github.com/lioilsources/megajob/services/api/internal/network"
	"github.com/lioilsources/megajob/services/api/internal/outline"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/shifts"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	if err := run(log); err != nil {
		log.Error("api", "err", err)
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
	renderer, err := messages.NewRenderer()
	if err != nil {
		return err
	}
	var sms notify.Sender = notify.Log{L: log}
	if cfg.SMTPAddr != "" {
		sms = notify.SMSViaEmail{Email: &notify.SMTP{Addr: cfg.SMTPAddr, From: cfg.SMTPFrom}}
	}
	authSvc := &auth.Service{Pool: pool, Sender: sms, Renderer: renderer, Now: time.Now, NewCode: auth.NewCode,
		Log: log, Cfg: auth.DefaultConfig}
	wsCfg := workspaces.DefaultConfig
	wsCfg.PublicURL = cfg.PublicURL
	wsSvc := &workspaces.Service{Pool: pool, Sender: sms, Renderer: renderer, Now: time.Now, Log: log, Cfg: wsCfg}
	var blob storage.Blob
	if cfg.S3Endpoint == "" {
		log.Warn("S3_ENDPOINT is empty: photos are kept in memory and lost on restart")
		blob = storage.NewMemory("memory://megajob")
	} else if blob, err = storage.NewS3(storage.S3Config{Endpoint: cfg.S3Endpoint, AccessKey: cfg.S3AccessKey,
		SecretKey: cfg.S3SecretKey, Bucket: cfg.S3Bucket, Region: cfg.S3Region, UseSSL: cfg.S3UseSSL}); err != nil {
		return fmt.Errorf("storage: %w", err)
	}
	projectsSvc := &projects.Service{Pool: pool, Now: time.Now}
	s := &api.Server{Version: cfg.Version, Log: log, Auth: authSvc, Workspaces: wsSvc,
		Network:  &network.Service{Pool: pool, Now: time.Now},
		Projects: projectsSvc,
		Outline:  &outline.Service{Pool: pool, Now: time.Now, Projects: projectsSvc},
		Shifts:   &shifts.Service{Pool: pool, Now: time.Now},
		Craft:    &craft.Service{Pool: pool, Now: time.Now, Blob: blob},
		Media:    &media.Service{Pool: pool, Blob: blob},
		Versions: func(ctx context.Context) (int64, int64, error) { return app.Versions(ctx, pool) }}
	return serve(ctx, log, cfg.HTTPAddr, s.Handler())
}

func serve(ctx context.Context, log *slog.Logger, addr string, h http.Handler) error {
	srv := &http.Server{Addr: addr, Handler: h, ReadHeaderTimeout: 10 * time.Second}
	errc := make(chan error, 1)
	go func() { errc <- srv.ListenAndServe() }()
	log.Info("api listening", "addr", addr)
	select {
	case err := <-errc:
		return err
	case <-ctx.Done():
	}
	shut, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(shut); err != nil && !errors.Is(err, http.ErrServerClosed) {
		return err
	}
	return nil
}
