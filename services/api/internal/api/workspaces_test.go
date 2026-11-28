package api

import (
	"context"
	"net/http"
	"regexp"
	"testing"
	"time"
)

var inviteLink = regexp.MustCompile(`https://app\.megajob\.test/i/([A-Za-z0-9_-]+)`)

func (hs *harness) lastInviteToken() string {
	hs.t.Helper()
	m := inviteLink.FindStringSubmatch(hs.sms.lastText())
	if m == nil {
		hs.t.Fatalf("no invite link in %q", hs.sms.lastText())
	}
	return m[1]
}

func (hs *harness) createWorkspace(token, name string) string {
	hs.t.Helper()
	st, body := hs.do("POST", "/v1/workspaces", "ws-"+name, token, map[string]any{"name": name})
	if st != http.StatusCreated || body["role"] != "owner" {
		hs.t.Fatalf("create workspace %s: %d %v", name, st, body)
	}
	return body["id"].(string)
}

// Acceptance (1.3, B5): a craftsman invited by SMS opens the link, signs in
// with the invited number and is in the workspace's network without IČO. A
// second coordinator's invite reuses the same provider (B2 groundwork).
func TestInviteCraftsmanBySMS(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	coordA := hs.signIn("+420600000001")
	wsA := hs.createWorkspace(coordA, "Studio A")
	// A retry of the create answers the same workspace.
	if st, body := hs.do("POST", "/v1/workspaces", "ws-Studio A", coordA, map[string]any{"name": "Studio A"}); st != http.StatusCreated || body["id"] != wsA {
		t.Fatalf("create replay: %d %v", st, body)
	}

	const craftsman = "+420777000111"
	st, body := hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-1", coordA, map[string]any{"kind": "provider", "phone": "777 000 111", "locale": "uk"})
	if st != http.StatusCreated || body["phone"] != craftsman {
		t.Fatalf("invite: %d %v", st, body)
	}
	sent := hs.sms.count()
	if st, _ = hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-1", coordA, map[string]any{"kind": "provider", "phone": "777 000 111", "locale": "uk"}); st != http.StatusCreated || hs.sms.count() != sent {
		t.Fatalf("invite replay: %d, SMS %d → %d", st, sent, hs.sms.count())
	}
	link := hs.lastInviteToken()

	// The link works before sign-in and hides the number.
	st, body = hs.do("GET", "/v1/invites/"+link, "", "", nil)
	if st != http.StatusOK || body["workspace_name"] != "Studio A" || body["status"] != "open" || body["phone_hint"] != "+420 *** *** 111" {
		t.Fatalf("preview: %d %v", st, body)
	}
	// Someone else who got the link forwarded cannot use it.
	other := hs.signIn("+420600999999")
	if st, body = hs.do("POST", "/v1/invites/"+link+"/accept", "acc-x", other, nil); st != http.StatusForbidden || code(body) != "invite_phone_mismatch" {
		t.Fatalf("foreign accept: %d %v", st, body)
	}
	// The craftsman signs in and accepts; no IČO anywhere.
	crafts := hs.signIn(craftsman)
	st, body = hs.do("POST", "/v1/invites/"+link+"/accept", "acc-1", crafts, nil)
	if st != http.StatusOK || body["workspace_id"] != wsA || body["kind"] != "provider" {
		t.Fatalf("accept: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/invites/"+link+"/accept", "acc-2", crafts, nil); st != http.StatusOK {
		t.Fatalf("accept again: %d %v", st, body)
	}
	if st, body = hs.do("GET", "/v1/invites/"+link, "", "", nil); body["status"] != "accepted" {
		t.Fatalf("preview after accept: %d %v", st, body)
	}

	// A second coordinator invites the same craftsman: still one provider.
	coordB := hs.signIn("+420600000002")
	wsB := hs.createWorkspace(coordB, "Studio B")
	if st, body = hs.do("POST", "/v1/w/"+wsB+"/invites", "inv-b", coordB, map[string]any{"kind": "provider", "phone": craftsman}); st != http.StatusCreated {
		t.Fatalf("invite B: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/invites/"+hs.lastInviteToken()+"/accept", "acc-b", crafts, nil); st != http.StatusOK {
		t.Fatalf("accept B: %d %v", st, body)
	}
	var providers, links int
	if err := hs.pool.QueryRow(ctx, `SELECT count(DISTINCT pm.provider_id), (SELECT count(*) FROM workspace_providers)
		FROM provider_members pm JOIN users u ON u.id = pm.user_id WHERE u.phone = $1`, craftsman).Scan(&providers, &links); err != nil {
		t.Fatal(err)
	}
	if providers != 1 || links != 2 {
		t.Fatalf("providers %d, workspace links %d; want 1 and 2", providers, links)
	}

	// Links expire.
	if st, _ = hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-late", coordA, map[string]any{"kind": "provider", "phone": "+420777000222"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	late := hs.lastInviteToken()
	hs.now = hs.now.Add(15 * 24 * time.Hour)
	lateUser := hs.signIn("+420777000222")
	if st, body = hs.do("POST", "/v1/invites/"+late+"/accept", "acc-late", lateUser, nil); st != http.StatusGone || code(body) != "invite_expired" {
		t.Fatalf("expired accept: %d %v", st, body)
	}
}

// B1 for workspaces and invitations: coordinator B sees nothing of A.
func TestWorkspaceIsolation(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	coordA := hs.signIn("+420600000011")
	wsA := hs.createWorkspace(coordA, "Studio A")
	if st, _ := hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-a", coordA, map[string]any{"kind": "provider", "phone": "+420777111222"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	linkA := hs.lastInviteToken()
	crafts := hs.signIn("+420777111222")
	if st, _ := hs.do("POST", "/v1/invites/"+linkA+"/accept", "acc-a", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	if _, err := hs.pool.Exec(ctx, "UPDATE workspace_providers SET private_note = 'spolehlivý, drahý'"); err != nil {
		t.Fatal(err)
	}

	coordB := hs.signIn("+420600000012")
	hs.createWorkspace(coordB, "Studio B")
	if ws := hs.list(coordB, "/v1/workspaces"); len(ws) != 1 || ws[0].(map[string]any)["name"] != "Studio B" {
		t.Fatalf("B lists %v", ws)
	}
	for _, tc := range []struct{ method, path string }{
		{"GET", "/v1/w/" + wsA + "/invites"},
		{"POST", "/v1/w/" + wsA + "/invites"},
	} {
		st, body := hs.do(tc.method, tc.path, "iso-key-1", coordB, map[string]any{"kind": "provider", "phone": "+420777333444"})
		if st != http.StatusNotFound {
			t.Fatalf("B %s %s: %d %v", tc.method, tc.path, st, body)
		}
	}
	// A viewer of A may not invite.
	if st, _ := hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-viewer", coordA, map[string]any{"kind": "member", "phone": "+420600000013", "member_role": "viewer"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	viewerLink := hs.lastInviteToken()
	viewer := hs.signIn("+420600000013")
	if st, body := hs.do("POST", "/v1/invites/"+viewerLink+"/accept", "acc-v", viewer, nil); st != http.StatusOK {
		t.Fatalf("viewer accept: %d %v", st, body)
	}
	if st, body := hs.do("POST", "/v1/w/"+wsA+"/invites", "inv-by-viewer", viewer, map[string]any{"kind": "provider", "phone": "+420777555666"}); st != http.StatusForbidden {
		t.Fatalf("viewer invites: %d %v", st, body)
	}
	// Under row-level security B reads no row of A's network or invitations,
	// and the craftsman does not read A's private note.
	for _, tc := range []struct {
		phone string
		sql   string
	}{
		{"+420600000012", "SELECT count(*) FROM workspace_providers"},
		{"+420600000012", "SELECT count(*) FROM invites"},
		{"+420600000012", "SELECT count(*) FROM providers"},
		{"+420777111222", "SELECT count(*) FROM workspace_providers"},
	} {
		var n int
		if err := hs.asUser(tc.phone, tc.sql, &n); err != nil || n != 0 {
			t.Fatalf("%s: %s = %d, %v", tc.phone, tc.sql, n, err)
		}
	}
	var n int
	if err := hs.asUser("+420777111222", "SELECT count(*) FROM providers", &n); err != nil || n != 1 {
		t.Fatalf("craftsman sees own provider: %d %v", n, err)
	}
}
