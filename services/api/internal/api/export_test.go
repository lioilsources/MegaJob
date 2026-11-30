package api

import (
	"bytes"
	"context"
	"errors"
	"net/http"
	"os/exec"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
)

func (hs *harness) userID(phone string) uuid.UUID {
	hs.t.Helper()
	var id uuid.UUID
	if err := hs.pool.QueryRow(context.Background(), `SELECT id FROM users WHERE phone = $1`, phone).Scan(&id); err != nil {
		hs.t.Fatal(err)
	}
	return id
}

type okTranscriber struct{}

func (okTranscriber) Transcribe(context.Context, []byte, string) (string, error) {
	return "Zítra lepení", nil
}

// Acceptance (1.11, A11): the PDF export has every day, the verified times,
// the photos and the diary entries; the coordinator and the customer get it,
// nobody else.
func TestExport(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	const customerPhone = "+420777300800"
	customer, stranger := hs.signIn(customerPhone), hs.signIn("+420777300900")
	ctx := context.Background()
	job := hs.jobFor(coordA, wsA, "Koupelna")
	jobID := job[strings.LastIndex(job, "/")+1:]
	if _, err := hs.pool.Exec(ctx, `INSERT INTO project_contacts (project_id, user_id, role, notify)
		SELECT $1, id, 'manager', '{}' FROM users WHERE phone = $2`, jobID, customerPhone); err != nil {
		t.Fatal(err)
	}
	day := func(d, h, m int) time.Time { return time.Date(2026, 11, d, h-1, m, 0, 0, time.UTC) } // CET
	hs.now = day(1, 9, 0)
	s1 := hs.offer(coordA, job, "ex-s1", provider, "2026-11-02", "07:30", "15:30")
	s2 := hs.offer(coordA, job, "ex-s2", provider, "2026-11-03", "07:30", "15:30")
	for i, s := range []string{s1, s2} {
		if st, _ := hs.do("POST", "/v1/shifts/"+s+"/accept", "ex-acc-"+string(rune('a'+i)), crafts, nil); st != http.StatusOK {
			t.Fatal(st)
		}
	}
	presence := func(shift, key, kind string, lat float64) {
		if st, body := hs.do("POST", "/v1/shifts/"+shift+"/presence", key, crafts, map[string]any{"kind": kind,
			"lat": lat, "lon": 14.4, "accuracy_m": 10, "captured_at": hs.now.Format(time.RFC3339)}); st != http.StatusOK {
			t.Fatalf("%s: %d %v", kind, st, body)
		}
	}
	at := func() string { return hs.now.Format(time.RFC3339) }

	// Day 1: on site 7:42–15:10, two photos before, an entry and a voice note.
	hs.now = day(2, 7, 42)
	presence(s1, "ex-in-1", "check_in", 50.1)
	for i, k := range []string{"ex-p1", "ex-p2"} {
		if st, _ := hs.upload(crafts, s1, k, "before", at(), photo(t, i, 90)); st != http.StatusOK {
			t.Fatal(st)
		}
	}
	if st, _ := hs.voice(crafts, s1, "ex-v1", at(), m4a(1)); st != http.StatusOK {
		t.Fatal(st)
	}
	if _, err := hs.craft.TranscribePending(ctx, okTranscriber{}, 5); err != nil {
		t.Fatal(err)
	}
	hs.now = day(2, 15, 10)
	if st, _ := hs.do("PUT", "/v1/shifts/"+s1+"/diary", "ex-d1", crafts, map[string]any{"percent_done": 40,
		"note": "Penetrace hotová", "material": "Ceresit CT 17", "tasks_done": []string{"Penetrace"}, "captured_at": at()}); st != http.StatusOK {
		t.Fatal(st)
	}
	presence(s1, "ex-out-1", "check_out", 50.1)
	// Day 2: an arrival away from the site and one photo after.
	hs.now = day(3, 7, 35)
	presence(s2, "ex-in-2", "check_in", 50.118)
	if st, _ := hs.upload(crafts, s2, "ex-p3", "after", at(), photo(t, 5, 90)); st != http.StatusOK {
		t.Fatal(st)
	}

	// A11: what the document holds.
	doc, err := hs.export.ForMember(ctx, hs.userID("+420600000021"), uuid.MustParse(wsA), uuid.MustParse(jobID), "cs")
	if err != nil {
		t.Fatal(err)
	}
	if doc.Title != "Koupelna" || len(doc.Days) != 2 || doc.Days[0].Date != "2. 11. 2026" || doc.Days[1].Date != "3. 11. 2026" ||
		doc.Labels["heading"] != "Deník rekonstrukce" {
		t.Fatalf("A11 days: %+v", doc)
	}
	a, b := doc.Days[0].Shifts[0], doc.Days[1].Shifts[0]
	if a.CheckIn != "07:42" || a.CheckOut != "15:10" || a.Unverified || a.Percent == nil || *a.Percent != 40 ||
		a.Note != "Penetrace hotová" || a.Material != "Ceresit CT 17" || len(a.Tasks) != 1 || len(a.Photos) != 2 ||
		a.Photos[0].Label != "Před" || a.Photos[0].Time != "07:42" || len(a.Transcripts) != 1 || a.Transcripts[0] != "Zítra lepení" {
		t.Fatalf("A11 day 1: %+v", a)
	}
	if b.CheckIn != "07:35" || b.CheckOut != "" || !b.Unverified || len(b.Photos) != 1 || b.Photos[0].Label != "Po" {
		t.Fatalf("A11 day 2: %+v", b)
	}
	en, err := hs.export.ForContact(ctx, hs.userID(customerPhone), uuid.MustParse(jobID), "en")
	if err != nil || en.Days[0].Date != "2 November 2026" || en.Labels["heading"] != "Renovation diary" {
		t.Fatalf("customer, english: %+v %v", en, err)
	}
	if _, err := hs.export.ForContact(ctx, hs.userID("+420777300900"), uuid.MustParse(jobID), "cs"); !errors.Is(err, apperr.NotFound) {
		t.Fatalf("stranger: %v", err)
	}

	// The PDF itself, where the renderer is installed (CI installs typst).
	want := http.StatusOK
	if _, err := exec.LookPath("typst"); err != nil {
		want = http.StatusServiceUnavailable
	}
	for _, c := range []struct{ token, path string }{
		{coordA, job + "/export.pdf?lang=cs"},
		{customer, "/v1/projects/" + jobID + "/export.pdf"},
	} {
		st, body := hs.raw(c.token, c.path)
		if st != want || (want == http.StatusOK && !bytes.HasPrefix(body, []byte("%PDF"))) {
			t.Fatalf("A11 %s: %d %.80s", c.path, st, body)
		}
	}
	if st, _ := hs.raw(stranger, "/v1/projects/"+jobID+"/export.pdf"); st != http.StatusNotFound {
		t.Fatalf("stranger's pdf: %d", st)
	}
}
