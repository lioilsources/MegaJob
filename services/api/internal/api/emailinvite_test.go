package api

import (
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

// emailSignIn signs in with a code sent to the e-mail address.
func (hs *harness) emailSignIn(email string) string {
	hs.t.Helper()
	hs.now = hs.now.Add(time.Minute)
	sent := hs.sms.count()
	if st, body := hs.do("POST", "/v1/auth/otp/request", "em-in-"+email+hs.now.String(), "", map[string]any{"email": email}); st != http.StatusAccepted {
		hs.t.Fatalf("code for %s: %d %v", email, st, body)
	}
	if hs.sms.count() != sent+1 {
		hs.t.Fatalf("no code was sent to %s", email)
	}
	st, body := hs.do("POST", "/v1/auth/otp/verify", "em-ver-"+email+hs.now.String(), "", map[string]any{"email": email, "code": hs.sms.lastCode(hs.t), "client": "mobile"})
	if st != http.StatusOK {
		hs.t.Fatalf("sign-in of %s: %d %v", email, st, body)
	}
	return body["token"].(string)
}

// Acceptance (pilot, invitations by e-mail): the coordinator invites a
// craftsman and a customer by e-mail. The link comes by e-mail, the
// invited person signs in with that address (an open invitation is what
// lets the address get a code) and is in the workspace with the name from
// the invitation. Nobody else can use the link.
func TestInviteByEmail(t *testing.T) {
	hs := newHarness(t)
	const craftMail, custMail = "petr@example.test", "marie@example.test"
	coord := hs.signIn("+420600000041")
	ws := hs.createWorkspace(coord, "Studio M")
	path := "/v1/w/" + ws + "/invites"

	// Before an invitation the address gets no code.
	sent := hs.sms.count()
	if st, _ := hs.do("POST", "/v1/auth/otp/request", "ei-early", "", map[string]any{"email": craftMail}); st != http.StatusAccepted || hs.sms.count() != sent {
		t.Fatalf("a code without an invitation: %d, messages %d → %d", st, sent, hs.sms.count())
	}

	for i, bad := range []map[string]any{
		{"kind": "provider"},
		{"kind": "provider", "phone": "+420777000441", "email": craftMail},
		{"kind": "provider", "email": "petr"},
	} {
		want := "phone_or_email"
		if i == 2 {
			want = "invalid_email"
		}
		if st, body := hs.do("POST", path, "ei-bad-"+string(rune('a'+i)), coord, bad); st != http.StatusBadRequest || code(body) != want {
			t.Fatalf("invite %v: %d %v, want %s", bad, st, body, want)
		}
	}

	// The invitation goes by e-mail with the link.
	st, inv := hs.do("POST", path, "ei-inv-1", coord, map[string]any{"kind": "provider", "email": " Petr@Example.test ", "name": "Petr Novák", "locale": "cs"})
	if st != http.StatusCreated || inv["email"] != craftMail || inv["phone"] != "" || inv["name"] != "Petr Novák" {
		t.Fatalf("invite: %d %v", st, inv)
	}
	msg := hs.sms.last(t)
	if msg.Channel != notify.Email || msg.To != craftMail || msg.Template != "invite_email" || msg.HTML == "" ||
		!strings.Contains(msg.Subject, "Studio M") || !strings.Contains(msg.Text, "https://app.megajob.test/i/") {
		t.Fatalf("message: %+v", msg)
	}
	link := hs.lastInviteToken()
	if l := hs.list(coord, path); len(l) != 1 || l[0].(map[string]any)["email"] != craftMail {
		t.Fatalf("invitations: %v", l)
	}
	st, pv := hs.do("GET", "/v1/invites/"+link, "", "", nil)
	if st != http.StatusOK || pv["email_hint"] != "p***@example.test" || pv["phone_hint"] != "" || pv["status"] != "open" {
		t.Fatalf("preview: %d %v", st, pv)
	}

	// Somebody else, by phone or by another address, cannot accept it.
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "ei-acc-x", coord, nil); st != http.StatusForbidden || code(body) != "invite_phone_mismatch" {
		t.Fatalf("accept by the coordinator: %d %v", st, body)
	}

	// The invited person signs in with the invited address and accepts.
	crafts := hs.emailSignIn(craftMail)
	st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "ei-acc-1", crafts, nil)
	if st != http.StatusOK || body["workspace_id"] != ws || body["kind"] != "provider" {
		t.Fatalf("accept: %d %v", st, body)
	}
	if got := hs.name(crafts); got != "Petr Novák" {
		t.Fatalf("name: %q", got)
	}
	net := hs.list(coord, "/v1/w/"+ws+"/providers")
	if len(net) != 1 {
		t.Fatalf("network: %v", net)
	}
	if e := net[0].(map[string]any); e["name"] != "Petr Novák" || e["email"] != craftMail || e["phone"] != "" {
		t.Fatalf("network entry: %v", e)
	}
	// The craftsman takes shifts like anybody else.
	job := hs.jobFor(coord, ws, "Koupelna M")
	shift := hs.offer(coord, job, "ei-shift", net[0].(map[string]any)["provider_id"].(string), "2026-11-10", "07:30", "15:30")
	if st, body := hs.do("POST", "/v1/shifts/"+shift+"/accept", "ei-take", crafts, nil); st != http.StatusOK || body["status"] != "held" {
		t.Fatalf("take the shift: %d %v", st, body)
	}

	// A customer contact by e-mail.
	st, inv = hs.do("POST", job+"/contacts", "ei-inv-c", coord, map[string]any{"email": custMail, "role": "resident", "name": "Marie Svobodová"})
	if st != http.StatusCreated || inv["email"] != custMail || inv["kind"] != "customer" {
		t.Fatalf("contact invite: %d %v", st, inv)
	}
	if msg := hs.sms.last(t); msg.Channel != notify.Email || msg.Template != "invite_customer_email" || !strings.Contains(msg.Subject, "Koupelna M") {
		t.Fatalf("contact message: %+v", msg)
	}
	link = hs.lastInviteToken()
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "ei-acc-cx", crafts, nil); st != http.StatusForbidden {
		t.Fatalf("accept by another address: %d %v", st, body)
	}
	cust := hs.emailSignIn(custMail)
	if st, body := hs.do("POST", "/v1/invites/"+link+"/accept", "ei-acc-c", cust, nil); st != http.StatusOK {
		t.Fatalf("contact accept: %d %v", st, body)
	}
	cs := hs.list(coord, job+"/contacts")
	if len(cs) != 1 || cs[0].(map[string]any)["email"] != custMail || cs[0].(map[string]any)["name"] != "Marie Svobodová" {
		t.Fatalf("contacts: %v", cs)
	}
	if l := hs.list(cust, "/v1/projects"); len(l) != 1 {
		t.Fatalf("the customer's jobs: %v", l)
	}

	// An expired invitation no longer lets its address get a code.
	if st, _ := hs.do("POST", path, "ei-inv-late", coord, map[string]any{"kind": "member", "email": "late@example.test"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	hs.now = hs.now.Add(15 * 24 * time.Hour)
	sent = hs.sms.count()
	if st, _ := hs.do("POST", "/v1/auth/otp/request", "ei-late", "", map[string]any{"email": "late@example.test"}); st != http.StatusAccepted || hs.sms.count() != sent {
		t.Fatalf("a code for an expired invitation: %d, messages %d → %d", st, sent, hs.sms.count())
	}

	// No address in the log.
	if logs := hs.logs.String(); strings.Contains(logs, "@example.test") {
		t.Fatalf("an address in the log: %s", logs)
	}
}
