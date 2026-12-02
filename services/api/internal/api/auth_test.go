package api

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"regexp"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/archive"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/board"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/dbtest"
	"github.com/lioilsources/megajob/services/api/internal/export"
	"github.com/lioilsources/megajob/services/api/internal/inbox"
	"github.com/lioilsources/megajob/services/api/internal/media"
	"github.com/lioilsources/megajob/services/api/internal/messages"
	"github.com/lioilsources/megajob/services/api/internal/network"
	"github.com/lioilsources/megajob/services/api/internal/outline"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/shifts"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// smsBox records outgoing SMS instead of sending them.
type smsBox struct {
	mu   sync.Mutex
	msgs []notify.Message
	fail bool
}

func (b *smsBox) Send(_ context.Context, m notify.Message) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.fail {
		return errors.New("gateway down")
	}
	b.msgs = append(b.msgs, m)
	return nil
}

var sixDigits = regexp.MustCompile(`\b[0-9]{6}\b`)

func (b *smsBox) lastCode(t *testing.T) string {
	t.Helper()
	b.mu.Lock()
	defer b.mu.Unlock()
	if len(b.msgs) == 0 {
		t.Fatal("no SMS sent")
	}
	return sixDigits.FindString(b.msgs[len(b.msgs)-1].Text)
}

func (b *smsBox) count() int {
	b.mu.Lock()
	defer b.mu.Unlock()
	return len(b.msgs)
}

type harness struct {
	t      *testing.T
	h      http.Handler
	now    time.Time
	sms    *smsBox
	auth   *auth.Service
	pool   *pgxpool.Pool
	craft  *craft.Service
	blob   *storage.Memory
	export *export.Service
	logs   *syncBuffer // everything the server logs (A4)
}

// syncBuffer collects log output from concurrent handlers.
type syncBuffer struct {
	mu  sync.Mutex
	buf bytes.Buffer
}

func (b *syncBuffer) Write(p []byte) (int, error) {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.buf.Write(p)
}

func (b *syncBuffer) String() string {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.buf.String()
}

func newHarness(t *testing.T) *harness {
	pool := dbtest.Pool(t)
	r, err := messages.NewRenderer()
	if err != nil {
		t.Fatal(err)
	}
	hs := &harness{t: t, now: time.Date(2026, 11, 2, 8, 0, 0, 0, time.UTC), sms: &smsBox{}, pool: pool, logs: &syncBuffer{}}
	svc := &auth.Service{Pool: pool, Sender: hs.sms, Renderer: r, Now: func() time.Time { return hs.now },
		NewCode: auth.NewCode, Cfg: auth.DefaultConfig}
	hs.auth = svc
	wsCfg := workspaces.DefaultConfig
	wsCfg.PublicURL = "https://app.megajob.test"
	ws := &workspaces.Service{Pool: pool, Sender: hs.sms, Renderer: r, Now: func() time.Time { return hs.now }, Cfg: wsCfg}
	ps := &projects.Service{Pool: pool, Now: func() time.Time { return hs.now }}
	hs.blob = storage.NewMemory("memory://test")
	hs.craft = &craft.Service{Pool: pool, Now: func() time.Time { return hs.now }, Blob: hs.blob}
	hs.export = &export.Service{Pool: pool, Blob: hs.blob, Now: func() time.Time { return hs.now }}
	hs.h = (&Server{Version: "test", Auth: svc, Workspaces: ws,
		Log:      slog.New(slog.NewJSONHandler(hs.logs, &slog.HandlerOptions{Level: slog.LevelDebug})),
		Network:  &network.Service{Pool: pool, Now: func() time.Time { return hs.now }},
		Projects: ps,
		Outline:  &outline.Service{Pool: pool, Now: func() time.Time { return hs.now }, Projects: ps},
		Shifts:   &shifts.Service{Pool: pool, Now: func() time.Time { return hs.now }},
		Craft:    hs.craft,
		Media:    &media.Service{Pool: pool, Blob: hs.blob, Now: func() time.Time { return hs.now }},
		Inbox:    &inbox.Service{Pool: pool, Now: func() time.Time { return hs.now }},
		Board:    &board.Service{Pool: pool, Now: func() time.Time { return hs.now }},
		Export:   hs.export,
		Archive:  &archive.Service{Pool: pool, Blob: hs.blob, Now: func() time.Time { return hs.now }}}).Handler()
	return hs
}

func (hs *harness) do(method, path, key, token string, body any) (int, map[string]any) {
	hs.t.Helper()
	var buf bytes.Buffer
	if body != nil {
		if err := json.NewEncoder(&buf).Encode(body); err != nil {
			hs.t.Fatal(err)
		}
	}
	req := httptest.NewRequest(method, path, &buf)
	req.Header.Set("Content-Type", "application/json")
	if key != "" {
		req.Header.Set("Idempotency-Key", "test-key-"+key)
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	var out map[string]any
	if rec.Body.Len() > 0 {
		if err := json.Unmarshal(rec.Body.Bytes(), &out); err != nil {
			hs.t.Fatalf("%s %s: %d %s", method, path, rec.Code, rec.Body)
		}
	}
	return rec.Code, out
}

func code(body map[string]any) any { return body["code"] }

// signIn runs the SMS sign-in for phone and returns the bearer token.
func (hs *harness) signIn(phone string) string {
	hs.t.Helper()
	hs.now = hs.now.Add(time.Minute) // past the resend gap of earlier codes
	if st, body := hs.do("POST", "/v1/auth/otp/request", "sign-in-"+phone+hs.now.String(), "", map[string]any{"phone": phone}); st != http.StatusAccepted {
		hs.t.Fatalf("sign-in request %s: %d %v", phone, st, body)
	}
	st, body := hs.do("POST", "/v1/auth/otp/verify", "verify-"+phone+hs.now.String(), "", map[string]any{"phone": phone, "code": hs.sms.lastCode(hs.t), "client": "mobile"})
	if st != http.StatusOK {
		hs.t.Fatalf("sign-in verify %s: %d %v", phone, st, body)
	}
	return body["token"].(string)
}

// lastText returns the text of the last SMS.
func (b *smsBox) lastText() string {
	b.mu.Lock()
	defer b.mu.Unlock()
	if len(b.msgs) == 0 {
		return ""
	}
	return b.msgs[len(b.msgs)-1].Text
}

// Acceptance (1.2): the user signs in with a phone and an SMS code and sees
// their roles; retries with the same Idempotency-Key are safe.
func TestPhoneSignInShowsRoles(t *testing.T) {
	hs := newHarness(t)
	const phone = "+420 777 123 456"

	st, body := hs.do("POST", "/v1/auth/otp/request", "", "", map[string]any{"phone": phone})
	if st != http.StatusBadRequest {
		t.Fatalf("missing key: %d %v", st, body)
	}
	st, body = hs.do("POST", "/v1/auth/otp/request", "req-key-1", "", map[string]any{"phone": phone, "locale": "uk"})
	if st != http.StatusAccepted || body["phone"] != "+420777123456" {
		t.Fatalf("request: %d %v", st, body)
	}
	// A retry with the same key answers the same and sends no second SMS.
	if st, _ = hs.do("POST", "/v1/auth/otp/request", "req-key-1", "", map[string]any{"phone": phone, "locale": "uk"}); st != http.StatusAccepted || hs.sms.count() != 1 {
		t.Fatalf("replay: %d, %d SMS", st, hs.sms.count())
	}
	if st, body = hs.do("POST", "/v1/auth/otp/request", "req-key-1", "", map[string]any{"phone": phone, "locale": "en"}); st != http.StatusUnprocessableEntity {
		t.Fatalf("key reused for another request: %d %v", st, body)
	}
	// A new code is refused until resend_after passes.
	if st, body = hs.do("POST", "/v1/auth/otp/request", "req-key-2", "", map[string]any{"phone": phone}); st != http.StatusTooManyRequests || code(body) != "resend_too_soon" {
		t.Fatalf("resend: %d %v", st, body)
	}
	smsCode := hs.sms.lastCode(t)

	wrong := "000000"
	if smsCode == wrong {
		wrong = "111111"
	}
	if st, body = hs.do("POST", "/v1/auth/otp/verify", "ver-key-0", "", map[string]any{"phone": phone, "code": wrong, "client": "mobile"}); st != http.StatusBadRequest || code(body) != "invalid_code" {
		t.Fatalf("wrong code: %d %v", st, body)
	}
	st, body = hs.do("POST", "/v1/auth/otp/verify", "ver-key-1", "", map[string]any{"phone": phone, "code": smsCode, "client": "mobile", "locale": "uk"})
	if st != http.StatusOK {
		t.Fatalf("verify: %d %v", st, body)
	}
	token := body["token"].(string)
	me := body["me"].(map[string]any)
	if me["phone"] != "+420777123456" || me["locale"] != "uk" || len(me["workspaces"].([]any)) != 0 || len(me["roles"].([]any)) != 0 {
		t.Fatalf("me after first sign-in: %v", me)
	}

	// The code is single use.
	if st, body = hs.do("POST", "/v1/auth/otp/verify", "ver-key-2", "", map[string]any{"phone": phone, "code": smsCode, "client": "mobile"}); st != http.StatusBadRequest || code(body) != "code_expired" {
		t.Fatalf("code reuse: %d %v", st, body)
	}
	// A retry of the successful verify re-issues the token; the old one stops working.
	st, body = hs.do("POST", "/v1/auth/otp/verify", "ver-key-1", "", map[string]any{"phone": phone, "code": smsCode, "client": "mobile", "locale": "uk"})
	if st != http.StatusOK || body["token"] == token {
		t.Fatalf("verify replay: %d %v", st, body)
	}
	if st, _ = hs.do("GET", "/v1/me", "", token, nil); st != http.StatusUnauthorized {
		t.Fatalf("old token after replay: %d", st)
	}
	token = body["token"].(string)

	// Roles: a global role and a workspace membership show up in /v1/me.
	pool := hs.pool
	ctx := context.Background()
	if _, err := pool.Exec(ctx, `
		WITH u AS (SELECT id FROM users WHERE phone = '+420777123456'),
		     r AS (INSERT INTO user_roles (user_id, role) SELECT id, 'admin' FROM u),
		     o AS (INSERT INTO organizations (name, owner_user_id) SELECT 'Studio Nový', id FROM u RETURNING id)
		INSERT INTO memberships (org_id, user_id, role) SELECT o.id, u.id, 'coordinator' FROM o, u`); err != nil {
		t.Fatal(err)
	}
	st, me = hs.do("GET", "/v1/me", "", token, nil)
	if st != http.StatusOK {
		t.Fatalf("me: %d %v", st, me)
	}
	ws := me["workspaces"].([]any)
	if roles := me["roles"].([]any); len(roles) != 1 || roles[0] != "admin" || len(ws) != 1 ||
		ws[0].(map[string]any)["role"] != "coordinator" || ws[0].(map[string]any)["name"] != "Studio Nový" {
		t.Fatalf("me with roles: %v", me)
	}
	if st, _ = hs.do("GET", "/v1/me", "", "", nil); st != http.StatusUnauthorized {
		t.Fatalf("anonymous me: %d", st)
	}

	// Sessions expire: an idle mobile session lapses after its sliding lifetime.
	hs.now = hs.now.Add(auth.DefaultConfig.MobileTTL + time.Minute)
	if st, _ = hs.do("GET", "/v1/me", "", token, nil); st != http.StatusUnauthorized {
		t.Fatalf("expired session: %d", st)
	}
}

func TestSignInLimits(t *testing.T) {
	hs := newHarness(t)
	const phone = "+420600111222"
	req := func(key string) (int, map[string]any) {
		return hs.do("POST", "/v1/auth/otp/request", key, "", map[string]any{"phone": phone})
	}
	// Wrong guesses are capped per code.
	if st, _ := req("limit-key-0"); st != http.StatusAccepted {
		t.Fatal(st)
	}
	good := hs.sms.lastCode(t)
	bad := "000000"
	if good == bad {
		bad = "111111"
	}
	for i := range auth.DefaultConfig.MaxAttempts {
		if st, body := hs.do("POST", "/v1/auth/otp/verify", "guess-key-"+string(rune('a'+i)), "", map[string]any{"phone": phone, "code": bad, "client": "web"}); st != http.StatusBadRequest {
			t.Fatalf("guess %d: %d %v", i, st, body)
		}
	}
	if st, body := hs.do("POST", "/v1/auth/otp/verify", "guess-key-last", "", map[string]any{"phone": phone, "code": good, "client": "web"}); st != http.StatusTooManyRequests || code(body) != "too_many_attempts" {
		t.Fatalf("after max attempts: %d %v", st, body)
	}
	// Codes per hour are capped.
	for i := 1; i < auth.DefaultConfig.MaxCodesPerHour; i++ {
		hs.now = hs.now.Add(auth.DefaultConfig.ResendAfter)
		if st, body := req("limit-key-" + string(rune('a'+i))); st != http.StatusAccepted {
			t.Fatalf("code %d: %d %v", i, st, body)
		}
	}
	hs.now = hs.now.Add(auth.DefaultConfig.ResendAfter)
	if st, body := req("limit-key-z"); st != http.StatusTooManyRequests || code(body) != "too_many_codes" {
		t.Fatalf("hourly cap: %d %v", st, body)
	}
	// A failing SMS gateway leaves no code behind.
	hs.now = hs.now.Add(time.Hour)
	hs.sms.fail = true
	if st, body := req("limit-key-fail"); st != http.StatusServiceUnavailable || code(body) != "sms_unavailable" {
		t.Fatalf("gateway down: %d %v", st, body)
	}
	hs.sms.fail = false
	if st, body := req("limit-key-fail"); st != http.StatusAccepted {
		t.Fatalf("retry after gateway recovered: %d %v", st, body)
	}
}

// list GETs path and returns the JSON array.
func (hs *harness) list(token, path string) []any {
	hs.t.Helper()
	req := httptest.NewRequest("GET", path, nil)
	req.Header.Set("Authorization", "Bearer "+token)
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	var out []any
	if rec.Code != http.StatusOK || json.Unmarshal(rec.Body.Bytes(), &out) != nil {
		hs.t.Fatalf("GET %s: %d %s", path, rec.Code, rec.Body)
	}
	return out
}

// asUser runs one query under row-level security as the user with phone.
func (hs *harness) asUser(phone, sql string, dest any) error {
	ctx := context.Background()
	var id uuid.UUID
	if err := hs.pool.QueryRow(ctx, "SELECT id FROM users WHERE phone = $1", phone).Scan(&id); err != nil {
		return err
	}
	return app.RLS.AsUser(ctx, hs.pool, id, func(tx pgx.Tx) error { return tx.QueryRow(ctx, sql).Scan(dest) })
}
