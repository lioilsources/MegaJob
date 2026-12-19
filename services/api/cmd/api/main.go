// Command api serves the MegaJob HTTP API.
package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/api"
	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/archive"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/board"
	"github.com/lioilsources/megajob/services/api/internal/config"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/export"
	"github.com/lioilsources/megajob/services/api/internal/inbox"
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
	sms := cfg.Sender(log)
	authCfg := auth.DefaultConfig
	if authCfg.TestLogins, err = auth.ParseTestLogins(cfg.TestLogins); err != nil {
		return err
	}
	if authCfg.SignupEmails, err = auth.ParseEmails(cfg.SignupEmails); err != nil {
		return err
	}
	if len(authCfg.SignupEmails) > 0 {
		log.Info("sign-up by e-mail enabled", "count", len(authCfg.SignupEmails))
	}
	if len(authCfg.TestLogins) > 0 {
		log.Info("test logins enabled", "count", len(authCfg.TestLogins))
	}
	authSvc := &auth.Service{Pool: pool, Sender: sms, Renderer: renderer, Now: time.Now, NewCode: auth.NewCode,
		Log: log, Cfg: authCfg}
	wsCfg := workspaces.DefaultConfig
	wsCfg.PublicURL = cfg.PublicURL
	wsSvc := &workspaces.Service{Pool: pool, Sender: sms, Renderer: renderer, Now: time.Now, Log: log, Cfg: wsCfg}
	blob, err := cfg.Blob(log)
	if err != nil {
		return err
	}
	projectsSvc := &projects.Service{Pool: pool, Now: time.Now}
	s := &api.Server{Version: cfg.Version, Log: log, Auth: authSvc, Workspaces: wsSvc,
		Network:  &network.Service{Pool: pool, Now: time.Now},
		Projects: projectsSvc,
		Outline:  &outline.Service{Pool: pool, Now: time.Now, Projects: projectsSvc},
		Shifts:   &shifts.Service{Pool: pool, Now: time.Now},
		Craft:    &craft.Service{Pool: pool, Now: time.Now, Blob: blob},
		Media:    &media.Service{Pool: pool, Blob: blob, Now: time.Now},
		Inbox:    &inbox.Service{Pool: pool, Now: time.Now},
		Board:    &board.Service{Pool: pool, Now: time.Now},
		Export:   &export.Service{Pool: pool, Blob: blob, Now: time.Now},
		Archive:  &archive.Service{Pool: pool, Blob: blob, Now: time.Now},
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
