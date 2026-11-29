package api

import (
	"context"
	"net/http"
	"strings"
	"testing"

	"github.com/google/uuid"

	"github.com/lioilsources/megajob/services/api/internal/contacts"
	"github.com/lioilsources/megajob/services/api/internal/projects"
)

// Acceptance (1.4b, C4): a job has several customer contacts with roles,
// each sees the job, notifications follow the role; other workspaces and
// strangers see nothing (B1).
func TestProjectContacts(t *testing.T) {
	hs, coordA, wsA, _ := netFixture(t)
	ws := "/v1/w/" + wsA
	st, site := hs.do("POST", ws+"/sites", "pc-site", coordA, map[string]any{"address_text": "Dejvická 1, Praha", "lat": 50.1, "lon": 14.39})
	if st != http.StatusCreated {
		t.Fatalf("site: %d %v", st, site)
	}
	if st, _ = hs.do("POST", ws+"/sites", "pc-site-2", coordA, map[string]any{"address_text": "Jiná 2, Praha", "lat": 50.0, "lon": 14.4}); st != http.StatusCreated {
		t.Fatalf("site 2: %d", st)
	}

	// Jobs.
	newJob := map[string]any{"site_id": site["id"], "title": " Koupelna  Dejvická ", "starts_on": "2026-12-01", "ends_on": "2026-12-20"}
	st, job := hs.do("POST", ws+"/projects", "pc-job", coordA, newJob)
	if st != http.StatusCreated || job["title"] != "Koupelna Dejvická" || job["status"] != "planned" || job["starts_on"] != "2026-12-01" ||
		job["address_text"] != "Dejvická 1, Praha" || job["contacts"] != 0.0 {
		t.Fatalf("create job: %d %v", st, job)
	}
	pid := job["id"].(string)
	if st, again := hs.do("POST", ws+"/projects", "pc-job", coordA, newJob); st != http.StatusCreated || again["id"] != pid {
		t.Fatalf("job replay: %d %v", st, again)
	}
	if st, body := hs.do("POST", ws+"/projects", "pc-job-bad", coordA, map[string]any{"site_id": site["id"], "title": "X",
		"starts_on": "2026-12-20", "ends_on": "2026-12-01"}); st != http.StatusBadRequest || code(body) != "invalid_dates" {
		t.Fatalf("bad dates: %d %v", st, body)
	}
	if st, body := hs.do("POST", ws+"/projects", "pc-job-site", coordA, map[string]any{"site_id": uuid.NewString(), "title": "X"}); st != http.StatusBadRequest || code(body) != "unknown_site" {
		t.Fatalf("unknown site: %d %v", st, body)
	}
	job = patch(t, hs, coordA, ws+"/projects/"+pid, "pc-patch", map[string]any{"status": "active", "ends_on": "2026-12-22"})
	if job["status"] != "active" || job["ends_on"] != "2026-12-22" || job["starts_on"] != "2026-12-01" {
		t.Fatalf("patch job: %v", job)
	}

	// Contacts are invited by SMS with a role.
	contactsPath := ws + "/projects/" + pid + "/contacts"
	invite := func(key, phone, role string) string {
		t.Helper()
		st, inv := hs.do("POST", contactsPath, key, coordA, map[string]any{"phone": phone, "role": role})
		if st != http.StatusCreated || inv["kind"] != "customer" || inv["contact_role"] != role || inv["project_id"] != pid {
			t.Fatalf("invite %s: %d %v", role, st, inv)
		}
		if !strings.Contains(hs.sms.lastText(), "Koupelna Dejvická") {
			t.Fatalf("sms %q", hs.sms.lastText())
		}
		return hs.lastInviteToken()
	}
	tokManager := invite("pc-inv-1", "+420777300401", contacts.Manager)
	tokResident := invite("pc-inv-2", "+420777300402", contacts.Resident)
	if st, body := hs.do("POST", contactsPath, "pc-inv-3", coordA, map[string]any{"phone": "+420777300403", "role": "owner"}); st != http.StatusBadRequest {
		t.Fatalf("bad role: %d %v", st, body)
	}
	if st, pv := hs.do("GET", "/v1/invites/"+tokManager, "", "", nil); st != http.StatusOK || pv["project_title"] != "Koupelna Dejvická" || pv["kind"] != "customer" {
		t.Fatalf("preview: %d %v", st, pv)
	}
	manager := hs.signIn("+420777300401")
	resident := hs.signIn("+420777300402")
	for tok, token := range map[string]string{tokManager: manager, tokResident: resident} {
		if st, acc := hs.do("POST", "/v1/invites/"+tok+"/accept", "pc-acc-"+tok[:6], token, nil); st != http.StatusOK || acc["project_id"] != pid {
			t.Fatalf("accept: %d %v", st, acc)
		}
	}

	cs := hs.list(coordA, contactsPath)
	if len(cs) != 2 {
		t.Fatalf("contacts %v", cs)
	}
	m, r := cs[0].(map[string]any), cs[1].(map[string]any)
	mn, rn := m["notify"].(map[string]any), r["notify"].(map[string]any)
	if m["role"] != "manager" || m["phone"] != "+420777300401" || mn["approvals"] != true || mn["presence"] != false ||
		r["role"] != "resident" || rn["presence"] != true || rn["approvals"] != false || rn["daily_summary"] != true {
		t.Fatalf("contacts %v", cs)
	}

	// Each contact sees the job, only its address, and its own role.
	for token, role := range map[string]string{manager: "manager", resident: "resident"} {
		mine := hs.list(token, "/v1/projects")
		if len(mine) != 1 || mine[0].(map[string]any)["my_role"] != role || mine[0].(map[string]any)["address_text"] != "Dejvická 1, Praha" {
			t.Fatalf("%s mine %v", role, mine)
		}
		if st, p := hs.do("GET", "/v1/projects/"+pid, "", token, nil); st != http.StatusOK || p["title"] != "Koupelna Dejvická" {
			t.Fatalf("%s project: %d %v", role, st, p)
		}
		if st, _ := hs.do("GET", ws+"/projects", "", token, nil); st != http.StatusNotFound {
			t.Fatalf("%s lists workspace jobs: %d", role, st)
		}
		if st, _ := hs.do("PATCH", ws+"/projects/"+pid, "pc-cust-patch-"+role, token, map[string]any{"title": "x"}); st != http.StatusNotFound {
			t.Fatalf("%s patches the job: %d", role, st)
		}
	}
	var n int
	if err := hs.asUser("+420777300402", "SELECT count(*) FROM sites", &n); err != nil || n != 1 {
		t.Fatalf("resident sees %d sites: %v", n, err)
	}
	if err := hs.asUser("+420777300402", "SELECT count(*) FROM workspace_providers", &n); err != nil || n != 0 {
		t.Fatalf("resident sees %d network rows: %v", n, err)
	}

	// Notifications follow the role.
	svc := &projects.Service{Pool: hs.pool}
	ids := map[string]uuid.UUID{"manager": uuid.MustParse(m["user_id"].(string)), "resident": uuid.MustParse(r["user_id"].(string))}
	for ev, want := range map[string][]string{contacts.Presence: {"resident"}, contacts.Approvals: {"manager"},
		contacts.DailySummary: {"manager", "resident"}} {
		got, err := svc.Recipients(context.Background(), uuid.MustParse(pid), ev)
		if err != nil || len(got) != len(want) {
			t.Fatalf("%s recipients %v: %v", ev, got, err)
		}
		for _, w := range want {
			if !containsID(got, ids[w]) {
				t.Fatalf("%s misses %s", ev, w)
			}
		}
	}

	// Another workspace and a stranger see nothing (B1).
	coordB := hs.signIn("+420600000031")
	wsB := hs.createWorkspace(coordB, "Studio B")
	for _, path := range []string{ws + "/projects", ws + "/projects/" + pid, contactsPath, "/v1/projects/" + pid} {
		if st, _ := hs.do("GET", path, "", coordB, nil); st != http.StatusNotFound {
			t.Fatalf("B reads %s: %d", path, st)
		}
	}
	if st, _ := hs.do("POST", contactsPath, "pc-b-inv", coordB, map[string]any{"phone": "+420777300409", "role": "manager"}); st != http.StatusNotFound {
		t.Fatalf("B invites to A's job: %d", st)
	}
	if st, body := hs.do("POST", "/v1/w/"+wsB+"/invites", "pc-b-inv2", coordB, map[string]any{"kind": "customer",
		"phone": "+420777300409", "project_id": pid, "contact_role": "manager"}); st != http.StatusNotFound || code(body) != "project_not_found" {
		t.Fatalf("B invites to A's job via own workspace: %d %v", st, body)
	}
	if st, body := hs.do("POST", "/v1/w/"+wsB+"/invites", "pc-b-inv3", coordB, map[string]any{"kind": "customer", "phone": "+420777300409"}); st != http.StatusBadRequest || code(body) != "project_required" {
		t.Fatalf("customer invite without job: %d %v", st, body)
	}
	for _, q := range []string{"SELECT count(*) FROM projects", "SELECT count(*) FROM project_contacts"} {
		if err := hs.asUser("+420600000031", q, &n); err != nil || n != 0 {
			t.Fatalf("B: %s = %d: %v", q, n, err)
		}
	}
	// A sees its customers' numbers, B does not.
	if err := hs.asUser("+420600000031", "SELECT count(*) FROM users WHERE phone LIKE '+420777300%'", &n); err != nil || n != 0 {
		t.Fatalf("B sees %d customers: %v", n, err)
	}

	// Removing a contact ends its access; the change is audited.
	del := contactsPath + "/" + r["user_id"].(string)
	for _, key := range []string{"pc-del", "pc-del-again"} {
		if st, _ := hs.do("DELETE", del, key, coordA, nil); st != http.StatusNoContent {
			t.Fatalf("remove contact: %d", st)
		}
	}
	if mine := hs.list(resident, "/v1/projects"); len(mine) != 0 {
		t.Fatalf("removed contact still sees %v", mine)
	}
	if st, _ := hs.do("GET", "/v1/projects/"+pid, "", resident, nil); st != http.StatusNotFound {
		t.Fatalf("removed contact reads the job: %d", st)
	}
	var actions []string
	rows, err := hs.pool.Query(context.Background(), "SELECT action FROM audit_events WHERE entity_id = $1 ORDER BY occurred_at, id", pid)
	if err != nil {
		t.Fatal(err)
	}
	for rows.Next() {
		var a string
		if err := rows.Scan(&a); err != nil {
			t.Fatal(err)
		}
		actions = append(actions, a)
	}
	if got := strings.Join(actions, ","); got != "project.create,project.update,project.contact_remove" {
		t.Fatalf("audit %s", got)
	}
}

func patch(t *testing.T, hs *harness, token, path, key string, body map[string]any) map[string]any {
	t.Helper()
	st, out := hs.do("PATCH", path, key, token, body)
	if st != http.StatusOK {
		t.Fatalf("PATCH %s: %d %v", path, st, out)
	}
	return out
}

func containsID(ids []uuid.UUID, id uuid.UUID) bool {
	for _, x := range ids {
		if x == id {
			return true
		}
	}
	return false
}
