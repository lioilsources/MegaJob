// Command demo creates the sample workspace of the pilot demo: the bathroom
// renovation "Koupelna Vinohrady" with its people, outline, shifts and diary
// (docs/demo.md). It reads the same environment as the api.
//
//	demo                   the first seven addresses of TEST_LOGINS play it
//	demo -logins a@…,b@…   seven logins: coordinator, five craftsmen, customer
//	demo -label B          a second demo on the same day
//
// A login is an e-mail address or a phone number.
//
// It only adds data. Running it twice on one day changes nothing.
package main

import (
	"context"
	"flag"
	"fmt"
	"log/slog"
	"os"
	"sort"
	"strings"

	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/config"
	"github.com/lioilsources/megajob/services/api/internal/demo"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "demo:", err)
		os.Exit(1)
	}
}

func run() error {
	cast := os.Getenv("DEMO_LOGINS")
	if cast == "" {
		cast = os.Getenv("DEMO_PHONES") // the name before e-mail sign-in
	}
	logins := flag.String("logins", cast, "seven e-mail addresses or phone numbers, comma separated: coordinator, five craftsmen, customer (default: the first seven of TEST_LOGINS)")
	flag.StringVar(logins, "phones", cast, "the former name of -logins")
	label := flag.String("label", "", "tells a second demo of the same day apart")
	flag.Parse()

	cfg, err := config.Load()
	if err != nil {
		return err
	}
	fixed, err := auth.ParseTestLogins(cfg.TestLogins)
	if err != nil {
		return err
	}
	in := demo.Input{Label: *label}
	if *logins != "" {
		in.Logins = strings.Split(*logins, ",")
	} else if in.Logins = demo.FirstLogins(cfg.TestLogins); len(in.Logins) < demo.People {
		return fmt.Errorf("TEST_LOGINS has %d logins, the demo needs %d (coordinator, %d craftsmen, customer); add them or pass -logins",
			len(in.Logins), demo.People, demo.Craftsmen)
	}
	for i := range in.Logins {
		in.Logins[i] = strings.TrimSpace(in.Logins[i])
	}

	log := slog.New(slog.NewJSONHandler(os.Stderr, nil))
	ctx := context.Background()
	pool, err := tenancy.Open(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()
	if cfg.S3Endpoint == "" {
		return fmt.Errorf("S3_ENDPOINT is empty: the photos of the demo would be lost when this command ends")
	}
	blob, err := cfg.Blob(log)
	if err != nil {
		return err
	}
	res, err := (&demo.Seeder{Pool: pool, Blob: blob, Log: log}).Run(ctx, in)
	if err != nil {
		return err
	}

	state := "created"
	if res.Existing {
		state = "already there, nothing changed"
	}
	fmt.Printf("workspace: %s (%s)\n", res.Workspace, state)
	for _, p := range res.People {
		// The output shows only a hint of an address: on a server it is
		// half of a test login.
		hint, note := workspaces.PhoneHint(p.Login), ""
		email := strings.Contains(p.Login, "@")
		if email {
			hint = auth.EmailHint(p.Login)
		}
		// A phone gets no SMS and a reserved domain no e-mail: without a
		// fixed code nobody signs in as this person.
		if fixed[p.Login] == "" && !cfg.SMSViaSMTP && (!email || auth.ReservedEmail(p.Login)) {
			note = "  not in TEST_LOGINS: cannot sign in"
		}
		fmt.Printf("  %-12s %-20s %s%s\n", p.Role, p.Name, hint, note)
	}
	if res.Existing {
		return nil
	}
	statuses := make([]string, 0, len(res.Shifts))
	for s, n := range res.Shifts {
		statuses = append(statuses, fmt.Sprintf("%s %d", s, n))
	}
	sort.Strings(statuses)
	fmt.Printf("shifts: %s\nphotos: %d\n", strings.Join(statuses, ", "), res.Photos)
	return nil
}
