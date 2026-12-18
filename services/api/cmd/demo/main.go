// Command demo creates the sample workspace of the pilot demo: the bathroom
// renovation "Koupelna Vinohrady" with its people, outline, shifts and diary
// (docs/demo.md). It reads the same environment as the api.
//
//	demo                      the first seven numbers of TEST_LOGINS play it
//	demo -phones +420…,+420…  seven numbers: coordinator, five craftsmen, customer
//	demo -label B             a second demo on the same day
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
	phones := flag.String("phones", os.Getenv("DEMO_PHONES"), "seven phone numbers, comma separated: coordinator, five craftsmen, customer (default: the first seven of TEST_LOGINS)")
	label := flag.String("label", "", "tells a second demo of the same day apart")
	flag.Parse()

	cfg, err := config.Load()
	if err != nil {
		return err
	}
	logins, err := auth.ParseTestLogins(cfg.TestLogins)
	if err != nil {
		return err
	}
	in := demo.Input{Label: *label}
	if *phones != "" {
		in.Phones = strings.Split(*phones, ",")
	} else if in.Phones = demo.FirstPhones(cfg.TestLogins); len(in.Phones) < demo.People {
		return fmt.Errorf("TEST_LOGINS has %d numbers, the demo needs %d (coordinator, %d craftsmen, customer); add them or pass -phones",
			len(in.Phones), demo.People, demo.Craftsmen)
	}
	for i := range in.Phones {
		in.Phones[i] = strings.TrimSpace(in.Phones[i])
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
		// Numbers are personal data: the output shows only their ends.
		note := ""
		if n, err := auth.NormalizePhone(p.Phone); err == nil && cfg.SMTPAddr == "" && logins[n] == "" {
			note = "  not in TEST_LOGINS: cannot sign in without an SMS gateway"
		}
		fmt.Printf("  %-12s %-20s %s%s\n", p.Role, p.Name, workspaces.PhoneHint(p.Phone), note)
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
