package api

import (
	"archive/zip"
	"bytes"
	"encoding/json"
	"io"
	"net/http"
	"strings"
	"testing"
	"time"
)

// Acceptance (1.11, A12 and B7): every change of a shift and every manual
// step has an audit record with its author and reason, which the
// coordinators read; the owner exports all data of the workspace at once.
func TestAuditAndExport(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	// A coordinator who does not own the workspace.
	if st, _ := hs.do("POST", "/v1/w/"+wsA+"/invites", "ar-inv", coordA, map[string]any{"kind": "member",
		"member_role": "coordinator", "phone": "+420600000055"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	link := hs.lastInviteToken()
	coord2 := hs.signIn("+420600000055")
	if st, _ := hs.do("POST", "/v1/invites/"+link+"/accept", "ar-acc", coord2, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	hs.now = time.Date(2026, 11, 1, 8, 0, 0, 0, time.UTC)
	job := hs.jobFor(coordA, wsA, "Koupelna")
	s1 := hs.offer(coordA, job, "ar-s1", provider, "2026-11-02", "07:30", "15:30")
	if st, _ := hs.do("PATCH", job+"/shifts/"+s1, "ar-up", coord2, map[string]any{"window_start": "08:00"}); st != http.StatusOK {
		t.Fatalf("update: %d", st)
	}
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/accept", "ar-acc-s", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	hs.now = time.Date(2026, 11, 2, 7, 10, 0, 0, time.UTC)
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/presence", "ar-in", crafts, map[string]any{"kind": "check_in",
		"lat": 50.1, "lon": 14.4, "accuracy_m": 10, "captured_at": hs.now.Format(time.RFC3339)}); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.upload(crafts, s1, "ar-p", "before", hs.now.Format(time.RFC3339), photo(t, 1, 90)); st != http.StatusOK {
		t.Fatal(st)
	}
	s2 := hs.offer(coordA, job, "ar-s2", provider, "2026-11-04", "07:30", "15:30")
	if st, _ := hs.do("PATCH", job+"/shifts/"+s2, "ar-cancel", coordA, map[string]any{"cancel": true, "reason": "Zákazník odjel"}); st != http.StatusOK {
		t.Fatalf("cancel: %d", st)
	}

	// A12: the coordinators read who did what, and why.
	trail := func(token, entity string) []map[string]any {
		st, raw := hs.getJSON(token, "/v1/w/"+wsA+"/audit?entity_id="+entity)
		var out []map[string]any
		if st != http.StatusOK || json.Unmarshal(raw, &out) != nil {
			t.Fatalf("audit %s: %d %s", entity, st, raw)
		}
		return out
	}
	a1 := trail(coord2, s1)
	actions := map[string]map[string]any{}
	for _, e := range a1 {
		actions[e["action"].(string)] = e
		if e["actor_id"] == nil {
			t.Errorf("A12 %s has no author", e["action"])
		}
	}
	for _, want := range []string{"shift.create", "shift.update", "shift.presence", "shift.media"} {
		if actions[want] == nil {
			t.Errorf("A12 missing %s in %v", want, a1)
		}
	}
	if len(actions) < 4 || !strings.HasPrefix(a1[len(a1)-1]["action"].(string), "shift.create") {
		t.Fatalf("A12 order (newest first): %v", a1)
	}
	cancel := trail(coordA, s2)[0]
	if cancel["diff"].(map[string]any)["reason"] != "Zákazník odjel" || cancel["actor_name"] == nil {
		t.Fatalf("A12 cancel: %v", cancel)
	}
	if st, _ := hs.getJSON(crafts, "/v1/w/"+wsA+"/audit"); st != http.StatusNotFound {
		t.Fatalf("craftsman reads the audit: %d", st)
	}

	// B7: all data at once, for the owner only.
	if st, _ := hs.raw(coord2, "/v1/w/"+wsA+"/export"); st != http.StatusForbidden {
		t.Fatalf("B7 coordinator: %d", st)
	}
	if st, _ := hs.raw(crafts, "/v1/w/"+wsA+"/export"); st != http.StatusNotFound {
		t.Fatalf("B7 stranger: %d", st)
	}
	st, body := hs.raw(coordA, "/v1/w/"+wsA+"/export")
	if st != http.StatusOK {
		t.Fatalf("B7: %d %s", st, body)
	}
	z, err := zip.NewReader(bytes.NewReader(body), int64(len(body)))
	if err != nil {
		t.Fatal(err)
	}
	files := map[string][]byte{}
	for _, f := range z.File {
		r, _ := f.Open()
		files[f.Name], _ = io.ReadAll(r)
		r.Close()
	}
	count := func(name string) int {
		var list []map[string]any
		if err := json.Unmarshal(files[name], &list); err != nil {
			t.Fatalf("%s: %v", name, err)
		}
		return len(list)
	}
	if count("projects.json") != 1 || count("shifts.json") != 2 || count("presence.json") != 1 || count("media.json") != 1 ||
		count("members.json") != 2 || count("sites.json") != 1 || count("audit.json") < 6 || count("invites.json") != 2 {
		t.Fatalf("B7 tables: %v", keys(files))
	}
	if bytes.Contains(files["invites.json"], []byte("token_hash")) {
		t.Fatal("B7 export carries invite tokens")
	}
	photos := 0
	for name, b := range files {
		if strings.HasPrefix(name, "photos/") {
			photos++
			if !bytes.Equal(b, photo(t, 1, 90)) {
				t.Fatalf("B7 photo %s differs", name)
			}
		}
	}
	if photos != 1 {
		t.Fatalf("B7 photos: %v", keys(files))
	}
}

func keys(m map[string][]byte) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	return out
}
