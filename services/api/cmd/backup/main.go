// Command backup keeps a second copy of the database and the object store
// (docs/deploy.md, Zálohy). It reads the same environment as the api, plus
// BACKUP_DIR (/backups), BACKUP_KEEP_DAYS (14) and BACKUP_AT (02:30, Prague).
//
//	backup                  every day at BACKUP_AT, and now if a day was missed
//	backup once             one backup now
//	backup check            fails when the last backup is older than 26 hours
//	backup restore-test     restores the newest dump into a scratch database and drops it
//	backup restore [dump]   makes a dump (the newest) the live database and puts the
//	                        missing objects back; the old database is kept under another name
//	backup restore-objects  only puts objects missing in the store back from the copy
//	backup photos           counts the stored photos that still carry camera metadata; only reads
//
// It needs pg_dump and pg_restore of the server's version on the PATH.
package main

import (
	"context"
	"fmt"
	"log/slog"
	"os"
	"os/signal"
	"sort"
	"strconv"
	"syscall"
	"time"
	_ "time/tzdata" // the image of the database may lack the zone files

	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/backup"
	"github.com/lioilsources/megajob/services/api/internal/config"
)

func main() {
	if err := run(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func env(name, fallback string) string {
	if v := os.Getenv(name); v != "" {
		return v
	}
	return fallback
}

func run(args []string) error {
	cmd := "loop"
	if len(args) > 0 {
		cmd = args[0]
	}
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	c := backup.Config{Dir: env("BACKUP_DIR", "/backups"), Log: log, Now: time.Now}
	if cmd == "check" {
		// No database, no store: the health check only reads the status file.
		return c.Check(26 * time.Hour)
	}
	days, err := strconv.Atoi(env("BACKUP_KEEP_DAYS", "14"))
	if err != nil || days < 1 {
		return fmt.Errorf("backup: BACKUP_KEEP_DAYS must be a number of days")
	}
	c.Keep = time.Duration(days) * 24 * time.Hour
	cfg, err := config.Load()
	if err != nil {
		return err
	}
	c.DatabaseURL = cfg.DatabaseURL
	if cfg.S3Endpoint == "" {
		return fmt.Errorf("backup: S3_ENDPOINT is empty: there is no object store to copy")
	}
	c.Reopen = func() (storage.Blob, error) { return cfg.Blob(log) }
	if c.Blob, err = c.Reopen(); err != nil {
		return err
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	switch cmd {
	case "loop":
		prague, err := time.LoadLocation("Europe/Prague")
		if err != nil {
			return err
		}
		return c.Loop(ctx, env("BACKUP_AT", "02:30"), prague)
	case "once":
		st, err := c.Once(ctx)
		if err != nil {
			return err
		}
		fmt.Printf("backup ok: %s (%d bytes), objects %d, new %d, lost %d\n", st.Dump, st.DumpBytes, st.Objects, st.ObjectsNew, st.ObjectsLost)
		return nil
	case "restore-test":
		r, err := c.RestoreTest(ctx)
		report(r)
		if err != nil {
			return err
		}
		fmt.Printf("objects: %d in the dump, all in the copy\nrestore test ok, scratch database dropped\n", r.Objects)
		return nil
	case "restore":
		dump := ""
		if len(args) > 1 {
			dump = args[1]
		}
		r, err := c.Restore(ctx, dump)
		report(r)
		if err != nil {
			return err
		}
		if r.Kept != "" {
			fmt.Printf("the database that was live is kept as %s\n", r.Kept)
		}
		fmt.Printf("objects put back: %d, in neither the store nor the copy: %d\nrestore ok\n", r.ObjectsPut, r.ObjectsMissing)
		return nil
	case "restore-objects":
		put, missing, err := c.RestoreObjects(ctx)
		fmt.Printf("objects put back: %d, in neither the store nor the copy: %d\n", put, missing)
		return err
	case "photos":
		a, err := c.Photos(ctx)
		if err != nil {
			return err
		}
		fmt.Printf("photos: %d, with camera metadata: %d, unreadable: %d, missing in the store: %d\n",
			a.Photos, a.WithMetadata, a.Unreadable, a.Missing)
		for _, k := range a.Keys {
			fmt.Println(k)
		}
		if a.WithMetadata+a.Unreadable > 0 {
			return fmt.Errorf("backup: %d stored photos are not clean", a.WithMetadata+a.Unreadable)
		}
		return nil
	}
	return fmt.Errorf("backup: unknown command %q (loop, once, check, restore-test, restore, restore-objects, photos)", cmd)
}

// report prints what a restore loaded.
func report(r backup.Restored) {
	if r.Dump != "" {
		fmt.Printf("dump: %s\n", r.Dump)
	}
	names := make([]string, 0, len(r.Rows))
	for t := range r.Rows {
		names = append(names, t)
	}
	sort.Strings(names)
	for _, t := range names {
		if r.Live != nil {
			fmt.Printf("  %-16s %6d rows (live now %d)\n", t, r.Rows[t], r.Live[t])
		} else {
			fmt.Printf("  %-16s %6d rows\n", t, r.Rows[t])
		}
	}
}
