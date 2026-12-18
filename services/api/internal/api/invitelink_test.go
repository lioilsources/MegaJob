package api

import (
	"context"
	"net/http"
	"strings"
	"testing"
	"time"
)

// linkToken asks for the link of an invitation and returns its token.
func (hs *harness) linkToken(token, ws, invite, key string) string {
	hs.t.Helper()
	st, body := hs.do("POST", "/v1/w/"+ws+"/invites/"+invite+"/link", key, token, nil)
	if st != http.StatusOK || body["expires_at"] == nil {
		hs.t.Fatalf("invite link: %d %v", st, body)
	}
	m := inviteLink.FindStringSubmatch(body["link"].(string))
	if m == nil {
		hs.t.Fatalf("no invite link in %v", body)
	}
	return m[1]
}

// Acceptance (pilot M4): without an SMS gateway the coordinator takes the
// link of an open invitation in the console and hands it over. Each link
// replaces the ones before, handing it over is audited with its author, and
// the link is kept nowhere: not in the database, the stored answers of
// Idempotency-Keys, the audit or the log.
func TestInviteLinkByHand(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	coord := hs.signIn("+420600000021")
	ws := hs.createWorkspace(coord, "Studio L")
	const craftsman = "+420777000321"
	st, body := hs.do("POST", "/v1/w/"+ws+"/invites", "inv-l", coord, map[string]any{"kind": "provider", "phone": craftsman})
	if st != http.StatusCreated || body["link"] != nil {
		t.Fatalf("invite: %d %v", st, body)
	}
	invite := body["id"].(string)
	sent := hs.lastInviteToken()
	if l := hs.list(coord, "/v1/w/"+ws+"/invites"); len(l) != 1 || l[0].(map[string]any)["link"] != nil {
		t.Fatalf("the list shows a link: %v", l)
	}

	// A new link; the one from the SMS stops working.
	first := hs.linkToken(coord, ws, invite, "link-1")
	if first == sent {
		t.Fatal("the link was not replaced")
	}
	if st, _ := hs.do("GET", "/v1/invites/"+sent, "", "", nil); st != http.StatusNotFound {
		t.Fatalf("the SMS link still works: %d", st)
	}
	if st, body := hs.do("GET", "/v1/invites/"+first, "", "", nil); st != http.StatusOK || body["status"] != "open" {
		t.Fatalf("the new link: %d %v", st, body)
	}
	// A retry of the same request answers a working link again, audited once.
	second := hs.linkToken(coord, ws, invite, "link-1")
	if second == first {
		t.Fatal("a retry answered the stored link")
	}
	if st, _ := hs.do("GET", "/v1/invites/"+first, "", "", nil); st != http.StatusNotFound {
		t.Fatalf("the replaced link still works: %d", st)
	}
	// The same key for another invitation is refused.
	if st, _ := hs.do("POST", "/v1/w/"+ws+"/invites", "inv-l2", coord, map[string]any{"kind": "provider", "phone": "+420777000322"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	other := hs.list(coord, "/v1/w/"+ws+"/invites")[0].(map[string]any)["id"].(string)
	if other == invite {
		other = hs.list(coord, "/v1/w/"+ws+"/invites")[1].(map[string]any)["id"].(string)
	}
	if st, body := hs.do("POST", "/v1/w/"+ws+"/invites/"+other+"/link", "link-1", coord, nil); st != http.StatusUnprocessableEntity || code(body) != "idempotency_key_reused" {
		t.Fatalf("key reused for another invitation: %d %v", st, body)
	}

	// Audited once, with the author, without the link or the number.
	var n int
	var diff, actor string
	if err := hs.pool.QueryRow(ctx, `SELECT count(*), coalesce(string_agg(diff::text, ' '), ''),
		coalesce(string_agg(actor_id::text, ' '), '') FROM audit_events WHERE action = 'invite.link'`).Scan(&n, &diff, &actor); err != nil {
		t.Fatal(err)
	}
	if n != 1 || actor != hs.userID("+420600000021").String() || strings.Contains(diff, "777000321") ||
		strings.Contains(diff, first) || strings.Contains(diff, second) {
		t.Fatalf("audit: %d records by %s: %s", n, actor, diff)
	}
	if got := hs.auditActions(invite); !strings.Contains(got, "invite.link") {
		t.Fatalf("the coordinator's audit page misses invite.link: %s", got)
	}
	// Kept nowhere: stored answers and the log hold no link.
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM idempotency_keys WHERE response::text LIKE '%/i/%'`).Scan(&n); err != nil || n != 0 {
		t.Fatalf("stored answers with a link: %d %v", n, err)
	}
	for _, tok := range []string{first, second} {
		if strings.Contains(hs.logs.String(), tok) {
			t.Fatal("the log holds an invite link")
		}
	}

	// Only owners and coordinators of the workspace get a link.
	stranger := hs.signIn("+420600000022")
	hs.createWorkspace(stranger, "Studio M")
	if st, _ := hs.do("POST", "/v1/w/"+ws+"/invites/"+invite+"/link", "link-x", stranger, nil); st != http.StatusNotFound {
		t.Fatalf("another workspace gets a link: %d", st)
	}
	if st, _ := hs.do("POST", "/v1/w/"+ws+"/invites", "inv-v", coord, map[string]any{"kind": "member", "phone": "+420600000023", "member_role": "viewer"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	viewerLink := hs.lastInviteToken()
	viewer := hs.signIn("+420600000023")
	if st, _ := hs.do("POST", "/v1/invites/"+viewerLink+"/accept", "acc-v", viewer, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.do("POST", "/v1/w/"+ws+"/invites/"+invite+"/link", "link-v", viewer, nil); st != http.StatusForbidden {
		t.Fatalf("a viewer gets a link: %d", st)
	}
	if st, _ := hs.do("POST", "/v1/w/"+ws+"/invites/"+invite+"/link", "", coord, nil); st != http.StatusBadRequest {
		t.Fatalf("no Idempotency-Key: %d", st)
	}

	// The craftsman joins with the link handed over; then it is spent.
	crafts := hs.signIn(craftsman)
	if st, body := hs.do("POST", "/v1/invites/"+second+"/accept", "acc-l", crafts, nil); st != http.StatusOK || body["workspace_id"] != ws {
		t.Fatalf("accept: %d %v", st, body)
	}
	if st, body := hs.do("POST", "/v1/w/"+ws+"/invites/"+invite+"/link", "link-2", coord, nil); st != http.StatusConflict || code(body) != "invite_used" {
		t.Fatalf("link of an accepted invitation: %d %v", st, body)
	}
	// An expired invitation gets no link either: the coordinator invites again.
	hs.now = hs.now.Add(15 * 24 * time.Hour)
	coord = hs.signIn("+420600000021")
	if st, body := hs.do("POST", "/v1/w/"+ws+"/invites/"+other+"/link", "link-3", coord, nil); st != http.StatusGone || code(body) != "invite_expired" {
		t.Fatalf("link of an expired invitation: %d %v", st, body)
	}
}
