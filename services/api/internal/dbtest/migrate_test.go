package dbtest

import (
	"context"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/lioilsources/megajob/services/api/internal/app"
)

// Migrations apply twice, the kit tables exist and workspaces are isolated
// by row-level security (B1 groundwork).
func TestMigrateAndWorkspaceIsolation(t *testing.T) {
	pool := Pool(t)
	ctx := context.Background()
	if err := app.Migrate(ctx, pool); err != nil {
		t.Fatal("second migrate:", err)
	}
	a, k, err := app.Versions(ctx, pool)
	if err != nil || a < 1 || k < 4 {
		t.Fatalf("versions %d/%d: %v", a, k, err)
	}
	for _, tb := range []string{"audit_events", "feature_flags", "push_devices", "ruian_places"} {
		var ok bool
		if err := pool.QueryRow(ctx, "SELECT to_regclass($1) IS NOT NULL", tb).Scan(&ok); err != nil || !ok {
			t.Fatalf("kit table %s missing: %v", tb, err)
		}
	}

	user := func(phone string) uuid.UUID {
		var id uuid.UUID
		if err := pool.QueryRow(ctx, "INSERT INTO users (phone) VALUES ($1) RETURNING id", phone).Scan(&id); err != nil {
			t.Fatal(err)
		}
		return id
	}
	a1, a2 := user("+420600000001"), user("+420600000002")
	ws := func(owner uuid.UUID, name string) uuid.UUID {
		var id uuid.UUID
		if err := pool.QueryRow(ctx, "INSERT INTO organizations (name, owner_user_id) VALUES ($1, $2) RETURNING id", name, owner).Scan(&id); err != nil {
			t.Fatal(err)
		}
		if _, err := pool.Exec(ctx, "INSERT INTO memberships (org_id, user_id, role) VALUES ($1, $2, 'owner')", id, owner); err != nil {
			t.Fatal(err)
		}
		return id
	}
	w1 := ws(a1, "Studio A")
	ws(a2, "Studio B")

	var seen []uuid.UUID
	if err := app.RLS.AsUser(ctx, pool, a1, func(tx pgx.Tx) error {
		rows, err := tx.Query(ctx, "SELECT id FROM organizations")
		if err != nil {
			return err
		}
		seen, err = pgx.CollectRows(rows, pgx.RowTo[uuid.UUID])
		return err
	}); err != nil {
		t.Fatal(err)
	}
	if len(seen) != 1 || seen[0] != w1 {
		t.Fatalf("coordinator A sees %v, want only %v", seen, w1)
	}
	// The app role cannot rewrite schema versions.
	err = app.RLS.AsUser(ctx, pool, a1, func(tx pgx.Tx) error {
		_, err := tx.Exec(ctx, "DELETE FROM ol1n_kit_schema_version")
		return err
	})
	if err == nil {
		t.Fatal("megajob_app may delete kit schema versions")
	}
}
