package api

import (
	"context"
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

// last returns the last message sent.
func (b *smsBox) last(t *testing.T) notify.Message {
	t.Helper()
	b.mu.Lock()
	defer b.mu.Unlock()
	if len(b.msgs) == 0 {
		t.Fatal("no message sent")
	}
	return b.msgs[len(b.msgs)-1]
}

// Acceptance (pilot, sign-in by e-mail): there is no SMS gateway, so a
// person signs in with a code sent to their e-mail address. Only addresses
// that may sign in get a message; the answer is the same for every
// address. The address is in no log and no audit record.
func TestEmailSignIn(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	const email, stranger = "jana@example.test", "nobody@example.test"
	hs.auth.Cfg.SignupEmails = map[string]bool{email: true}

	for i, bad := range []map[string]any{
		{},
		{"phone": "+420777123456", "email": email},
		{"email": "jana"},
		{"email": "Jana <jana@example.test>"},
	} {
		want := "phone_or_email"
		if i >= 2 {
			want = "invalid_email"
		}
		if st, body := hs.do("POST", "/v1/auth/otp/request", "em-bad-"+want+string(rune('a'+i)), "", bad); st != http.StatusBadRequest || code(body) != want {
			t.Fatalf("request %v: %d %v, want %s", bad, st, body, want)
		}
	}

	// The code goes by e-mail, once, in the person's language.
	st, body := hs.do("POST", "/v1/auth/otp/request", "em-req-1", "", map[string]any{"email": " Jana@Example.TEST ", "locale": "en"})
	if st != http.StatusAccepted || body["email"] != email || body["phone"] != nil {
		t.Fatalf("request: %d %v", st, body)
	}
	if st, _ = hs.do("POST", "/v1/auth/otp/request", "em-req-1", "", map[string]any{"email": " Jana@Example.TEST ", "locale": "en"}); st != http.StatusAccepted || hs.sms.count() != 1 {
		t.Fatalf("replay: %d, %d messages", st, hs.sms.count())
	}
	msg := hs.sms.last(t)
	mailCode := hs.sms.lastCode(t)
	if msg.Channel != notify.Email || msg.To != email || msg.Template != "login_code_email" || msg.HTML == "" ||
		!strings.Contains(msg.Subject, mailCode) || !strings.Contains(msg.Text, "sign-in code") {
		t.Fatalf("message: %+v", msg)
	}
	if st, body = hs.do("POST", "/v1/auth/otp/request", "em-req-2", "", map[string]any{"email": email}); st != http.StatusTooManyRequests || code(body) != "resend_too_soon" {
		t.Fatalf("resend: %d %v", st, body)
	}

	wrong := "000000"
	if mailCode == wrong {
		wrong = "111111"
	}
	if st, body = hs.do("POST", "/v1/auth/otp/verify", "em-ver-0", "", map[string]any{"email": email, "code": wrong, "client": "web"}); st != http.StatusBadRequest || code(body) != "invalid_code" {
		t.Fatalf("wrong code: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/auth/otp/verify", "em-ver-x", "", map[string]any{"code": mailCode, "client": "web"}); st != http.StatusBadRequest || code(body) != "phone_or_email" {
		t.Fatalf("verify without an address: %d %v", st, body)
	}
	st, body = hs.do("POST", "/v1/auth/otp/verify", "em-ver-1", "", map[string]any{"email": "JANA@example.test", "code": mailCode, "client": "web", "locale": "en"})
	if st != http.StatusOK {
		t.Fatalf("verify: %d %v", st, body)
	}
	token := body["token"].(string)
	me := body["me"].(map[string]any)
	if me["email"] != email || me["phone"] != "" || me["locale"] != "en" {
		t.Fatalf("me: %v", me)
	}
	// The person is a full user: a name and a workspace of their own.
	if st, me = hs.do("PATCH", "/v1/me", "em-name", token, map[string]any{"name": "Jana Dvořáková"}); st != http.StatusOK || me["email"] != email {
		t.Fatalf("name: %d %v", st, me)
	}
	hs.createWorkspace(token, "Studio E")

	// Somebody else's address: the same answer and the same limits, but no
	// message, no usable code and no account.
	sent := hs.sms.count()
	st, body = hs.do("POST", "/v1/auth/otp/request", "em-str-1", "", map[string]any{"email": stranger})
	if st != http.StatusAccepted || body["email"] != stranger || body["expires_in"] == nil || hs.sms.count() != sent {
		t.Fatalf("unknown address: %d %v, messages %d → %d", st, body, sent, hs.sms.count())
	}
	if st, body = hs.do("POST", "/v1/auth/otp/request", "em-str-2", "", map[string]any{"email": stranger}); st != http.StatusTooManyRequests || code(body) != "resend_too_soon" {
		t.Fatalf("unknown address, second request: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/auth/otp/verify", "em-str-v", "", map[string]any{"email": stranger, "code": "123456", "client": "web"}); st != http.StatusBadRequest || code(body) != "invalid_code" {
		t.Fatalf("unknown address, verify: %d %v", st, body)
	}
	var n int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM users WHERE email = $1`, stranger).Scan(&n); err != nil || n != 0 {
		t.Fatalf("an account for the unknown address: %d %v", n, err)
	}

	// Once a user, the address signs in without being listed.
	hs.auth.Cfg.SignupEmails = nil
	hs.now = hs.now.Add(time.Minute)
	if st, body = hs.do("POST", "/v1/auth/otp/request", "em-req-3", "", map[string]any{"email": email}); st != http.StatusAccepted || hs.sms.count() != sent+1 {
		t.Fatalf("known user: %d %v, messages %d", st, body, hs.sms.count())
	}
	st, body = hs.do("POST", "/v1/auth/otp/verify", "em-ver-3", "", map[string]any{"email": email, "code": hs.sms.lastCode(t), "client": "mobile"})
	if st != http.StatusOK || body["me"].(map[string]any)["name"] != "Jana Dvořáková" {
		t.Fatalf("second sign-in: %d %v", st, body)
	}

	// The relay is down: an error the client can show, and no code is left.
	hs.now = hs.now.Add(time.Minute)
	hs.sms.fail = true
	if st, body = hs.do("POST", "/v1/auth/otp/request", "em-req-4", "", map[string]any{"email": email}); st != http.StatusServiceUnavailable || code(body) != "email_unavailable" {
		t.Fatalf("relay down: %d %v", st, body)
	}
	hs.sms.fail = false
	if st, body = hs.do("POST", "/v1/auth/otp/request", "em-req-5", "", map[string]any{"email": email}); st != http.StatusAccepted {
		t.Fatalf("after the relay recovered: %d %v", st, body)
	}

	// A phone number is another person; the phone flow is unchanged.
	phoneToken := hs.signIn("+420777123999")
	if st, me = hs.do("GET", "/v1/me", "", phoneToken, nil); st != http.StatusOK || me["phone"] != "+420777123999" || me["email"] != nil {
		t.Fatalf("phone user: %d %v", st, me)
	}

	// The address is in no audit record and no log line.
	var diffs string
	if err := hs.pool.QueryRow(ctx, `SELECT string_agg(diff::text, ' ') FROM audit_events WHERE action = 'auth.login'`).Scan(&diffs); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(diffs, `"email"`) || strings.Contains(diffs, "example.test") {
		t.Fatalf("audit of sign-ins: %s", diffs)
	}
	if logs := hs.logs.String(); strings.Contains(logs, "jana@") || strings.Contains(logs, "nobody@") {
		t.Fatalf("an address in the log: %s", logs)
	}
}
