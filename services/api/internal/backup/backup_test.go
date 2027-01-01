package backup

import (
	"context"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/storage"
)

func TestNextAt(t *testing.T) {
	prague, err := time.LoadLocation("Europe/Prague")
	if err != nil {
		t.Fatal(err)
	}
	for now, want := range map[string]string{
		"2026-12-18T01:00:00+01:00": "2026-12-18T02:30:00+01:00",
		"2026-12-18T02:30:00+01:00": "2026-12-19T02:30:00+01:00",
		"2026-12-31T23:59:00+01:00": "2027-01-01T02:30:00+01:00",
		// The night the clocks go forward there is no 02:30; the backup runs at 03:30.
		"2027-03-27T12:00:00+01:00": "2027-03-28T03:30:00+02:00",
	} {
		n, _ := time.Parse(time.RFC3339, now)
		got, err := NextAt(n, "02:30", prague)
		if err != nil || got.Format(time.RFC3339) != want {
			t.Errorf("NextAt(%s) = %s, %v; want %s", now, got.Format(time.RFC3339), err, want)
		}
	}
	if _, err := NextAt(time.Now(), "half past two", prague); err == nil {
		t.Error("a wrong BACKUP_AT passed")
	}
}

func TestPruneKeepsTheNewestAndTheRecent(t *testing.T) {
	dir := t.TempDir()
	now := time.Date(2026, 12, 18, 2, 30, 0, 0, time.UTC)
	c := Config{Dir: dir, Keep: 14 * 24 * time.Hour, Log: slog.New(slog.DiscardHandler), Now: func() time.Time { return now }}
	if err := os.MkdirAll(c.dbDir(), 0o700); err != nil {
		t.Fatal(err)
	}
	names := []string{"megajob-20261101T023000Z.dump", "megajob-20261204T023000Z.dump", "megajob-20261217T023000Z.dump",
		"megajob-20261218T023000Z.dump.part", "notes.txt"}
	for _, n := range names {
		if err := os.WriteFile(filepath.Join(c.dbDir(), n), []byte("x"), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	if err := c.prune(now); err != nil {
		t.Fatal(err)
	}
	left, err := os.ReadDir(c.dbDir())
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for _, e := range left {
		got = append(got, e.Name())
	}
	// Only the dump older than 14 days went; files that are not dumps stay.
	if strings.Join(got, " ") != strings.Join(names[1:], " ") {
		t.Errorf("left %v", got)
	}
	// A lone old dump is never removed: better an old copy than none.
	old := Config{Dir: t.TempDir(), Keep: time.Hour, Log: c.Log, Now: c.Now}
	if err := os.MkdirAll(old.dbDir(), 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(old.dbDir(), names[0]), []byte("x"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := old.prune(now); err != nil {
		t.Fatal(err)
	}
	if d, _ := old.dumps(); len(d) != 1 {
		t.Errorf("the only dump was removed: %v", d)
	}
}

func TestCheck(t *testing.T) {
	dir := t.TempDir()
	now := time.Date(2026, 12, 18, 9, 0, 0, 0, time.UTC)
	c := Config{Dir: dir, Now: func() time.Time { return now }}
	if err := c.Check(26 * time.Hour); err == nil {
		t.Error("no backup yet, and the check passed")
	}
	write := func(at string) {
		if err := os.WriteFile(filepath.Join(dir, statusFile), []byte(`{"at":"`+at+`","dump":"x"}`), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	write("2026-12-18T01:30:00Z")
	if err := c.Check(26 * time.Hour); err != nil {
		t.Errorf("a backup of this night: %v", err)
	}
	write("2026-12-16T01:30:00Z")
	if err := c.Check(26 * time.Hour); err == nil {
		t.Error("a backup two days old passed")
	}
}

// The password of the database never reaches a command line.
func TestPgEnv(t *testing.T) {
	env, err := pgEnv("postgres://megajob:s3cret@db:5432/megajob?sslmode=disable", "")
	if err != nil {
		t.Fatal(err)
	}
	all := strings.Join(env, "\n")
	for _, want := range []string{"PGHOST=db", "PGPORT=5432", "PGUSER=megajob", "PGPASSWORD=s3cret", "PGDATABASE=megajob", "PGSSLMODE=disable"} {
		if !strings.Contains(all, want) {
			t.Errorf("missing %s", strings.SplitN(want, "=", 2)[0])
		}
	}
	scratch, _ := pgEnv("postgres://megajob:s3cret@db:5432/megajob?sslmode=disable", "megajob_restore_1")
	if !strings.Contains(strings.Join(scratch, "\n"), "PGDATABASE=megajob_restore_1") {
		t.Error("the scratch database is not used")
	}
	if _, err := pgEnv("not a url at all://", ""); err == nil || strings.Contains(err.Error(), "://") {
		t.Errorf("a wrong address: %v", err)
	}
}

// The copy takes what it lacks, leaves what it has, and never removes; the
// way back puts into the store only what the store lacks.
func TestObjectsThereAndBack(t *testing.T) {
	ctx := context.Background()
	blob := storage.NewMemory("memory://test")
	c := Config{Dir: t.TempDir(), Blob: blob, Log: slog.New(slog.DiscardHandler), Now: time.Now}
	all := []object{
		{Key: "org/1/media/a.jpg", ContentType: "image/jpeg"},
		{Key: "org/1/media/b.jpg", ContentType: "image/jpeg"},
		{Key: "org/1/voice/c.m4a", ContentType: "audio/mp4"},
	}
	for _, o := range all[:2] {
		if err := blob.Put(ctx, o.Key, o.ContentType, []byte("body of "+o.Key)); err != nil {
			t.Fatal(err)
		}
	}
	var st Status
	if err := c.copyObjects(ctx, all, &st); err != nil {
		t.Fatal(err)
	}
	// The voice note is in the database and not in the store: reported, not fatal.
	if st.Objects != 3 || st.ObjectsNew != 2 || st.ObjectsLost != 1 {
		t.Fatalf("first copy: %+v", st)
	}
	got, err := os.ReadFile(filepath.Join(c.s3Dir(), "org", "1", "media", "a.jpg"))
	if err != nil || string(got) != "body of org/1/media/a.jpg" {
		t.Fatalf("copied file: %q, %v", got, err)
	}
	if info, _ := os.Stat(filepath.Join(c.s3Dir(), "org", "1", "media", "a.jpg")); info.Mode().Perm() != 0o600 {
		t.Errorf("the copy is readable by others: %v", info.Mode().Perm())
	}
	st = Status{}
	if err := c.copyObjects(ctx, all, &st); err != nil || st.ObjectsNew != 0 || st.ObjectsLost != 1 {
		t.Fatalf("second copy: %+v, %v", st, err)
	}

	// The store loses a photo; the copy keeps it, and gives it back once.
	if err := blob.Delete(ctx, all[0].Key); err != nil {
		t.Fatal(err)
	}
	st = Status{}
	if err := c.copyObjects(ctx, all, &st); err != nil || st.ObjectsNew != 0 {
		t.Fatalf("copy after a loss: %+v, %v", st, err)
	}
	if _, err := os.Stat(filepath.Join(c.s3Dir(), "org", "1", "media", "a.jpg")); err != nil {
		t.Fatal("the copy lost what the store lost")
	}
	put, missing, err := c.putBack(ctx, all)
	if err != nil || put != 1 || missing != 1 {
		t.Fatalf("put back %d, missing %d, %v", put, missing, err)
	}
	if b, err := blob.Get(ctx, all[0].Key); err != nil || string(b) != "body of org/1/media/a.jpg" {
		t.Fatalf("restored object: %q, %v", b, err)
	}
	if put, _, err := c.putBack(ctx, all); err != nil || put != 0 {
		t.Fatalf("second way back put %d, %v", put, err)
	}

	// A key never writes outside the directory.
	for _, key := range []string{"../outside.jpg", "/etc/passwd", "a/../../b"} {
		if err := c.copyObjects(ctx, []object{{Key: key}}, &Status{}); err == nil {
			t.Errorf("key %q was copied", key)
		}
	}
}

// A dump names two roles of the server in its grants: the one the row
// security is written for and the one the pilot overview reads counts
// with. A restore makes both before it loads the dump, and never changes
// one that is there. CI restores such a dump on a server without them
// (job images, Backup and restore).
func TestRolesBeforeARestore(t *testing.T) {
	want := []string{"megajob_app", "pilotboard_ro"}
	if len(serverRoles) != len(want) {
		t.Fatalf("a restore prepares %d roles, want %d", len(serverRoles), len(want))
	}
	for i, name := range want {
		sql := serverRoles[i]
		if !strings.Contains(sql, "IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '"+name+"')") ||
			!strings.Contains(sql, "CREATE ROLE "+name+" NOLOGIN;") {
			t.Errorf("%s is not made only when missing, unable to sign in:\n%s", name, sql)
		}
		if strings.Contains(sql, "ALTER ROLE") || strings.Contains(sql, "DROP ") {
			t.Errorf("%s: a role that is there must stay as it is:\n%s", name, sql)
		}
	}
	// The overview's role gets nothing from a restore but its existence.
	for _, word := range []string{"GRANT", "BYPASSRLS", "SUPERUSER", "PASSWORD"} {
		if strings.Contains(ensureBoardRole, word) {
			t.Errorf("the overview's role gets %s from a restore", word)
		}
	}
}

func TestPickADump(t *testing.T) {
	c := Config{Dir: t.TempDir()}
	if _, err := c.pick(""); err == nil {
		t.Error("an empty directory gave a dump")
	}
	if err := os.MkdirAll(c.dbDir(), 0o700); err != nil {
		t.Fatal(err)
	}
	for _, n := range []string{"megajob-20261217T013000Z.dump", "megajob-20261218T013000Z.dump", "megajob-20261219T013000Z.dump.part"} {
		if err := os.WriteFile(filepath.Join(c.dbDir(), n), []byte("x"), 0o600); err != nil {
			t.Fatal(err)
		}
	}
	// The newest finished dump; a dump still being written does not count.
	if got, err := c.pick(""); err != nil || got != "megajob-20261218T013000Z.dump" {
		t.Errorf("newest: %q, %v", got, err)
	}
	if got, err := c.pick("megajob-20261217T013000Z.dump"); err != nil || got != "megajob-20261217T013000Z.dump" {
		t.Errorf("named: %q, %v", got, err)
	}
	for _, name := range []string{"megajob-20260101T000000Z.dump", "../megajob-20261217T013000Z.dump", "/etc/passwd", "megajob-20261219T013000Z.dump.part"} {
		if _, err := c.pick(name); err == nil {
			t.Errorf("picked %q", name)
		}
	}
}
