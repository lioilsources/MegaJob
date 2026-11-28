// Command migrate applies MegaJob's and the platform kit's migrations as the
// schema owner (MIGRATE_DATABASE_URL, falling back to DATABASE_URL).
package main

import (
	"context"
	"fmt"
	"os"

	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/config"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "migrate:", err)
		os.Exit(1)
	}
}

func run() error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}
	ctx := context.Background()
	pool, err := tenancy.Open(ctx, cfg.MigrateDatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := app.Migrate(ctx, pool); err != nil {
		return err
	}
	a, k, err := app.Versions(ctx, pool)
	if err != nil {
		return err
	}
	fmt.Printf("migrate: megajob %d, kit %d\n", a, k)
	return nil
}
