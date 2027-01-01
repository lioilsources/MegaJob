package main

import (
	"bytes"
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/demo"
)

// stack plays the server: an env file, an api that starts with it the way
// the real one does, a demo command and a database that counts sessions.
type stack struct {
	env      string
	copies   map[string]string
	running  string // TEST_LOGINS the api started with
	logs     string
	commands []string
	sqls     []string
	demos    int
	// old is an api from before e-mail test logins: it exits on them.
	old bool
}

func (s *stack) value() string {
	for _, l := range strings.Split(s.env, "\n") {
		if v, ok := strings.CutPrefix(l, "TEST_LOGINS="); ok {
			return v
		}
	}
	return ""
}

func (s *stack) run(_ context.Context, stdin []byte, command string) ([]byte, error) {
	s.commands = append(s.commands, command)
	switch {
	case command == "cat .env":
		return []byte(s.env), nil
	case strings.HasPrefix(command, "cp -p .env .env.bak-testlogins-") && strings.HasSuffix(command, "mv .env.testlogins.tmp .env"):
		name := strings.Fields(command)[3]
		s.copies[name] = s.env
		s.env = string(stdin)
		return nil, nil
	case strings.HasPrefix(command, "cp -p .env.bak-testlogins-"):
		name := strings.Fields(command)[2]
		s.env = s.copies[name]
		fallthrough
	case command == "docker compose up -d api worker":
		s.running, s.logs = s.value(), ""
		logins, err := auth.ParseTestLogins(s.running)
		if err != nil || (s.old && strings.Contains(s.running, "@")) {
			s.logs = `api-1  | {"level":"ERROR","msg":"exit"}` + "\n"
			return nil, nil
		}
		if len(logins) > 0 {
			s.logs += fmt.Sprintf(`api-1  | {"time":"t","level":"INFO","msg":"test logins enabled","count":%d}`+"\n", len(logins))
		}
		s.logs += `api-1  | {"time":"t","level":"INFO","msg":"api listening","addr":":8080"}` + "\n"
		return nil, nil
	case strings.HasPrefix(command, "docker compose logs "):
		return []byte(s.logs), nil
	case command == "docker compose run --rm -T api demo":
		s.demos++
		if got := demo.FirstLogins(s.running); len(got) != demo.People {
			return nil, errors.New("exit status 1: demo: TEST_LOGINS has too few logins")
		}
		return []byte("workspace: Koupelna Vinohrady (demo 1. 1.) (created)\n  craftsman    Petr Novák           p***@example.com\n"), nil
	case strings.HasPrefix(command, "docker compose exec -T db psql "):
		s.sqls = append(s.sqls, string(stdin))
		return []byte("3\n"), nil
	}
	return nil, fmt.Errorf("unexpected command: %s", command)
}

const envFile = "POSTGRES_PASSWORD=not-a-real-password\n# fixed codes\nTEST_LOGINS=\nSMTP_FROM=MegaJob <noreply@mail.example.test>\n"

func newTool(env string) (*tool, *stack, *bytes.Buffer) {
	s := &stack{env: env, copies: map[string]string{}}
	out := &bytes.Buffer{}
	now := time.Date(2027, 1, 1, 9, 0, 0, 0, time.UTC)
	// Every look at the clock is a second later: waiting ends without sleeping.
	return &tool{sh: s, out: out, rnd: rand.Reader, poll: time.Millisecond, patience: 20 * time.Second,
		now: func() time.Time { now = now.Add(time.Second); return now }}, s, out
}

// told fails when something the operator may paste elsewhere holds a code
// or an address.
func told(t *testing.T, text string, ls []login) {
	t.Helper()
	for _, l := range ls {
		if strings.Contains(text, l.code) || strings.Contains(text, l.addr) {
			t.Fatalf("the output tells a test login: %s", text)
		}
	}
}

// Acceptance: one command fills TEST_LOGINS with seven demo logins the api
// accepts, restarts it, runs the demo and prints no address and no code.
// The rest of the env file stays byte for byte.
func TestSet(t *testing.T) {
	tl, s, out := newTool(envFile)
	if err := tl.set(context.Background(), false); err != nil {
		t.Fatal(err)
	}
	ls, err := readLogins([]byte(s.env))
	if err != nil || len(ls) != demo.People {
		t.Fatalf("%d logins, %v", len(ls), err)
	}
	server, err := auth.ParseTestLogins(s.value())
	if err != nil || len(server) != demo.People {
		t.Fatalf("the api reads %d logins: %v", len(server), err)
	}
	seen := map[string]bool{}
	for i, l := range ls {
		if !auth.ReservedEmail(l.addr) || !strings.HasPrefix(l.addr, cast[i].local+".") || server[l.addr] != l.code || seen[l.addr] {
			t.Errorf("login %d: not a demo address on a reserved domain with its code", i+1)
		}
		seen[l.addr] = true
	}
	if got := demo.FirstLogins(s.value()); len(got) != demo.People || got[reviewer-1] != ls[reviewer-1].addr {
		t.Errorf("the demo would not cast them in this order")
	}
	if want := strings.Replace(envFile, "TEST_LOGINS=\n", "TEST_LOGINS="+s.value()+"\n", 1); s.env != want {
		t.Errorf("the env file changed elsewhere:\n%q", s.env)
	}
	if len(s.copies) != 1 || s.copies[".env.bak-testlogins-20270101T090001Z"] != envFile {
		t.Errorf("copies of the env file: %d", len(s.copies))
	}
	if s.running != s.value() || s.demos != 1 || len(s.sqls) != 0 {
		t.Errorf("api restarted with them: %v, demo runs: %d, sql: %d", s.running == s.value(), s.demos, len(s.sqls))
	}
	if !strings.Contains(out.String(), "TEST_LOGINS: 7 test logins (new)") || !strings.Contains(out.String(), "Koupelna Vinohrady") {
		t.Errorf("output: %s", out)
	}
	told(t, out.String()+strings.Join(s.commands, "\n"), ls)

	// Again: the same logins stay (the code is already in the review form),
	// nothing is written, the demo is refreshed.
	before := s.env
	out.Reset()
	if err := tl.set(context.Background(), false); err != nil {
		t.Fatal(err)
	}
	if s.env != before || len(s.copies) != 1 || s.demos != 2 || !strings.Contains(out.String(), "(unchanged)") {
		t.Errorf("second set: changed %v, copies %d, demos %d, %s", s.env != before, len(s.copies), s.demos, out)
	}
}

// Rotation keeps the people and replaces every code; off removes the
// logins. Both end the sessions signed in with the old codes.
func TestRotateAndOff(t *testing.T) {
	tl, s, out := newTool(envFile)
	ctx := context.Background()
	if err := tl.set(ctx, true); err == nil {
		t.Fatal("rotated nothing")
	}
	if err := tl.set(ctx, false); err != nil {
		t.Fatal(err)
	}
	old, _ := readLogins([]byte(s.env))
	out.Reset()
	if err := tl.set(ctx, true); err != nil {
		t.Fatal(err)
	}
	fresh, _ := readLogins([]byte(s.env))
	same := 0
	for i := range old {
		if fresh[i].addr != old[i].addr {
			t.Fatalf("rotation changed an address")
		}
		if fresh[i].code == old[i].code {
			same++
		}
	}
	if len(fresh) != len(old) || same > 1 || s.demos != 1 || len(s.sqls) != 1 || s.running != s.value() {
		t.Fatalf("rotation: %d logins, %d codes stayed, demos %d, sql %d", len(fresh), same, s.demos, len(s.sqls))
	}
	for _, l := range old {
		if !strings.Contains(s.sqls[0], l.addr) {
			t.Errorf("a session of a rotated login stays")
		}
	}
	if !strings.Contains(out.String(), "(new codes)") || !strings.Contains(out.String(), "sessions ended: 3") {
		t.Errorf("output: %s", out)
	}
	told(t, out.String(), append(old, fresh...))

	out.Reset()
	if err := tl.off(ctx); err != nil {
		t.Fatal(err)
	}
	if s.value() != "" || s.running != "" || len(s.sqls) != 2 || !strings.Contains(s.sqls[1], fresh[0].addr) ||
		!strings.Contains(out.String(), "off (7 logins removed); sessions ended: 3") {
		t.Fatalf("off: %q, sql %d, %s", s.value(), len(s.sqls), out)
	}
	if want := envFile; s.env != want {
		t.Errorf("off left the env file different from before set:\n%q", s.env)
	}
	told(t, out.String(), fresh)
	if err := tl.off(ctx); err != nil || len(s.copies) != 3 {
		t.Fatalf("second off: %v, %d copies", err, len(s.copies))
	}
}

// An api that does not start with the new logins (one from before e-mail
// test logins) gets its env file back and runs again.
func TestSetUndoesWhatTheAPIRefuses(t *testing.T) {
	tl, s, out := newTool(envFile)
	s.old = true
	err := tl.set(context.Background(), false)
	if err == nil || !strings.Contains(err.Error(), ".env is back as it was and the api runs again") {
		t.Fatalf("err: %v", err)
	}
	if s.env != envFile || s.running != "" || s.demos != 0 || !strings.Contains(s.logs, "api listening") {
		t.Fatalf("not undone: env changed %v, demos %d, logs %s", s.env != envFile, s.demos, s.logs)
	}
	if out.Len() != 0 {
		t.Errorf("output: %s", out)
	}
}

func TestEnvFile(t *testing.T) {
	ls := []login{{"petr.abc234@example.com", "000123"}, {"+447700900123", "654321"}}
	for name, c := range map[string]struct{ in, want string }{
		"replaces":      {"A=1\nTEST_LOGINS=x@example.com:111111\nB=2\n", "A=1\nTEST_LOGINS=petr.abc234@example.com:000123,+447700900123:654321\nB=2\n"},
		"appends":       {"A=1\n", "A=1\nTEST_LOGINS=petr.abc234@example.com:000123,+447700900123:654321\n"},
		"no newline":    {"A=1", "A=1\nTEST_LOGINS=petr.abc234@example.com:000123,+447700900123:654321\n"},
		"keeps comment": {"# TEST_LOGINS=old\nTEST_LOGINS=\n", "# TEST_LOGINS=old\nTEST_LOGINS=petr.abc234@example.com:000123,+447700900123:654321\n"},
	} {
		got, err := withLogins([]byte(c.in), ls)
		if err != nil || string(got) != c.want {
			t.Errorf("%s: %q, %v", name, got, err)
		}
		back, err := readLogins(got)
		if err != nil || len(back) != 2 || back[0] != ls[0] || back[1] != ls[1] {
			t.Errorf("%s: read back %v, %v", name, back, err)
		}
	}
	if _, err := withLogins([]byte("TEST_LOGINS=\nTEST_LOGINS=\n"), ls); err == nil {
		t.Error("two lines accepted")
	}
	if got, err := readLogins([]byte(`TEST_LOGINS="Petr@Example.com:123456, +420777000001:654321"` + "\n")); err != nil || len(got) != 2 || got[0].addr != "petr@example.com" {
		t.Errorf("quoted: %v, %v", got, err)
	}
	for _, bad := range []string{"TEST_LOGINS=petr@example.com", "TEST_LOGINS=petr@example.com:12345", "TEST_LOGINS=a'b@example.com:123456",
		"TEST_LOGINS=a@example.com:123456,a@example.com:654321", "TEST_LOGINS={x}@example.com:123456"} {
		_, err := readLogins([]byte(bad))
		if err == nil {
			t.Errorf("accepted %q", bad)
		} else if strings.Contains(err.Error(), "example.com") || strings.Contains(err.Error(), "12345") {
			t.Errorf("the error quotes the file: %v", err)
		}
	}
}

func TestStarted(t *testing.T) {
	listening := `api-1  | {"level":"INFO","msg":"api listening","addr":":8080"}`
	enabled := `api-1  | {"level":"INFO","msg":"test logins enabled","count":7}`
	for name, c := range map[string]struct {
		logs  string
		up    bool
		count string
	}{
		"not yet":        {enabled + "\n", false, ""},
		"with logins":    {enabled + "\n" + listening + "\n", true, "7"},
		"without":        {listening + "\n", true, "0"},
		"the last start": {enabled + "\n" + listening + "\nrequest\n" + listening + "\n", true, "0"},
	} {
		if up, n := started(c.logs); up != c.up || n != c.count {
			t.Errorf("%s: %v %q", name, up, n)
		}
	}
}

// A code is shown on a terminal only.
func TestShowNeedsATerminal(t *testing.T) {
	tl, s, _ := newTool(strings.Replace(envFile, "TEST_LOGINS=", "TEST_LOGINS=petr.abc234@example.com:135790", 1))
	f, err := os.CreateTemp(t.TempDir(), "out")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	if err := tl.show(context.Background(), 1, os.Stdin, f); err == nil || !strings.Contains(err.Error(), "terminal") {
		t.Fatalf("err: %v", err)
	}
	if b, _ := os.ReadFile(f.Name()); len(b) != 0 || len(s.commands) != 0 {
		t.Fatalf("wrote %q, ran %v", b, s.commands)
	}
}

func TestGenerate(t *testing.T) {
	a, err := generate(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	b, _ := generate(rand.Reader)
	for i := range a {
		if a[i].addr == b[i].addr || !addrRe.MatchString(a[i].addr) || !codeRe.MatchString(a[i].code) {
			t.Errorf("login %d: not random or not well formed", i+1)
		}
	}
	if _, err := generate(bytes.NewReader(nil)); err == nil {
		t.Error("generated without randomness")
	}
}

func TestArguments(t *testing.T) {
	for _, args := range [][]string{{}, {"set"}, {"-nas", "-oProxyCommand=x", "set"}, {"-nas", "nas", "-dir", "a b", "set"},
		{"-dir", "deploy; rm -rf x", "off"}, {"-nas", "nas", "show-all"}} {
		if err := run(context.Background(), args); err == nil {
			t.Errorf("accepted %v", args)
		}
	}
}
