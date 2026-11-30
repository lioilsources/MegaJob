package api

import (
	"context"
	"net/http"
	"strings"
	"testing"
	"time"
)

// jobFor creates a site and a job in a workspace and returns the job path.
func (hs *harness) jobFor(token, ws, title string) string {
	hs.t.Helper()
	st, site := hs.do("POST", "/v1/w/"+ws+"/sites", "cr-site-"+title, token, map[string]any{"address_text": title + " 1, Praha", "lat": 50.1, "lon": 14.4,
		"access_note": "klíč u sousedky"})
	if st != http.StatusCreated {
		hs.t.Fatalf("site: %d %v", st, site)
	}
	st, job := hs.do("POST", "/v1/w/"+ws+"/projects", "cr-job-"+title, token, map[string]any{"site_id": site["id"], "title": title})
	if st != http.StatusCreated {
		hs.t.Fatalf("job: %d %v", st, job)
	}
	return "/v1/w/" + ws + "/projects/" + job["id"].(string)
}

func (hs *harness) offer(token, job, key, provider, day, from, to string) string {
	hs.t.Helper()
	st, sh := hs.do("POST", job+"/shifts", key, token, map[string]any{"provider_id": provider, "planned_date": day,
		"window_start": from, "window_end": to, "kind": "day"})
	if st != http.StatusCreated {
		hs.t.Fatalf("offer: %d %v", st, sh)
	}
	return sh["id"].(string)
}

func (hs *harness) notifications(phone, typ string) int {
	hs.t.Helper()
	var n int
	if err := hs.pool.QueryRow(context.Background(), `SELECT count(*) FROM notifications nt JOIN users u ON u.id = nt.user_id
		WHERE u.phone = $1 AND nt.type = $2`, phone, typ).Scan(&n); err != nil {
		hs.t.Fatal(err)
	}
	return n
}

// Acceptance (1.5a, B2, C1–C3): a craftsman invited by two coordinators has
// one account and one list across both. Taking, declining and releasing
// shifts works as the plan says; a coordinator sees the craftsman's other
// work only as busy time, and not at all when the craftsman turns it off.
func TestCraftsmanShifts(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	const craftPhone = "+420777200300"
	coordB := hs.signIn("+420600000061")
	wsB := hs.createWorkspace(coordB, "Studio B")
	if st, _ := hs.do("POST", "/v1/w/"+wsB+"/invites", "cr-inv-b", coordB, map[string]any{"kind": "provider", "phone": craftPhone}); st != http.StatusCreated {
		t.Fatal(st)
	}
	tok := hs.lastInviteToken()
	crafts := hs.signIn(craftPhone)
	if st, _ := hs.do("POST", "/v1/invites/"+tok+"/accept", "cr-acc-b", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	if net := hs.list(coordB, "/v1/w/"+wsB+"/providers"); len(net) != 1 || net[0].(map[string]any)["provider_id"] != provider {
		t.Fatalf("B2: one provider across workspaces, got %v", net)
	}

	jobA, jobB := hs.jobFor(coordA, wsA, "Koupelna"), hs.jobFor(coordB, wsB, "Kuchyne")
	a1 := hs.offer(coordA, jobA, "cr-a1", provider, "2026-12-03", "07:30", "15:30")
	b1 := hs.offer(coordB, jobB, "cr-b1", provider, "2026-12-04", "08:00", "12:00")
	b2 := hs.offer(coordB, jobB, "cr-b2", provider, "2026-12-05", "08:00", "12:00")

	mine := func() map[string]map[string]any {
		out := map[string]map[string]any{}
		for _, x := range hs.list(crafts, "/v1/shifts?from=2026-12-01&to=2026-12-10") {
			s := x.(map[string]any)
			out[s["id"].(string)] = s
		}
		return out
	}
	list := mine()
	if len(list) != 3 || list[a1]["workspace_name"] != "Studio A" || list[b1]["workspace_name"] != "Studio B" ||
		list[a1]["status"] != "offered" || list[a1]["address_text"] != nil || !sameInstant(list[a1]["freeze_at"], "2026-12-01T06:30:00Z") {
		t.Fatalf("B2 list across workspaces: %v", list)
	}

	act := func(key, id, step string, body map[string]any) (int, map[string]any) {
		return hs.do("POST", "/v1/shifts/"+id+"/"+step, key, crafts, body)
	}
	// Take (C2): held, and now the address shows.
	if st, s := act("cr-acc-1", a1, "accept", nil); st != http.StatusOK || s["status"] != "held" || s["address_text"] != "Koupelna 1, Praha" || s["access_note"] != "klíč u sousedky" {
		t.Fatalf("accept: %d %v", st, s)
	}
	if st, s := act("cr-acc-1b", a1, "accept", nil); st != http.StatusOK || s["status"] != "held" {
		t.Fatalf("accept again: %d %v", st, s)
	}
	// Decline (C1): no effect beyond the audit; the coordinator learns.
	if st, s := act("cr-dec-1", b1, "decline", nil); st != http.StatusOK || s["status"] != "declined" {
		t.Fatalf("decline: %d %v", st, s)
	}
	if got := hs.auditActions(b1); got != "shift.create,shift.decline" {
		t.Fatalf("decline audit %s", got)
	}
	if hs.notifications("+420600000061", "shift_declined") != 1 || hs.notifications(craftPhone, "shift_declined") != 0 {
		t.Fatal("decline notifications")
	}
	if st, _ := act("cr-dec-2", a1, "decline", nil); st != http.StatusConflict {
		t.Fatalf("decline a held shift: %d", st)
	}
	// Strangers cannot act on the shift.
	if st, _ := hs.do("POST", "/v1/shifts/"+a1+"/accept", "cr-x", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("stranger accepts: %d", st)
	}

	// B2: A sees B's work only as time, and not after the craftsman hides it.
	if st, _ := act("cr-acc-2", b2, "accept", nil); st != http.StatusOK {
		t.Fatal(st)
	}
	busy := "/v1/w/" + wsA + "/providers/" + provider + "/busy?from=2026-12-01&to=2026-12-10"
	slots := hs.list(coordA, busy)
	if len(slots) != 1 {
		t.Fatalf("busy %v", slots)
	}
	if s := slots[0].(map[string]any); len(s) != 3 || s["planned_date"] != "2026-12-05" || s["window_start"] != "08:00" {
		t.Fatalf("busy slot shows more than time: %v", s)
	}
	if st, p := hs.do("PATCH", "/v1/me/privacy", "cr-priv", crafts, map[string]any{"busy_visible_to_my_coordinators": false}); st != http.StatusOK || p["busy_visible_to_my_coordinators"] != false {
		t.Fatalf("privacy: %d %v", st, p)
	}
	if slots := hs.list(coordA, busy); len(slots) != 0 {
		t.Fatalf("hidden busy still shown: %v", slots)
	}
	if st, _ := hs.do("GET", "/v1/w/"+wsA+"/providers/"+provider+"/busy", "", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("B reads A's busy view: %d", st)
	}

	// Release from held: one tap, the coordinator is told (C3).
	if st, s := act("cr-rel-1", b2, "release", nil); st != http.StatusOK || s["status"] != "released" {
		t.Fatalf("release held: %d %v", st, s)
	}
	if hs.notifications("+420600000061", "shift_released") != 1 {
		t.Fatal("release notification")
	}

	// Freeze: held turns firm 48 h before the window, once.
	ctx := context.Background()
	freezeAt := time.Date(2026, 12, 1, 6, 30, 0, 0, time.UTC)
	if n, err := hs.craft.FreezeDue(ctx, freezeAt.Add(-time.Minute)); err != nil || n != 0 {
		t.Fatalf("freeze before: %d %v", n, err)
	}
	if n, err := hs.craft.FreezeDue(ctx, freezeAt); err != nil || n != 1 {
		t.Fatalf("freeze: %d %v", n, err)
	}
	if n, _ := hs.craft.FreezeDue(ctx, freezeAt.Add(time.Hour)); n != 0 {
		t.Fatalf("freeze again: %d", n)
	}
	if s := mine()[a1]; s["status"] != "firm" || s["firm_at"] == nil {
		t.Fatalf("after freeze %v", s)
	}
	if !strings.Contains(hs.auditActions(a1), "shift.firm") {
		t.Fatal("freeze not audited")
	}

	// Release from firm needs a reason; then the coordinator offers it again.
	if st, body := act("cr-rel-2", a1, "release", nil); st != http.StatusBadRequest || code(body) != "reason_required" {
		t.Fatalf("release firm without reason: %d %v", st, body)
	}
	if st, s := act("cr-rel-3", a1, "release", map[string]any{"reason": "Nemoc"}); st != http.StatusOK || s["status"] != "released" {
		t.Fatalf("release firm: %d %v", st, s)
	}
	if hs.notifications("+420600000021", "shift_released") != 1 {
		t.Fatal("A not told about the release")
	}
	re := patch(t, hs, coordA, jobA+"/shifts/"+a1, "cr-reoffer", map[string]any{"window_start": "08:00"})
	if re["status"] != "offered" {
		t.Fatalf("offer again: %v", re)
	}
	// Taking it after the freeze time makes it firm right away.
	hs.now = freezeAt.Add(24 * time.Hour)
	if st, s := act("cr-acc-3", a1, "accept", nil); st != http.StatusOK || s["status"] != "firm" {
		t.Fatalf("accept after freeze: %d %v", st, s)
	}
}

func sameInstant(got any, want string) bool {
	g, err1 := time.Parse(time.RFC3339, got.(string))
	w, err2 := time.Parse(time.RFC3339, want)
	return err1 == nil && err2 == nil && g.Equal(w)
}
