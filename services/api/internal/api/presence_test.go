package api

import (
	"context"
	"net/http"
	"strings"
	"testing"
	"time"
)

// Acceptance (1.6, A1–A4): an arrival inside the site's radius is verified
// and the customer is told; an arrival 2 km away is marked and the
// coordinator is warned; a capture sent late from the app's queue keeps its
// time, is marked late_sync and is not stored twice; no coordinate is
// stored or logged anywhere.
func TestPresence(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	const residentPhone = "+420777300500"
	hs.signIn(residentPhone)
	job := hs.jobFor(coordA, wsA, "Koupelna") // site at 50.1, 14.4, radius 150 m
	jobID := job[strings.LastIndex(job, "/")+1:]
	ctx := context.Background()
	if _, err := hs.pool.Exec(ctx, `INSERT INTO project_contacts (project_id, user_id, role, notify)
		SELECT $1, id, 'resident', '{"presence": true}' FROM users WHERE phone = $2`, jobID, residentPhone); err != nil {
		t.Fatal(err)
	}

	day := func(d int) time.Time { return time.Date(2026, 11, d, 7, 0, 0, 0, time.UTC) } // 08:00 in Prague
	hs.now = day(2)
	s1 := hs.offer(coordA, job, "pr-s1", provider, "2026-11-02", "07:30", "15:30")
	if st, s := hs.do("POST", "/v1/shifts/"+s1+"/accept", "pr-acc-1", crafts, nil); st != http.StatusOK || s["status"] != "firm" {
		t.Fatalf("accept: %d %v", st, s)
	}

	post := func(shift, key string, body map[string]any) (int, map[string]any) {
		return hs.do("POST", "/v1/shifts/"+shift+"/presence", key, crafts, body)
	}
	at := func(d time.Duration) string { return hs.now.Add(d).Format(time.RFC3339) }

	// On the way: no position needed, the shift moves on.
	if st, e := post(s1, "pr-1", map[string]any{"kind": "en_route", "captured_at": at(-time.Minute)}); st != http.StatusOK ||
		e["shift_status"] != "en_route" || e["within_geofence"] != nil {
		t.Fatalf("en_route: %d %v", st, e)
	}
	// A1: about 40 m from the site, verified; the resident is told.
	in := map[string]any{"kind": "check_in", "lat": 50.10031, "lon": 14.40023, "accuracy_m": 15, "captured_at": at(0)}
	st, e := post(s1, "pr-2", in)
	if st != http.StatusOK || e["within_geofence"] != true || e["distance_bucket"] != "in" || e["late_sync"] != false ||
		e["shift_status"] != "checked_in" {
		t.Fatalf("A1 check-in: %d %v", st, e)
	}
	if _, ok := e["lat"]; ok {
		t.Fatal("A4: the answer carries the position")
	}
	if hs.notifications(residentPhone, "presence_check_in") != 1 {
		t.Fatal("A1: the resident was not told")
	}
	// The queue retries: same key, same event, nothing new.
	if st, again := post(s1, "pr-2", in); st != http.StatusOK || again["id"] != e["id"] {
		t.Fatalf("retry: %d %v", st, again)
	}
	if st, _ := post(s1, "pr-2", map[string]any{"kind": "check_out", "lat": 50.1, "lon": 14.4, "captured_at": at(0)}); st != http.StatusUnprocessableEntity {
		t.Fatalf("key reused for another event: %d", st)
	}
	if st, body := post(s1, "pr-3", map[string]any{"kind": "check_in", "captured_at": at(0)}); st != http.StatusBadRequest || code(body) != "position_required" {
		t.Fatalf("check-in without position: %d %v", st, body)
	}
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/presence", "pr-x", coordA, in); st != http.StatusNotFound {
		t.Fatalf("stranger: %d", st)
	}
	// A late en_route does not undo the arrival.
	if st, e := post(s1, "pr-4", map[string]any{"kind": "en_route", "captured_at": at(-20 * time.Minute)}); st != http.StatusOK ||
		e["shift_status"] != "checked_in" || e["late_sync"] != true {
		t.Fatalf("late en_route: %d %v", st, e)
	}

	// A3: the departure waits in the queue for 40 minutes without signal.
	left := at(8 * time.Hour)
	hs.now = hs.now.Add(8*time.Hour + 40*time.Minute)
	if st, e := post(s1, "pr-5", map[string]any{"kind": "check_out", "lat": 50.1001, "lon": 14.4001, "accuracy_m": 30,
		"captured_at": left}); st != http.StatusOK || e["late_sync"] != true || e["shift_status"] != "checked_out" ||
		!sameInstant(e["captured_at"], left) {
		t.Fatalf("A3 late check-out: %d %v", st, e)
	}
	var events int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM presence_events WHERE shift_id = $1`, s1).Scan(&events); err != nil || events != 4 {
		t.Fatalf("A3 events stored once each: %d %v", events, err)
	}
	if hs.notifications(residentPhone, "presence_check_out") != 1 {
		t.Fatal("check-out not told")
	}
	var mine map[string]any
	for _, x := range hs.list(coordA, job+"/shifts") {
		if x.(map[string]any)["id"] == s1 {
			mine = x.(map[string]any)
		}
	}
	if mine["check_in_verified"] != true || !sameInstant(mine["check_in_at"], day(2).Format(time.RFC3339)) ||
		!sameInstant(mine["check_out_at"], left) || mine["status"] != "checked_out" {
		t.Fatalf("coordinator's view: %v", mine)
	}

	// A2: an arrival 2 km away is kept but not verified; the coordinator is warned.
	hs.now = day(3)
	s2 := hs.offer(coordA, job, "pr-s2", provider, "2026-11-03", "07:30", "15:30")
	if st, _ := hs.do("POST", "/v1/shifts/"+s2+"/accept", "pr-acc-2", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, e := post(s2, "pr-6", map[string]any{"kind": "check_in", "lat": 50.11804, "lon": 14.40017, "accuracy_m": 20,
		"captured_at": at(0)}); st != http.StatusOK || e["within_geofence"] != false || e["distance_bucket"] != "far" ||
		e["shift_status"] != "checked_in" {
		t.Fatalf("A2 check-in: %d %v", st, e)
	}
	if hs.notifications("+420600000021", "presence_unverified") != 1 {
		t.Fatal("A2: coordinator not warned")
	}
	// A shift of another day refuses captures.
	if st, body := post(s2, "pr-7", map[string]any{"kind": "ping", "lat": 50.1, "lon": 14.4, "captured_at": day(1).Format(time.RFC3339)}); st != http.StatusConflict || code(body) != "shift_not_today" {
		t.Fatalf("other day: %d %v", st, body)
	}
	if !strings.Contains(hs.auditActions(s2), "shift.presence") {
		t.Fatal("presence not audited")
	}

	// A4: no table has a place other than a site's own point...
	rows, err := hs.pool.Query(ctx, `SELECT table_name, column_name FROM information_schema.columns
		WHERE table_schema = 'public' AND (udt_name IN ('geography', 'geometry', 'point')
		  OR (column_name ~* '^(lat|lon|lng|latitude|longitude|coords?|location|position)$'
		      AND data_type NOT IN ('integer', 'bigint', 'smallint')))`) // an outline's position is an order
	if err != nil {
		t.Fatal(err)
	}
	for rows.Next() {
		var tbl, col string
		if err := rows.Scan(&tbl, &col); err != nil {
			t.Fatal(err)
		}
		if tbl != "sites" && !strings.HasPrefix(tbl, "ruian_") {
			t.Errorf("A4: %s.%s can hold a position", tbl, col)
		}
	}
	rows.Close()
	// ...the captured coordinates are nowhere in the data...
	sent := []string{"50.10031", "14.40023", "50.1001", "14.4001", "50.11804", "14.40017"}
	for _, tbl := range []string{"presence_events", "shifts", "audit_events", "notifications", "idempotency_keys"} {
		var dump string
		if err := hs.pool.QueryRow(ctx, `SELECT coalesce(string_agg(row_to_json(t)::text, ''), '') FROM `+tbl+` t`).Scan(&dump); err != nil {
			t.Fatal(err)
		}
		for _, c := range sent {
			if strings.Contains(dump, c) {
				t.Errorf("A4: %s holds %s", tbl, c)
			}
		}
	}
	// ...and not in the log.
	logs := hs.logs.String()
	for _, c := range sent {
		if strings.Contains(logs, c) {
			t.Errorf("A4: the log holds %s", c)
		}
	}
}
