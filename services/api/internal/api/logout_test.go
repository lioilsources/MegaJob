package api

import (
	"context"
	"net/http"
	"testing"
	"time"
)

// Acceptance: signing out ends the session on the server. The token stops
// working at once, so a copy of it is useless; the person's other device
// stays signed in; the sign-in request of the ended session cannot bring
// it back; and signing out is safe to repeat and never fails. A build of
// the app that does not call it is not affected: its session simply lives
// until it expires.
func TestLogoutEndsTheSession(t *testing.T) {
	hs := newHarness(t)
	ctx := context.Background()
	const phone = "+420777123456"
	hs.now = hs.now.Add(time.Minute)
	if st, body := hs.do("POST", "/v1/auth/otp/request", "lo-request", "", map[string]any{"phone": phone}); st != http.StatusAccepted {
		t.Fatalf("request: %d %v", st, body)
	}
	verify := map[string]any{"phone": phone, "code": hs.sms.lastCode(t), "client": "web"}
	st, body := hs.do("POST", "/v1/auth/otp/verify", "lo-verify", "", verify)
	if st != http.StatusOK {
		t.Fatalf("verify: %d %v", st, body)
	}
	console := body["token"].(string)
	phoneApp := hs.signIn(phone) // the same person on another device
	me := func(token string) int {
		st, _ := hs.do("GET", "/v1/me", "", token, nil)
		return st
	}
	if me(console) != http.StatusOK || me(phoneApp) != http.StatusOK {
		t.Fatal("both devices should be signed in")
	}

	// A write without a usable Idempotency-Key is refused like any other.
	if st, _ := hs.do("POST", "/v1/auth/logout", "", console, nil); st != http.StatusBadRequest {
		t.Fatalf("logout without a key: %d", st)
	}
	if me(console) != http.StatusOK {
		t.Fatal("a refused sign-out must not end the session")
	}

	st, body = hs.do("POST", "/v1/auth/logout", "lo-out", console, nil)
	if st != http.StatusNoContent || body != nil {
		t.Fatalf("logout: %d %v", st, body)
	}
	if me(console) != http.StatusUnauthorized {
		t.Fatal("the token still works after signing out")
	}
	if me(phoneApp) != http.StatusOK {
		t.Fatal("signing out on one device ended the other")
	}
	// The lost-answer retry of the sign-in would hand out a new token for
	// the same session: not for one that was ended.
	if st, body := hs.do("POST", "/v1/auth/otp/verify", "lo-verify", "", verify); st != http.StatusConflict || code(body) != "session_ended" {
		t.Fatalf("sign-in replay after logout: %d %v", st, body)
	}
	// Repeating it, with the ended token, a made-up one or none, is fine.
	for i, token := range []string{console, "no-such-token", ""} {
		if st, body := hs.do("POST", "/v1/auth/logout", "lo-again-"+string(rune('a'+i)), token, nil); st != http.StatusNoContent {
			t.Fatalf("repeated logout %d: %d %v", i, st, body)
		}
	}
	if me(phoneApp) != http.StatusOK {
		t.Fatal("a sign-out without a session ended someone's session")
	}

	var ended, live, audited int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FILTER (WHERE s.revoked_at IS NOT NULL), count(*) FILTER (WHERE s.revoked_at IS NULL)
		FROM sessions s JOIN users u ON u.id = s.user_id WHERE u.phone = $1`, phone).Scan(&ended, &live); err != nil || ended != 1 || live != 1 {
		t.Fatalf("sessions: ended %d, live %d, %v", ended, live, err)
	}
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM audit_events WHERE action = 'auth.logout' AND entity = 'session'
		AND actor_id = (SELECT id FROM users WHERE phone = $1)`, phone).Scan(&audited); err != nil || audited != 1 {
		t.Fatalf("audit of the sign-out: %d %v", audited, err)
	}

	// Signing in again gives a new session.
	if again := hs.signIn(phone); again == console || me(again) != http.StatusOK {
		t.Fatal("cannot sign in after signing out")
	}
}
