package api

import (
	"net/http"
	"strings"
	"testing"
)

// Acceptance (testers without an SMS gateway): a phone listed in TEST_LOGINS
// signs in with its fixed code, nothing is sent and the code is not logged;
// other phones still get an SMS, and the fixed code does not open them.
func TestTestLogins(t *testing.T) {
	hs := newHarness(t)
	hs.auth.Cfg.TestLogins = map[string]string{"+420777000001": "246810"}

	if st, body := hs.do("POST", "/v1/auth/otp/request", "tl-req", "", map[string]any{"phone": "777 000 001"}); st != http.StatusAccepted {
		t.Fatalf("request: %d %v", st, body)
	}
	if hs.sms.count() != 0 {
		t.Fatalf("test login sent %d SMS", hs.sms.count())
	}
	if strings.Contains(hs.logs.String(), "246810") {
		t.Fatal("test code in the log")
	}
	st, body := hs.do("POST", "/v1/auth/otp/verify", "tl-ver", "", map[string]any{"phone": "+420777000001", "code": "246810", "client": "mobile"})
	if st != http.StatusOK || body["token"] == nil {
		t.Fatalf("verify: %d %v", st, body)
	}

	// Anyone else: a real SMS and a random code.
	if st, _ := hs.do("POST", "/v1/auth/otp/request", "tl-other", "", map[string]any{"phone": "+420777000002"}); st != http.StatusAccepted || hs.sms.count() != 1 {
		t.Fatalf("other phone: %d, %d SMS", st, hs.sms.count())
	}
	if hs.sms.lastCode(t) != "246810" {
		if st, body := hs.do("POST", "/v1/auth/otp/verify", "tl-other-ver", "", map[string]any{"phone": "+420777000002", "code": "246810", "client": "mobile"}); st != http.StatusBadRequest {
			t.Fatalf("fixed code opened another phone: %d %v", st, body)
		}
	}
}

// Acceptance: a test login by e-mail. The address is on a reserved domain,
// needs no invitation, gets no message, and its fixed code signs in. The
// same code opens nobody else's address.
func TestTestLoginByEmail(t *testing.T) {
	hs := newHarness(t)
	hs.auth.Cfg.TestLogins = map[string]string{"petr.k7m2q9@example.com": "246810"}

	if st, body := hs.do("POST", "/v1/auth/otp/request", "tle-req", "", map[string]any{"email": " Petr.K7m2q9@Example.com "}); st != http.StatusAccepted {
		t.Fatalf("request: %d %v", st, body)
	}
	if hs.sms.count() != 0 {
		t.Fatalf("test login sent %d messages", hs.sms.count())
	}
	if strings.Contains(hs.logs.String(), "246810") || strings.Contains(hs.logs.String(), "petr.k7m2q9") {
		t.Fatal("test login in the log")
	}
	if st, body := hs.do("POST", "/v1/auth/otp/verify", "tle-bad", "", map[string]any{"email": "petr.k7m2q9@example.com", "code": "000000", "client": "mobile"}); st != http.StatusBadRequest {
		t.Fatalf("wrong code: %d %v", st, body)
	}
	st, body := hs.do("POST", "/v1/auth/otp/verify", "tle-ver", "", map[string]any{"email": "petr.k7m2q9@example.com", "code": "246810", "client": "mobile"})
	token, _ := body["token"].(string)
	if st != http.StatusOK || token == "" {
		t.Fatalf("verify: %d %v", st, body)
	}
	if st, me := hs.do("GET", "/v1/me", "", token, nil); st != http.StatusOK || me["email"] != "petr.k7m2q9@example.com" {
		t.Fatalf("me: %d %v", st, me)
	}

	// An address nobody invited, outside the test logins: the same answer,
	// no message, and the fixed code does not fit.
	if st, _ := hs.do("POST", "/v1/auth/otp/request", "tle-other", "", map[string]any{"email": "jana@example.com"}); st != http.StatusAccepted || hs.sms.count() != 0 {
		t.Fatalf("other address: %d, %d messages", st, hs.sms.count())
	}
	if st, body := hs.do("POST", "/v1/auth/otp/verify", "tle-other-ver", "", map[string]any{"email": "jana@example.com", "code": "246810", "client": "mobile"}); st != http.StatusBadRequest {
		t.Fatalf("fixed code opened another address: %d %v", st, body)
	}
}
