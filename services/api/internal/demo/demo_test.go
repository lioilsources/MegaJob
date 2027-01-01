package demo

import (
	"context"
	"math/rand/v2"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/megajob/services/api/internal/phash"
)

func TestScenarioHangsTogether(t *testing.T) {
	sc, err := load()
	if err != nil {
		t.Fatal(err)
	}
	states := map[string]int{}
	for _, sh := range sc.Shifts {
		states[sh.State]++
	}
	// The demo shows every state a shift can be in.
	for _, want := range []string{stateOffered, stateTaken, stateDeclined, stateReleased, stateCancelled, stateWorked} {
		if states[want] == 0 {
			t.Errorf("no shift is %s", want)
		}
	}
	if !strings.Contains(sc.Workspace, "%s") {
		t.Errorf("workspace name %q has no place for the day", sc.Workspace)
	}
}

// Sample photos are JPEG the upload accepts, and no two look alike to the
// photo fingerprint: the demo marks only the one repeat it stages (A6).
func TestPhotosNeverMatch(t *testing.T) {
	rng := rand.New(rand.NewPCG(1, 2))
	var prints []phash.Print
	for i := range 40 {
		kind := []string{"before", "after", "problem", "other"}[i%4]
		b, err := Photo(rng, kind)
		if err != nil {
			t.Fatal(err)
		}
		p, err := phash.Fingerprint(b)
		if err != nil {
			t.Fatalf("%s: %v", kind, err)
		}
		if len(b) > 1<<20 {
			t.Errorf("%s photo has %d bytes", kind, len(b))
		}
		for j, q := range prints {
			if d := phash.Distance(p.PHash, q.PHash); d <= phash.Similar*2 || p.SHA256 == q.SHA256 {
				t.Errorf("photos %d and %d are %d bits apart", j, i, d)
			}
		}
		prints = append(prints, p)
	}
	if _, err := Photo(rng, "selfie"); err == nil {
		t.Error("unknown kind drawn")
	}
}

func TestWorkdaySkipsWeekends(t *testing.T) {
	wed := time.Date(2026, 11, 18, 0, 0, 0, 0, time.UTC)
	for n, want := range map[int]string{0: "2026-11-18", 1: "2026-11-19", 3: "2026-11-23", -2: "2026-11-16", -3: "2026-11-13", 8: "2026-11-30"} {
		if got := workday(wed, n).Format(time.DateOnly); got != want {
			t.Errorf("workday(%d) = %s, want %s", n, got, want)
		}
	}
}

func TestFirstLogins(t *testing.T) {
	got := FirstLogins(" klara@example.com:111111, +420700000002:222222 ,,petr@example.com:333333")
	if strings.Join(got, " ") != "klara@example.com +420700000002 petr@example.com" {
		t.Errorf("got %v", got)
	}
	nine := strings.Repeat("klara@example.com:111111,", 9)
	if n := len(FirstLogins(nine)); n != People {
		t.Errorf("took %d logins, want %d", n, People)
	}
}

// The cast is checked before anything is written.
func TestRunNeedsItsCast(t *testing.T) {
	s := &Seeder{}
	if _, err := s.Run(context.Background(), Input{Logins: []string{"klara@example.com"}}); err == nil || !strings.Contains(err.Error(), "1 logins") {
		t.Errorf("one login: %v", err)
	}
	twice := []string{"klara@example.com", "Klara@Example.com", "+420700000003", "+420700000004", "+420700000005", "+420700000006", "+420700000007"}
	if _, err := s.Run(context.Background(), Input{Logins: twice}); err == nil || !strings.Contains(err.Error(), "login 2") {
		t.Errorf("an address twice: %v", err)
	}
	bad := []string{"klara@example.com", "petr", "+420700000003", "+420700000004", "+420700000005", "+420700000006", "+420700000007"}
	if _, err := s.Run(context.Background(), Input{Logins: bad}); err == nil || !strings.Contains(err.Error(), "login 2") {
		t.Errorf("not an address: %v", err)
	}
}
