package backup

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/storage"
)

// tables are counted after a restore: one of each kind of data.
var tables = []string{"users", "organizations", "projects", "shifts", "presence_events", "media", "voice_notes",
	"diary_entries", "audit_events"}

// ensureAppRole makes the role the row security of the schema is written
// for, as migrations/00001_base.sql does. Roles belong to the server, not
// to a database, so a dump does not carry them: a new server needs the
// role before the grants of the dump can be restored.
const ensureAppRole = `DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'megajob_app') THEN
    CREATE ROLE megajob_app NOLOGIN;
  END IF;
  EXECUTE format('GRANT megajob_app TO %I', current_user);
END
$$`

// ensureBoardRole makes the role the private pilot overview counts rows
// with (its setup grants it single columns of this database), when the
// server lacks it. The grants are part of the database, so every dump
// taken since carries them; the role belongs to the server. A new server
// would stop pg_restore at the first of those grants. Made here the role
// cannot sign in and bypasses nothing: the overview's own setup gives it
// that on the server it runs on. A role that is there stays as it is.
const ensureBoardRole = `DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pilotboard_ro') THEN
    CREATE ROLE pilotboard_ro NOLOGIN;
  END IF;
END
$$`

// serverRoles are made before a dump is loaded: the roles its grants name.
var serverRoles = []string{ensureAppRole, ensureBoardRole}

// Restored is the result of a restore, a test one or a real one.
type Restored struct {
	Dump string
	// Rows of the main tables in the restored dump and, for a test, in the
	// live database now (the live one may have grown since the dump).
	Rows, Live map[string]int64
	// Objects the dump refers to, and how many of them the copy lacks.
	Objects, ObjectsMissing int
	// A real restore: the database that was live before (kept, never
	// dropped) and the objects put back into the store.
	Kept       string
	ObjectsPut int
}

func count(ctx context.Context, conn *pgx.Conn) (map[string]int64, error) {
	out := map[string]int64{}
	for _, t := range tables {
		var n int64
		if err := conn.QueryRow(ctx, "SELECT count(*) FROM "+pgx.Identifier{t}.Sanitize()).Scan(&n); err != nil {
			return nil, fmt.Errorf("backup: count %s: %w", t, err)
		}
		out[t] = n
	}
	return out, nil
}

// pick names the dump to restore: the given one, or the newest.
func (c Config) pick(dump string) (string, error) {
	names, err := c.dumps()
	if err != nil {
		return "", err
	}
	switch {
	case len(names) == 0:
		return "", errors.New("backup: no dump to restore")
	case dump == "":
		return names[len(names)-1], nil
	case !slices.Contains(names, dump):
		return "", fmt.Errorf("backup: no dump %q in the backup directory (give the file name only)", dump)
	}
	return dump, nil
}

// load restores a dump into a new database made for it and counts what
// came. When the dump does not restore, the new database is dropped again:
// it is the command's own and holds nothing but the failed attempt.
func (c Config) load(ctx context.Context, admin *pgx.Conn, database, dump string, out *Restored) error {
	for _, role := range serverRoles {
		if _, err := admin.Exec(ctx, role); err != nil {
			return fmt.Errorf("backup: role: %w", err)
		}
	}
	if _, err := admin.Exec(ctx, "CREATE DATABASE "+pgx.Identifier{database}.Sanitize()); err != nil {
		return fmt.Errorf("backup: new database: %w", err)
	}
	err := func() error {
		env, err := pgEnv(c.DatabaseURL, database)
		if err != nil {
			return err
		}
		if err := c.run(ctx, env, "pg_restore", "--no-owner", "--exit-on-error", "--dbname", database,
			filepath.Join(c.dbDir(), dump)); err != nil {
			return fmt.Errorf("backup: %w", err)
		}
		restored, err := c.connect(ctx, database)
		if err != nil {
			return err
		}
		defer restored.Close(ctx)
		if out.Rows, err = count(ctx, restored); err != nil {
			return err
		}
		objects, err := listObjects(ctx, restored)
		if err != nil {
			return err
		}
		out.Objects = len(objects)
		for _, o := range objects {
			file, err := c.file(o.Key)
			if err != nil {
				return err
			}
			if _, err := os.Stat(file); err != nil {
				out.ObjectsMissing++
			}
		}
		return nil
	}()
	if err != nil {
		c.drop(ctx, admin, database)
	}
	return err
}

// drop removes a database this command created a moment ago. It is never
// given the name of a database that was live.
func (c Config) drop(ctx context.Context, admin *pgx.Conn, database string) {
	if _, err := admin.Exec(context.WithoutCancel(ctx), "DROP DATABASE IF EXISTS "+pgx.Identifier{database}.Sanitize()+" WITH (FORCE)"); err != nil {
		c.Log.Error("backup: the scratch database stays, drop it by hand", "database", database, "err", err)
	}
}

// RestoreTest proves that the newest dump restores. It loads it into a
// scratch database on the same server, counts the main tables, checks that
// the copy has every object the dump refers to, and drops the scratch
// database again. The live database is only read.
func (c Config) RestoreTest(ctx context.Context) (Restored, error) {
	var out Restored
	var err error
	if out.Dump, err = c.pick(""); err != nil {
		return out, err
	}
	live, err := c.connect(ctx, "")
	if err != nil {
		return out, err
	}
	defer live.Close(ctx)
	if out.Live, err = count(ctx, live); err != nil {
		return out, err
	}
	scratch := "megajob_restore_test_" + c.Now().UTC().Format("20060102150405")
	if err := c.load(ctx, live, scratch, out.Dump, &out); err != nil {
		return out, err
	}
	c.drop(ctx, live, scratch)
	switch {
	case out.Live["users"] > 0 && out.Rows["users"] == 0:
		return out, errors.New("backup: the restored dump has no users")
	case out.ObjectsMissing > 0:
		return out, fmt.Errorf("backup: the copy lacks %d of %d objects of the dump", out.ObjectsMissing, out.Objects)
	}
	return out, nil
}

// Restore brings a dump back as the live database and the missing objects
// back into the store. The dump goes into a new database first; only when
// it restored whole do the two swap names. The database that was live is
// kept under the name in Restored.Kept: nothing is dropped. Nothing may be
// connected to the live database meanwhile (stop the api and the worker).
func (c Config) Restore(ctx context.Context, dump string) (Restored, error) {
	var out Restored
	var err error
	if out.Dump, err = c.pick(dump); err != nil {
		return out, err
	}
	cfg, err := pgx.ParseConfig(c.DatabaseURL)
	if err != nil {
		return out, errors.New("backup: DATABASE_URL is not a database address")
	}
	live := cfg.Database
	// The store first: a restored database whose photos cannot follow is
	// half a restore.
	if c.Blob, err = c.store(ctx); err != nil {
		return out, err
	}
	// Renaming a database needs a connection to another one.
	admin, err := c.connect(ctx, "postgres")
	if err != nil {
		return out, err
	}
	defer admin.Close(ctx)
	var busy int
	if err := admin.QueryRow(ctx, "SELECT count(*) FROM pg_stat_activity WHERE datname = $1 AND backend_type = 'client backend'", live).Scan(&busy); err != nil {
		return out, fmt.Errorf("backup: %w", err)
	}
	if busy > 0 {
		return out, fmt.Errorf("backup: %d connections use the database %s; stop what writes first (docker compose stop api worker backup)", busy, live)
	}
	stamp := c.Now().UTC().Format("20060102150405")
	fresh := live + "_restore_" + stamp
	if err := c.load(ctx, admin, fresh, out.Dump, &out); err != nil {
		return out, err
	}
	if out.Rows["users"] == 0 {
		c.drop(ctx, admin, fresh)
		return out, errors.New("backup: the dump has no users; the live database stays as it is")
	}
	var exists bool
	if err := admin.QueryRow(ctx, "SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname = $1)", live).Scan(&exists); err != nil {
		return out, fmt.Errorf("backup: %w", err)
	}
	if exists {
		kept := live + "_before_" + stamp
		rename := "ALTER DATABASE " + pgx.Identifier{live}.Sanitize() + " RENAME TO " + pgx.Identifier{kept}.Sanitize()
		// The server's own vacuum may be in the database for a moment.
		for try := 1; ; try++ {
			if _, err = admin.Exec(ctx, rename); err == nil || try == 5 {
				break
			}
			select {
			case <-ctx.Done():
			case <-time.After(2 * time.Second):
			}
		}
		if err != nil {
			return out, fmt.Errorf("backup: the dump is restored as %s, but the live database could not be moved aside: %w", fresh, err)
		}
		out.Kept = kept
	}
	if _, err := admin.Exec(ctx, "ALTER DATABASE "+pgx.Identifier{fresh}.Sanitize()+" RENAME TO "+pgx.Identifier{live}.Sanitize()); err != nil {
		return out, fmt.Errorf("backup: the dump is restored as %s and the old database is %s; rename by hand: %w", fresh, out.Kept, err)
	}
	conn, err := c.connect(ctx, "")
	if err != nil {
		return out, err
	}
	defer conn.Close(ctx)
	all, err := listObjects(ctx, conn)
	if err != nil {
		return out, err
	}
	out.ObjectsPut, out.ObjectsMissing, err = c.putBack(ctx, all)
	return out, err
}

// store waits until the object store answers; one that has just started
// may need a moment. The S3 client remembers its first failure for good,
// so every try takes a new client.
func (c Config) store(ctx context.Context) (storage.Blob, error) {
	blob := c.Blob
	for try := 1; ; try++ {
		err := blob.Ping(ctx)
		if err == nil {
			return blob, nil
		}
		if try == 30 || c.Reopen == nil {
			return nil, fmt.Errorf("backup: object store: %w", err)
		}
		select {
		case <-ctx.Done():
			return nil, ctx.Err()
		case <-time.After(2 * time.Second):
		}
		if blob, err = c.Reopen(); err != nil {
			return nil, fmt.Errorf("backup: object store: %w", err)
		}
	}
}

// RestoreObjects puts back into the object store every photo and voice
// note the database knows and the store lacks. Objects that are in the
// store stay as they are.
func (c Config) RestoreObjects(ctx context.Context) (put, missing int, err error) {
	if c.Blob, err = c.store(ctx); err != nil {
		return 0, 0, err
	}
	conn, err := c.connect(ctx, "")
	if err != nil {
		return 0, 0, err
	}
	defer conn.Close(ctx)
	all, err := listObjects(ctx, conn)
	if err != nil {
		return 0, 0, err
	}
	return c.putBack(ctx, all)
}

func (c Config) putBack(ctx context.Context, all []object) (put, missing int, err error) {
	// A new store has no bucket yet; Ping makes it.
	if err := c.Blob.Ping(ctx); err != nil {
		return 0, 0, fmt.Errorf("backup: object store: %w", err)
	}
	for _, o := range all {
		// A limit of zero reads nothing: it only tells whether the object is there.
		_, err := c.Blob.GetLimited(ctx, o.Key, 0)
		if err == nil || errors.Is(err, storage.ErrTooLarge) {
			continue
		} else if !errors.Is(err, storage.ErrNotFound) {
			return put, missing, fmt.Errorf("backup: object %s: %w", o.Key, err)
		}
		file, err := c.file(o.Key)
		if err != nil {
			return put, missing, err
		}
		body, err := os.ReadFile(file)
		if err != nil {
			missing++
			c.Log.Error("backup: object is in neither the store nor the copy", "key", o.Key)
			continue
		}
		if err := c.Blob.Put(ctx, o.Key, o.ContentType, body); err != nil {
			return put, missing, fmt.Errorf("backup: object %s: %w", o.Key, err)
		}
		put++
	}
	return put, missing, nil
}
