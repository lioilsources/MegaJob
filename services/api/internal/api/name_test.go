package api

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"testing"
)

// name is the caller's name as GET /v1/me answers it.
func (hs *harness) name(token string) string {
	hs.t.Helper()
	st, me := hs.do("GET", "/v1/me", "", token, nil)
	if st != http.StatusOK {
		hs.t.Fatalf("me: %d %v", st, me)
	}
	return me["name"].(string)
}

// networkName is the name of the only craftsman in the workspace's network.
func (hs *harness) networkName(token, ws string) string {
	hs.t.Helper()
	net := hs.list(token, "/v1/w/"+ws+"/providers")
	if len(net) != 1 {
		hs.t.Fatalf("network %v", net)
	}
	return net[0].(map[string]any)["name"].(string)
}

// Acceptance (pilot, a person's name): the coordinator names the person in
// the invitation and the workspace shows that name instead of the number
// once the person accepts. Everybody can change their own name; a name the
// person already has is not replaced by an invitation. The audit records
// that a name changed and who did it, never the name.
func TestPersonName(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	const coordPhone, craftPhone, custPhone, plainPhone = "+420600000031", "+420777000331", "+420777000332", "+420777000333"
	coord := hs.signIn(coordPhone)
	ws := hs.createWorkspace(coord, "Studio N")

	// The coordinator enters their own name; spaces are tidied.
	st, me := hs.do("PATCH", "/v1/me", "me-1", coord, map[string]any{"name": "  Jana   Dvořáková "})
	if st != http.StatusOK || me["name"] != "Jana Dvořáková" || me["phone"] != coordPhone || len(me["workspaces"].([]any)) != 1 {
		t.Fatalf("own name: %d %v", st, me)
	}
	if st, me = hs.do("PATCH", "/v1/me", "me-1", coord, map[string]any{"name": "Jana Dvořáková"}); st != http.StatusOK || me["name"] != "Jana Dvořáková" {
		t.Fatalf("replay: %d %v", st, me)
	}
	if st, body := hs.do("PATCH", "/v1/me", "me-1", coord, map[string]any{"name": "Někdo Jiný"}); st != http.StatusUnprocessableEntity || code(body) != "idempotency_key_reused" {
		t.Fatalf("key reused: %d %v", st, body)
	}
	for i, bad := range []string{"", "   ", strings.Repeat("ž", 101), "Jana\u0000D"} {
		if st, body := hs.do("PATCH", "/v1/me", fmt.Sprint("me-bad-", i), coord, map[string]any{"name": bad}); st != http.StatusBadRequest || code(body) != "invalid_name" {
			t.Fatalf("name %q: %d %v", bad, st, body)
		}
	}
	if st, _ := hs.do("PATCH", "/v1/me", "me-anon", "", map[string]any{"name": "Jana"}); st != http.StatusUnauthorized {
		t.Fatalf("anonymous: %d", st)
	}
	if st, _ := hs.do("PATCH", "/v1/me", "", coord, map[string]any{"name": "Jana"}); st != http.StatusBadRequest {
		t.Fatalf("no key: %d", st)
	}
	if got := hs.name(coord); got != "Jana Dvořáková" {
		t.Fatalf("name after refused writes: %q", got)
	}

	// An invitation carries the name; the list shows it, the link does not.
	path := "/v1/w/" + ws + "/invites"
	if st, body := hs.do("POST", path, "n-inv-long", coord, map[string]any{"kind": "provider", "phone": craftPhone,
		"name": strings.Repeat("a", 101)}); st != http.StatusBadRequest || code(body) != "invalid_name" {
		t.Fatalf("long name in an invitation: %d %v", st, body)
	}
	st, inv := hs.do("POST", path, "n-inv-1", coord, map[string]any{"kind": "provider", "phone": craftPhone, "name": " Petr  Novák "})
	if st != http.StatusCreated || inv["name"] != "Petr Novák" {
		t.Fatalf("invite: %d %v", st, inv)
	}
	invite := inv["id"].(string)
	if l := hs.list(coord, path); len(l) != 1 || l[0].(map[string]any)["name"] != "Petr Novák" {
		t.Fatalf("invitations: %v", l)
	}
	link := hs.lastInviteToken()
	if st, body := hs.do("GET", "/v1/invites/"+link, "", "", nil); st != http.StatusOK || strings.Contains(fmt.Sprint(body), "Petr") {
		t.Fatalf("the link shows the name before sign-in: %d %v", st, body)
	}

	// The craftsman has no name until they accept; then the workspace sees it.
	crafts := hs.signIn(craftPhone)
	if got := hs.name(crafts); got != "" {
		t.Fatalf("name before accepting: %q", got)
	}
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "n-acc-1", crafts, nil); st != http.StatusOK {
		t.Fatalf("accept: %d %v", st, body)
	}
	if got := hs.name(crafts); got != "Petr Novák" {
		t.Fatalf("name after accepting: %q", got)
	}
	if got := hs.networkName(coord, ws); got != "Petr Novák" {
		t.Fatalf("network shows %q", got)
	}

	// Their own change wins and the network follows.
	if st, me := hs.do("PATCH", "/v1/me", "me-craft", crafts, map[string]any{"name": "Petr Novák ml."}); st != http.StatusOK || me["name"] != "Petr Novák ml." {
		t.Fatalf("craftsman renames: %d %v", st, me)
	}
	if got := hs.networkName(coord, ws); got != "Petr Novák ml." {
		t.Fatalf("network after the change shows %q", got)
	}

	// Another coordinator's name for the same person does not replace it.
	coordB := hs.signIn("+420600000032")
	wsB := hs.createWorkspace(coordB, "Studio O")
	if st, body := hs.do("POST", "/v1/w/"+wsB+"/invites", "n-inv-b", coordB, map[string]any{"kind": "provider", "phone": craftPhone,
		"name": "Péťa obkladač"}); st != http.StatusCreated {
		t.Fatalf("second invite: %d %v", st, body)
	}
	if st, body := hs.do("POST", "/v1/invites/"+hs.lastInviteToken()+"/accept", "n-acc-b", crafts, nil); st != http.StatusOK {
		t.Fatalf("second accept: %d %v", st, body)
	}
	if got, net := hs.name(crafts), hs.networkName(coordB, wsB); got != "Petr Novák ml." || net != "Petr Novák ml." {
		t.Fatalf("after the second invitation: me %q, network %q", got, net)
	}

	// A customer contact gets the name too.
	job := hs.jobFor(coord, ws, "Koupelna N")
	st, inv = hs.do("POST", job+"/contacts", "n-inv-c", coord, map[string]any{"phone": custPhone, "role": "manager", "name": "Marie Svobodová"})
	if st != http.StatusCreated || inv["name"] != "Marie Svobodová" {
		t.Fatalf("contact invite: %d %v", st, inv)
	}
	link = hs.lastInviteToken()
	cust := hs.signIn(custPhone)
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "n-acc-c", cust, nil); st != http.StatusOK {
		t.Fatalf("contact accept: %d %v", st, body)
	}
	if cs := hs.list(coord, job+"/contacts"); len(cs) != 1 || cs[0].(map[string]any)["name"] != "Marie Svobodová" {
		t.Fatalf("contacts: %v", cs)
	}

	// Without a name in the invitation nothing is made up.
	if st, inv := hs.do("POST", "/v1/w/"+wsB+"/invites", "n-inv-p", coordB, map[string]any{"kind": "member", "phone": plainPhone}); st != http.StatusCreated || inv["name"] != nil {
		t.Fatalf("plain invite: %d %v", st, inv)
	}
	link = hs.lastInviteToken()
	plain := hs.signIn(plainPhone)
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "n-acc-p", plain, nil); st != http.StatusOK {
		t.Fatalf("plain accept: %d %v", st, body)
	}
	if got := hs.name(plain); got != "" {
		t.Fatalf("a name out of nowhere: %q", got)
	}

	// The audit: two people changed their own name, each once, by themselves.
	var n int
	var diffs, actors string
	if err := hs.pool.QueryRow(ctx, `SELECT count(*), coalesce(string_agg(diff::text, ' '), ''),
		coalesce(string_agg(actor_id::text, ' ' ORDER BY occurred_at, id), '') FROM audit_events WHERE action = 'user.name'`).Scan(&n, &diffs, &actors); err != nil {
		t.Fatal(err)
	}
	if want := hs.userID(coordPhone).String() + " " + hs.userID(craftPhone).String(); n != 2 || actors != want {
		t.Fatalf("audit user.name: %d records by %s, want 2 by %s", n, actors, want)
	}
	var accept string
	if err := hs.pool.QueryRow(ctx, `SELECT diff::text FROM audit_events WHERE action = 'invite.accept' AND entity_id = $1`, invite).Scan(&accept); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(accept, "from_invite") {
		t.Fatalf("accepting does not say where the name came from: %s", accept)
	}
	var stored string
	if err := hs.pool.QueryRow(ctx, `SELECT coalesce(string_agg(response::text, ' '), '') FROM idempotency_keys WHERE scope LIKE '%:me.name'`).Scan(&stored); err != nil {
		t.Fatal(err)
	}
	for _, leak := range []string{"Novák", "Dvořák", "Svobodov"} {
		if strings.Contains(diffs, leak) || strings.Contains(accept, leak) || strings.Contains(stored, leak) {
			t.Fatalf("a name leaked: audit %s | %s, stored answers %s", diffs, accept, stored)
		}
	}
}
