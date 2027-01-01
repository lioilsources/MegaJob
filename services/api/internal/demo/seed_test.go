package demo

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/board"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/dbtest"
	"github.com/lioilsources/megajob/services/api/internal/inbox"
	"github.com/lioilsources/megajob/services/api/internal/media"
	"github.com/lioilsources/megajob/services/api/internal/network"
	"github.com/lioilsources/megajob/services/api/internal/projects"
)

// Acceptance (pilot M2): one command creates the demo job "Koupelna
// Vinohrady" with a coordinator, five craftsmen, a customer, an outline,
// shifts in every state and a diary with photos, and each of them sees it
// through the same services as the console and the app.
func TestKoupelnaVinohrady(t *testing.T) {
	pool := dbtest.Pool(t)
	ctx := context.Background()
	blob := storage.NewMemory("memory://demo")
	// A Wednesday at ten: the craftsman of today's shift is on site, the
	// morning's short shift is overdue.
	now := time.Date(2026, 11, 18, 10, 0, 0, 0, craft.Prague)
	clock := func() time.Time { return now }
	// The cast signs in by e-mail, as on the server; one craftsman has only
	// a phone number, which the api still takes.
	logins := []string{"klara@example.com", "petr@example.com", "mykola@example.com", "+420700000004", "jiri@example.com",
		"lenka@example.com", "jana@example.com"}
	run := func(label string) Result {
		t.Helper()
		res, err := (&Seeder{Pool: pool, Blob: blob, Now: clock}).Run(ctx, Input{Logins: logins, Label: label})
		if err != nil {
			t.Fatal(err)
		}
		return res
	}
	count := func(sql string, args ...any) int {
		t.Helper()
		var n int
		if err := pool.QueryRow(ctx, sql, args...).Scan(&n); err != nil {
			t.Fatalf("%s: %v", sql, err)
		}
		return n
	}
	user := func(login string) uuid.UUID {
		t.Helper()
		var id uuid.UUID
		if err := pool.QueryRow(ctx, "SELECT id FROM users WHERE email = $1 OR phone = $1", login).Scan(&id); err != nil {
			t.Fatal(err)
		}
		return id
	}

	res := run("")
	if res.Existing || res.Workspace != "Koupelna Vinohrady (demo 18. 11.)" || len(res.People) != People {
		t.Fatalf("result: %+v", res)
	}
	org := res.WorkspaceID
	// Shifts in every state; today's stops at ten o'clock.
	want := map[string]int{"checked_out": 6, "checked_in": 1, "firm": 2, "held": 1, "offered": 3, "declined": 1,
		"released": 1, "cancelled": 1}
	for status, n := range want {
		if res.Shifts[status] != n || count("SELECT count(*) FROM shifts WHERE org_id = $1 AND status = $2", org, status) != n {
			t.Errorf("%s: %d shifts, want %d (%v)", status, res.Shifts[status], n, res.Shifts)
		}
	}
	if n := count("SELECT count(*) FROM shifts WHERE org_id = $1", org); n != 16 {
		t.Errorf("%d shifts", n)
	}
	// No work on the weekend.
	if n := count("SELECT count(*) FROM shifts WHERE org_id = $1 AND extract(isodow FROM planned_date) > 5", org); n != 0 {
		t.Errorf("%d shifts on a weekend", n)
	}

	// The coordinator: a network with names and trades, the outline, the board.
	coord, customer := user(logins[0]), user(logins[6])
	entries, err := (&network.Service{Pool: pool, Now: clock}).Network(ctx, coord, org)
	if err != nil || len(entries) != Craftsmen {
		t.Fatalf("network: %d %v", len(entries), err)
	}
	for _, e := range entries {
		if e.Name == "" || len(e.TradeTags) == 0 || e.PrivateRating == nil || e.PrivateNote == "" {
			t.Errorf("network entry: %+v", e)
		}
	}
	if n := count("SELECT count(*) FROM project_nodes n JOIN projects p ON p.id = n.project_id WHERE p.org_id = $1", org); n != 21 {
		t.Errorf("%d outline nodes", n)
	}
	b, err := (&board.Service{Pool: pool, Now: clock}).Get(ctx, coord, org, time.Date(2026, 11, 18, 0, 0, 0, 0, time.UTC))
	if err != nil || len(b.Shifts) != 2 {
		t.Fatalf("board: %d shifts, %v", len(b.Shifts), err)
	}
	for _, s := range b.Shifts {
		switch s.Status {
		case "checked_in": // A1: on site, verified, two photos before
			if s.MemberName != "Petr Novák" || s.CheckInVerified == nil || !*s.CheckInVerified || s.PhotosBefore != 2 || s.PhotosAfter != 0 || s.Late {
				t.Errorf("today's shift on site: %+v", s)
			}
		case "firm": // A10: taken, nobody came
			if s.MemberName != "Jiří Bureš" || !s.Late {
				t.Errorf("today's overdue shift: %+v", s)
			}
		default:
			t.Errorf("board shift: %+v", s)
		}
	}
	// The worker's check finds the overdue shift and tells the coordinator.
	if n, err := (&craft.Service{Pool: pool, Now: clock, Blob: blob}).LateDue(ctx, now); err != nil || n != 1 {
		t.Fatalf("late: %d %v", n, err)
	}
	alerts := map[string]int{}
	notes, err := (&inbox.Service{Pool: pool, Now: clock}).List(ctx, coord)
	if err != nil {
		t.Fatal(err)
	}
	for _, n := range notes {
		alerts[n.Type]++
	}
	for _, typ := range []string{"shift_late", "presence_unverified", "media_match", "shift_declined", "shift_released"} {
		if alerts[typ] != 1 {
			t.Errorf("coordinator has %d × %s (%v)", alerts[typ], typ, alerts)
		}
	}

	// The stories the demo tells: an arrival outside the radius (A2), a
	// departure sent late (A3), one repeated photo (A6), closed entries (A7).
	if n := count("SELECT count(*) FROM presence_events WHERE org_id = $1 AND within_geofence = false", org); n != 1 {
		t.Errorf("%d arrivals outside the radius", n)
	}
	if n := count("SELECT count(*) FROM presence_events WHERE org_id = $1 AND late_sync", org); n != 1 {
		t.Errorf("%d late presence events", n)
	}
	if n := count("SELECT count(*) FROM media WHERE org_id = $1", org); n != 28 || res.Photos != 28 || len(blob.Keys()) != 28 {
		t.Errorf("%d photos, result %d, stored %d", n, res.Photos, len(blob.Keys()))
	}
	if n := count("SELECT count(*) FROM media WHERE org_id = $1 AND match_kind = 'exact'", org); n != 1 {
		t.Errorf("%d repeated photos", n)
	}
	if n := count("SELECT count(*) FROM media WHERE org_id = $1 AND match_kind = 'similar'", org); n != 0 {
		t.Errorf("%d sample photos look alike", n)
	}
	if n := count("SELECT count(*) FROM diary_entries d JOIN shifts s ON s.id = d.shift_id WHERE s.org_id = $1 AND d.closed_at IS NOT NULL", org); n != 6 {
		t.Errorf("%d closed diary entries", n)
	}

	// The customer follows the job: days worked with times, photos, notes.
	jobs, err := (&projects.Service{Pool: pool, Now: clock}).Mine(ctx, customer)
	if err != nil || len(jobs) != 1 {
		t.Fatalf("customer's jobs: %d %v", len(jobs), err)
	}
	days, err := (&media.Service{Pool: pool, Blob: blob, Now: clock}).CustomerShifts(ctx, customer, jobs[0].ID,
		time.Date(2026, 11, 1, 0, 0, 0, 0, time.UTC), time.Date(2026, 11, 18, 0, 0, 0, 0, time.UTC))
	if err != nil {
		t.Fatal(err)
	}
	closed := 0
	for _, d := range days {
		if d.DiaryClosed && d.CheckInAt != nil && d.CheckOutAt != nil && len(d.Photos) >= 4 && d.Note != nil && d.MemberName != "" {
			closed++
		}
	}
	if closed != 6 {
		t.Errorf("customer sees %d finished days of %d shifts", closed, len(days))
	}
	if n := count("SELECT count(*) FROM notifications WHERE user_id = $1 AND type = 'presence_check_in'", customer); n != 7 {
		t.Errorf("customer has %d arrivals", n)
	}

	// Again on the same day: nothing changes. With a label: a second demo,
	// whose photos do not match the first one's.
	if again := run(""); !again.Existing || again.WorkspaceID != org || count("SELECT count(*) FROM shifts") != 16 {
		t.Fatalf("second run: %+v", again)
	}
	if _, err := pool.Exec(ctx, "UPDATE users SET name = 'Petr N.' WHERE email = $1", logins[1]); err != nil {
		t.Fatal(err)
	}
	// A craftsman who joined before he had a name has a crew without one.
	if _, err := pool.Exec(ctx, `UPDATE provider_members SET display_name = ''
		WHERE user_id = (SELECT id FROM users WHERE email = $1)`, logins[2]); err != nil {
		t.Fatal(err)
	}
	second := run("B")
	if second.Existing || second.WorkspaceID == org || second.Workspace != "Koupelna Vinohrady (demo 18. 11.) B" {
		t.Fatalf("labelled run: %+v", second)
	}
	if n := count("SELECT count(*) FROM media WHERE match_kind IS NOT NULL"); n != 2 {
		t.Errorf("%d matches across two demos, want the two staged", n)
	}
	// One crew per person across workspaces (B2), and a name once given stays.
	if n := count("SELECT count(*) FROM provider_members"); n != Craftsmen {
		t.Errorf("%d crew members", n)
	}
	if n := count("SELECT count(*) FROM users WHERE name = 'Petr N.'"); n != 1 {
		t.Error("the demo overwrote a name")
	}
	if n := count("SELECT count(*) FROM provider_members WHERE display_name = ''"); n != 0 {
		t.Errorf("%d crew members without a name", n)
	}
	// What the demo wrote by hand is in the audit with its reason: a name
	// for each person once (a new crew takes its name from the person), and
	// the name of the one crew that had none.
	for action, want := range map[string]int{"user.name": People, "crew.name": 1} {
		if n := count("SELECT count(*) FROM audit_events WHERE action = $1 AND diff->>'reason' = 'demo data'", action); n != want {
			t.Errorf("%d audit records %s, want %d", n, action, want)
		}
	}
}
