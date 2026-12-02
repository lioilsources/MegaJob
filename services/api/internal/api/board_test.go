package api

import (
	"context"
	"net/http"
	"strings"
	"testing"
	"time"
)

// Acceptance (1.10, A10): a shift without a check-in 20 minutes after its
// window started warns the coordinators, once; the board shows it late
// until the craftsman arrives. (The console reloads the board on its own.)
func TestBoard(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	ctx := context.Background()
	prague := func(h, m int) time.Time { return time.Date(2026, 11, 2, h-1, m, 0, 0, time.UTC) } // CET
	hs.now = prague(6, 0)
	job := hs.jobFor(coordA, wsA, "Koupelna")
	s1 := hs.offer(coordA, job, "bd-s1", provider, "2026-11-02", "07:30", "07:39")
	s2 := hs.offer(coordA, job, "bd-s2", provider, "2026-11-02", "07:40", "15:00")
	for i, s := range []string{s1, s2} {
		if st, body := hs.do("POST", "/v1/shifts/"+s+"/accept", "bd-acc-"+string(rune('a'+i)), crafts, nil); st != http.StatusOK {
			t.Fatalf("accept: %d %v", st, body)
		}
	}
	late := func(now time.Time) int {
		n, err := hs.craft.LateDue(ctx, now)
		if err != nil {
			t.Fatal(err)
		}
		return n
	}
	checkIn := func(shift, key string) {
		if st, body := hs.do("POST", "/v1/shifts/"+shift+"/presence", key, crafts, map[string]any{"kind": "check_in",
			"lat": 50.1, "lon": 14.4, "accuracy_m": 10, "captured_at": hs.now.Format(time.RFC3339)}); st != http.StatusOK {
			t.Fatalf("check-in: %d %v", st, body)
		}
	}

	// A10: 19 minutes after the start nothing; 21 minutes after, one warning.
	if n := late(prague(7, 49)); n != 0 {
		t.Fatalf("too early: %d", n)
	}
	hs.now = prague(7, 51)
	if n := late(hs.now); n != 1 {
		t.Fatalf("A10 late: %d", n)
	}
	if n := late(hs.now); n != 0 {
		t.Fatalf("A10 warned twice: %d", n)
	}
	if hs.notifications("+420600000021", "shift_late") != 1 {
		t.Fatal("A10: coordinator not warned")
	}
	if !strings.Contains(hs.auditActions(s1), "shift.late") {
		t.Fatal("late not audited")
	}
	checkIn(s2, "bd-in-2") // on time for the second shift

	hs.now = prague(8, 5)
	if n := late(hs.now); n != 0 {
		t.Fatalf("an arrived shift warned: %d", n)
	}
	st, b := hs.do("GET", "/v1/w/"+wsA+"/board", "", coordA, nil)
	if st != http.StatusOK || b["day"] != "2026-11-02" {
		t.Fatalf("board: %d %v", st, b)
	}
	shifts := b["shifts"].([]any)
	alerts := b["alerts"].([]any)
	first, second := shifts[0].(map[string]any), shifts[1].(map[string]any)
	if len(shifts) != 2 || first["id"] != s1 || first["late"] != true || second["late"] != false ||
		second["status"] != "checked_in" || first["project_title"] != "Koupelna" {
		t.Fatalf("A10 board: %v", shifts)
	}
	if len(alerts) != 1 || alerts[0].(map[string]any)["type"] != "shift_late" ||
		alerts[0].(map[string]any)["payload"].(map[string]any)["window_start"] != "07:30" {
		t.Fatalf("A10 alerts: %v", alerts)
	}

	// The craftsman arrives late: the board says so no more.
	checkIn(s1, "bd-in-1")
	if _, b := hs.do("GET", "/v1/w/"+wsA+"/board?day=2026-11-02", "", coordA, nil); b["shifts"].([]any)[0].(map[string]any)["late"] != false {
		t.Fatalf("arrived still late: %v", b)
	}
	if st, _ := hs.do("GET", "/v1/w/"+wsA+"/board", "", crafts, nil); st != http.StatusNotFound {
		t.Fatalf("not a member: %d", st)
	}
}
