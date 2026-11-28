// Package app wires the database and the platform kit for the binaries.
package app

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/schema"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/migrations"
)

// RLS is MegaJob's row-level security setup: handlers run workspace data
// access through RLS.AsUser.
var RLS = tenancy.Tenancy{Role: "megajob_app"}

// migrateLock serialises migrators sharing one database ("megajob_").
const migrateLock int64 = 0x6d6567616a6f625f

// AppMigrations is MegaJob's own goose history.
func AppMigrations() tenancy.MigrationSet {
	return tenancy.MigrationSet{FS: migrations.FS, Table: "goose_db_version"}
}

// Migrate applies MegaJob's migrations (they fulfil the kit contract), then
// the kit's. The kit's version table is read-only for the app role, like
// goose_db_version.
func Migrate(ctx context.Context, pool *pgxpool.Pool) error {
	kit := schema.Migrations()
	if err := tenancy.Migrate(ctx, pool, migrateLock, AppMigrations(), kit); err != nil {
		return err
	}
	if _, err := pool.Exec(ctx, "REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON "+
		pgx.Identifier{kit.Table}.Sanitize()+" FROM megajob_app"); err != nil {
		return fmt.Errorf("revoke kit version table: %w", err)
	}
	return nil
}

// Versions returns the applied MegaJob and kit migration versions.
func Versions(ctx context.Context, pool *pgxpool.Pool) (app, kit int64, err error) {
	if app, err = tenancy.Version(ctx, pool, AppMigrations()); err != nil {
		return 0, 0, err
	}
	kit, err = tenancy.Version(ctx, pool, schema.Migrations())
	return app, kit, err
}
