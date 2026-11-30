package api

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"regexp"
	"strings"
	"testing"
	"time"
)

// place matches any key that could carry a position.
var place = regexp.MustCompile(`"(lat|lon|lng|latitude|longitude|geog|geom|coords?|location|position|distance_bucket|accuracy_m|geofence_radius_m)"`)

// getJSON returns the raw body of a GET, so nothing in it escapes the check.
func (hs *harness) getJSON(token, path string) (int, []byte) {
	hs.t.Helper()
	req := httptest.NewRequest("GET", path, nil)
	req.Header.Set("Authorization", "Bearer "+token)
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	return rec.Code, rec.Body.Bytes()
}

// Acceptance (1.9, A8–A9): the customer sees only their jobs and only times,
// never a place; after a check-out they get the summary of the day.
func TestCustomer(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	const customerPhone, strangerPhone = "+420777300600", "+420777300700"
	customer, stranger := hs.signIn(customerPhone), hs.signIn(strangerPhone)
	ctx := context.Background()
	hs.now = time.Date(2026, 11, 2, 7, 0, 0, 0, time.UTC)
	at := func(d time.Duration) string { return hs.now.Add(d).Format(time.RFC3339) }
	job := hs.jobFor(coordA, wsA, "Koupelna")
	other := hs.jobFor(coordA, wsA, "Kuchyně")
	jobID := job[strings.LastIndex(job, "/")+1:]
	otherID := other[strings.LastIndex(other, "/")+1:]
	if _, err := hs.pool.Exec(ctx, `INSERT INTO project_contacts (project_id, user_id, role, notify)
		SELECT $1, id, 'manager', '{"presence": false, "daily_summary": true}' FROM users WHERE phone = $2`, jobID, customerPhone); err != nil {
		t.Fatal(err)
	}
	s1 := hs.offer(coordA, job, "cu-s1", provider, "2026-11-02", "07:30", "15:30")
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/accept", "cu-acc", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}

	// The day on site: arrival, two photos before, the entry, departure.
	if st, e := hs.do("POST", "/v1/shifts/"+s1+"/presence", "cu-in", crafts, map[string]any{"kind": "check_in",
		"lat": 50.10031, "lon": 14.40023, "accuracy_m": 15, "captured_at": at(0)}); st != http.StatusOK || e["within_geofence"] != true {
		t.Fatalf("check-in: %d %v", st, e)
	}
	for i, k := range []string{"cu-p1", "cu-p2"} {
		if st, _ := hs.upload(crafts, s1, k, "before", at(time.Duration(i)*time.Minute), photo(t, i, 90)); st != http.StatusOK {
			t.Fatal(st)
		}
	}
	hs.now = hs.now.Add(8 * time.Hour)
	if st, _ := hs.do("PUT", "/v1/shifts/"+s1+"/diary", "cu-d", crafts, map[string]any{"percent_done": 50,
		"note": "Penetrace hotová", "tasks_done": []string{"Penetrace"}, "captured_at": at(-time.Minute)}); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/presence", "cu-out", crafts, map[string]any{"kind": "check_out",
		"lat": 50.1001, "lon": 14.4001, "accuracy_m": 20, "captured_at": at(0)}); st != http.StatusOK {
		t.Fatal(st)
	}

	// A8: only their job, only times.
	if mine := hs.list(customer, "/v1/projects"); len(mine) != 1 || mine[0].(map[string]any)["id"] != jobID {
		t.Fatalf("A8 my jobs: %v", mine)
	}
	for _, path := range []string{"/v1/projects/" + otherID + "/shifts", "/v1/projects/" + otherID} {
		if st, _ := hs.getJSON(customer, path); st != http.StatusNotFound {
			t.Fatalf("A8 another job %s: %d", path, st)
		}
	}
	if st, _ := hs.getJSON(stranger, "/v1/projects/"+jobID+"/shifts"); st != http.StatusNotFound {
		t.Fatalf("A8 stranger: %d", st)
	}
	st, raw := hs.getJSON(customer, "/v1/projects/"+jobID+"/shifts")
	var days []map[string]any
	if st != http.StatusOK || json.Unmarshal(raw, &days) != nil || len(days) != 1 {
		t.Fatalf("A8 days: %d %s", st, raw)
	}
	d := days[0]
	photos := d["photos"].([]any)
	if d["check_in_verified"] != true || !sameInstant(d["check_in_at"], "2026-11-02T07:00:00Z") ||
		!sameInstant(d["check_out_at"], "2026-11-02T15:00:00Z") || d["percent_done"] != float64(50) ||
		d["note"] != "Penetrace hotová" || len(photos) != 2 || d["status"] != "checked_out" {
		t.Fatalf("A8 the day: %v", d)
	}
	photoID := photos[0].(map[string]any)["id"].(string)
	if st, b := hs.raw(customer, "/v1/projects/"+jobID+"/media/"+photoID+"/content"); st != http.StatusOK || !bytes.Equal(b, photo(t, 0, 90)) {
		t.Fatalf("customer photo: %d", st)
	}
	if st, _ := hs.raw(stranger, "/v1/projects/"+jobID+"/media/"+photoID+"/content"); st != http.StatusNotFound {
		t.Fatalf("stranger photo: %d", st)
	}
	if st, _ := hs.raw(customer, "/v1/projects/"+otherID+"/media/"+photoID+"/content"); st != http.StatusNotFound {
		t.Fatalf("photo through another job: %d", st)
	}

	// A9: the summary of the day after the check-out.
	st, raw = hs.getJSON(customer, "/v1/me/notifications")
	var inbox []map[string]any
	if st != http.StatusOK || json.Unmarshal(raw, &inbox) != nil {
		t.Fatalf("inbox: %d %s", st, raw)
	}
	var summary map[string]any
	for _, n := range inbox {
		if n["type"] == "day_summary" {
			summary = n["payload"].(map[string]any)
		}
		if n["type"] == "presence_check_in" {
			t.Fatal("presence is off for this contact")
		}
	}
	if summary == nil || summary["percent_done"] != float64(50) || summary["photos_before"] != float64(2) ||
		summary["verified"] != true || !sameInstant(summary["check_out_at"], "2026-11-02T15:00:00Z") ||
		summary["project_id"] != jobID {
		t.Fatalf("A9 summary: %v", inbox)
	}
	if st, _ := hs.do("POST", "/v1/me/notifications/read", "cu-read", customer, map[string]any{"up_to": at(0)}); st != http.StatusNoContent {
		t.Fatalf("read: %d", st)
	}
	if n := hs.list(customer, "/v1/me/notifications"); n[0].(map[string]any)["read_at"] == nil {
		t.Fatalf("not read: %v", n)
	}
	if n := hs.list(stranger, "/v1/me/notifications"); len(n) != 0 {
		t.Fatalf("stranger's inbox: %v", n)
	}

	// A8: no answer the customer gets carries a place.
	for _, path := range []string{"/v1/projects", "/v1/projects/" + jobID, "/v1/projects/" + jobID + "/outline",
		"/v1/projects/" + jobID + "/shifts", "/v1/me/notifications"} {
		st, raw := hs.getJSON(customer, path)
		if st != http.StatusOK || place.Match(raw) || bytes.Contains(raw, []byte("50.10")) || bytes.Contains(raw, []byte("14.40")) {
			t.Fatalf("A8 %s: %d %s", path, st, raw)
		}
	}
}
