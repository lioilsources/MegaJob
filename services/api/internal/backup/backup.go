// Package backup keeps a second copy of what MegaJob stores: a dump of the
// database every day and every photo and voice note of the object store,
// in one directory (docs/deploy.md, Zálohy). It can prove a dump restores.
//
// The copy holds phone numbers, photos and voice notes. Keep the directory
// as private as the database.
package backup

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/lioilsources/ol1n_platform_kit/storage"
)

// Config says what to copy and where.
type Config struct {
	DatabaseURL string
	Dir         string        // db/ holds the dumps, s3/ the objects
	Keep        time.Duration // how long a dump stays
	Blob        storage.Blob
	// Reopen makes a new client of the store, for waiting on a store that
	// is starting. Without it there is one try.
	Reopen func() (storage.Blob, error)
	Log    *slog.Logger
	Now    func() time.Time
}

// Status is the last backup that went through; it is kept in the directory.
type Status struct {
	At          time.Time `json:"at"`
	Dump        string    `json:"dump"`
	DumpBytes   int64     `json:"dump_bytes"`
	Objects     int       `json:"objects"`      // in the database
	ObjectsNew  int       `json:"objects_new"`  // copied this time
	ObjectsLost int       `json:"objects_lost"` // in the database, gone from the store
}

const (
	dumpPrefix = "megajob-"
	dumpSuffix = ".dump"
	statusFile = "last-success.json"
)

func (c Config) dbDir() string { return filepath.Join(c.Dir, "db") }
func (c Config) s3Dir() string { return filepath.Join(c.Dir, "s3") }

// pgEnv turns the database URL into the variables pg_dump and pg_restore
// read, so the password is never on a command line.
func pgEnv(databaseURL, database string) ([]string, error) {
	cfg, err := pgconn.ParseConfig(databaseURL)
	if err != nil {
		return nil, errors.New("backup: DATABASE_URL is not a database address")
	}
	if database == "" {
		database = cfg.Database
	}
	env := append(os.Environ(), "PGHOST="+cfg.Host, fmt.Sprintf("PGPORT=%d", cfg.Port), "PGUSER="+cfg.User,
		"PGPASSWORD="+cfg.Password, "PGDATABASE="+database)
	if cfg.TLSConfig == nil {
		env = append(env, "PGSSLMODE=disable")
	}
	return env, nil
}

// run starts a PostgreSQL tool; its own messages go to the log.
func (c Config) run(ctx context.Context, env []string, name string, args ...string) error {
	cmd := exec.CommandContext(ctx, name, args...)
	cmd.Env = env
	out, err := cmd.CombinedOutput()
	if err != nil {
		return fmt.Errorf("%s: %w: %s", name, err, strings.TrimSpace(string(out)))
	}
	return nil
}

// Once makes one backup: a new dump, the objects not copied yet, and old
// dumps removed. A dump is written under another name and renamed when it
// is whole, so a file named *.dump is always a finished one.
func (c Config) Once(ctx context.Context) (Status, error) {
	now := c.Now().UTC()
	st := Status{At: now}
	for _, d := range []string{c.dbDir(), c.s3Dir()} {
		if err := os.MkdirAll(d, 0o700); err != nil {
			return st, fmt.Errorf("backup: %w", err)
		}
	}
	env, err := pgEnv(c.DatabaseURL, "")
	if err != nil {
		return st, err
	}
	st.Dump = dumpPrefix + now.Format("20060102T150405Z") + dumpSuffix
	final := filepath.Join(c.dbDir(), st.Dump)
	part := final + ".part"
	defer os.Remove(part)
	if err := c.run(ctx, env, "pg_dump", "--format=custom", "--no-owner", "--file", part); err != nil {
		return st, fmt.Errorf("backup: %w", err)
	}
	if err := os.Chmod(part, 0o600); err != nil {
		return st, fmt.Errorf("backup: %w", err)
	}
	info, err := os.Stat(part)
	if err != nil || info.Size() == 0 {
		return st, fmt.Errorf("backup: the dump is empty (%v)", err)
	}
	st.DumpBytes = info.Size()
	if err := os.Rename(part, final); err != nil {
		return st, fmt.Errorf("backup: %w", err)
	}
	if err := c.objects(ctx, &st); err != nil {
		return st, err
	}
	if err := c.prune(now); err != nil {
		return st, err
	}
	b, err := json.Marshal(st)
	if err != nil {
		return st, err
	}
	if err := os.WriteFile(filepath.Join(c.Dir, statusFile), b, 0o600); err != nil {
		return st, fmt.Errorf("backup: %w", err)
	}
	return st, nil
}

// objectKeys lists every photo and voice note the database knows.
const objectKeys = `SELECT storage_key, content_type FROM media
	UNION ALL SELECT storage_key, content_type FROM voice_notes ORDER BY 1`

// object is one stored photo or voice note.
type object struct{ Key, ContentType string }

func (c Config) connect(ctx context.Context, database string) (*pgx.Conn, error) {
	cfg, err := pgx.ParseConfig(c.DatabaseURL)
	if err != nil {
		return nil, errors.New("backup: DATABASE_URL is not a database address")
	}
	if database != "" {
		cfg.Database = database
	}
	conn, err := pgx.ConnectConfig(ctx, cfg)
	if err != nil {
		return nil, errors.New("backup: cannot connect to the database")
	}
	return conn, nil
}

func listObjects(ctx context.Context, conn *pgx.Conn) ([]object, error) {
	rows, err := conn.Query(ctx, objectKeys)
	if err != nil {
		return nil, fmt.Errorf("backup: objects: %w", err)
	}
	out, err := pgx.CollectRows(rows, pgx.RowToStructByPos[object])
	if err != nil {
		return nil, fmt.Errorf("backup: objects: %w", err)
	}
	return out, nil
}

// file is where the copy keeps an object. A key that would leave the
// directory is refused.
func (c Config) file(key string) (string, error) {
	rel := filepath.FromSlash(key)
	if !filepath.IsLocal(rel) {
		return "", fmt.Errorf("backup: object key %q leaves the directory", key)
	}
	return filepath.Join(c.s3Dir(), rel), nil
}

// objects copies the photos and voice notes the database knows and the
// directory does not have yet.
func (c Config) objects(ctx context.Context, st *Status) error {
	// A new client every night: the S3 client remembers a failure of its
	// first use for good, and the loop must get over a store that was down.
	if c.Reopen != nil {
		blob, err := c.Reopen()
		if err != nil {
			return fmt.Errorf("backup: object store: %w", err)
		}
		c.Blob = blob
	}
	conn, err := c.connect(ctx, "")
	if err != nil {
		return err
	}
	defer conn.Close(ctx)
	all, err := listObjects(ctx, conn)
	if err != nil {
		return err
	}
	return c.copyObjects(ctx, all, st)
}

// copyObjects brings the objects the directory lacks from the store. An
// object never changes once stored, so a file that exists is a file that
// is done. Nothing is ever removed here: what was deleted from the store
// stays in the copy.
func (c Config) copyObjects(ctx context.Context, all []object, st *Status) error {
	st.Objects = len(all)
	for _, o := range all {
		dst, err := c.file(o.Key)
		if err != nil {
			return err
		}
		if _, err := os.Stat(dst); err == nil {
			continue
		}
		body, err := c.Blob.Get(ctx, o.Key)
		if errors.Is(err, storage.ErrNotFound) {
			// The upload stores the object before the row commits; a row
			// without its object should not exist. Say so and go on.
			st.ObjectsLost++
			c.Log.Error("backup: object is in the database and not in the store", "key", o.Key)
			continue
		} else if err != nil {
			return fmt.Errorf("backup: object %s: %w", o.Key, err)
		}
		if err := os.MkdirAll(filepath.Dir(dst), 0o700); err != nil {
			return fmt.Errorf("backup: %w", err)
		}
		if err := os.WriteFile(dst+".part", body, 0o600); err != nil {
			return fmt.Errorf("backup: %w", err)
		}
		if err := os.Rename(dst+".part", dst); err != nil {
			return fmt.Errorf("backup: %w", err)
		}
		st.ObjectsNew++
	}
	return nil
}

// dumps lists the finished dumps, oldest first.
func (c Config) dumps() ([]string, error) {
	entries, err := os.ReadDir(c.dbDir())
	if errors.Is(err, fs.ErrNotExist) {
		return nil, nil
	} else if err != nil {
		return nil, fmt.Errorf("backup: %w", err)
	}
	var out []string
	for _, e := range entries {
		if n := e.Name(); !e.IsDir() && strings.HasPrefix(n, dumpPrefix) && strings.HasSuffix(n, dumpSuffix) {
			out = append(out, n)
		}
	}
	sort.Strings(out) // the name carries the time
	return out, nil
}

// prune removes dumps older than Keep, never the newest one.
func (c Config) prune(now time.Time) error {
	names, err := c.dumps()
	if err != nil || len(names) == 0 {
		return err
	}
	for _, n := range names[:len(names)-1] {
		at, err := time.Parse("20060102T150405Z", strings.TrimSuffix(strings.TrimPrefix(n, dumpPrefix), dumpSuffix))
		if err != nil || now.Sub(at) <= c.Keep {
			continue
		}
		if err := os.Remove(filepath.Join(c.dbDir(), n)); err != nil {
			return fmt.Errorf("backup: %w", err)
		}
		c.Log.Info("backup: old dump removed", "dump", n)
	}
	return nil
}

// Last reads the status of the last backup that went through.
func (c Config) Last() (Status, error) {
	var st Status
	b, err := os.ReadFile(filepath.Join(c.Dir, statusFile))
	if err != nil {
		return st, errors.New("backup: no backup has finished yet")
	}
	if err := json.Unmarshal(b, &st); err != nil {
		return st, fmt.Errorf("backup: status: %w", err)
	}
	return st, nil
}

// Check fails when the last backup is older than maxAge: the container's
// health check.
func (c Config) Check(maxAge time.Duration) error {
	st, err := c.Last()
	if err != nil {
		return err
	}
	if age := c.Now().Sub(st.At); age > maxAge {
		return fmt.Errorf("backup: the last backup is %s old", age.Round(time.Minute))
	}
	return nil
}

// NextAt is the next moment the clock shows hh:mm in loc after now.
func NextAt(now time.Time, hhmm string, loc *time.Location) (time.Time, error) {
	t, err := time.Parse("15:04", hhmm)
	if err != nil {
		return time.Time{}, fmt.Errorf("backup: BACKUP_AT %q is not a time like 02:30", hhmm)
	}
	n := now.In(loc)
	next := time.Date(n.Year(), n.Month(), n.Day(), t.Hour(), t.Minute(), 0, 0, loc)
	if !next.After(now) {
		next = time.Date(n.Year(), n.Month(), n.Day()+1, t.Hour(), t.Minute(), 0, 0, loc)
	}
	return next, nil
}

// Loop backs up every day at hh:mm, and at once when the last backup is
// older than a day (a new stack, or the machine was off at the time). A
// failed backup is tried again every five minutes until one goes through.
func (c Config) Loop(ctx context.Context, hhmm string, loc *time.Location) error {
	if _, err := NextAt(c.Now(), hhmm, loc); err != nil {
		return err
	}
	sleep := func(d time.Duration) bool {
		select {
		case <-ctx.Done():
			return false
		case <-time.After(d):
			return true
		}
	}
	for {
		if c.Check(24*time.Hour) == nil {
			next, _ := NextAt(c.Now(), hhmm, loc)
			c.Log.Info("backup: waiting", "next", next.Format(time.RFC3339))
			if !sleep(next.Sub(c.Now())) {
				return nil
			}
		}
		for {
			st, err := c.Once(ctx)
			if err == nil {
				c.Log.Info("backup ok", "dump", st.Dump, "dump_bytes", st.DumpBytes, "objects", st.Objects,
					"objects_new", st.ObjectsNew, "objects_lost", st.ObjectsLost)
				break
			}
			if ctx.Err() != nil {
				return nil
			}
			c.Log.Error("backup FAILED, retrying in 5 minutes", "err", err)
			if !sleep(5 * time.Minute) {
				return nil
			}
		}
	}
}
