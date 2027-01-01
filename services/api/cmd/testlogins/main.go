// Command testlogins manages TEST_LOGINS of a deployed stack from the
// operator's machine: the demo people who sign in with a fixed code, one of
// them the account of the app review (docs/deploy.md, Testovací přihlášení).
//
//	testlogins -nas <ssh host> set          seven demo logins with random codes, api restart, demo
//	testlogins -nas <ssh host> set -rotate  new codes for the same addresses, their sessions end
//	testlogins -nas <ssh host> show [-n 2]  one address and its code, on a terminal only
//	testlogins -nas <ssh host> off          no test logins, their sessions end
//
// Without -nas the stack is on this machine and -dir is its deploy directory.
//
// The codes are secrets: set, rotate and off never print an address or a
// code; show prints one login to a terminal and wipes it again.
package main

import (
	"bufio"
	"bytes"
	"context"
	"crypto/rand"
	"errors"
	"flag"
	"fmt"
	"io"
	"math/big"
	"os"
	"os/exec"
	"os/signal"
	"regexp"
	"strings"
	"time"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()
	if err := run(ctx, os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, "testlogins:", err)
		os.Exit(1)
	}
}

var (
	hostRe = regexp.MustCompile(`^[A-Za-z0-9_][A-Za-z0-9_.@-]*$`)
	dirRe  = regexp.MustCompile(`^[A-Za-z0-9_./-]+$`)
)

func run(ctx context.Context, args []string) error {
	fs := flag.NewFlagSet("testlogins", flag.ContinueOnError)
	nas := fs.String("nas", "", "ssh host of the server; empty: the stack is on this machine")
	dir := fs.String("dir", "", "deploy directory: on the server from the home directory (default deploy/megajob/deploy), locally a path")
	fs.Usage = func() {
		fmt.Fprintln(fs.Output(), "usage: testlogins [-nas <ssh host>] [-dir <deploy directory>] set [-rotate] | show [-n 2] | off")
		fs.PrintDefaults()
	}
	if err := fs.Parse(args); err != nil {
		return err
	}
	if fs.NArg() == 0 {
		fs.Usage()
		return errors.New("what to do: set, show or off")
	}
	switch {
	case *nas == "" && *dir == "":
		return errors.New("where: -nas <ssh host>, or -dir <deploy directory> for a stack on this machine")
	case *nas != "" && !hostRe.MatchString(*nas):
		return errors.New("-nas is not an ssh host name")
	case *nas != "" && *dir == "":
		*dir = "deploy/megajob/deploy"
	}
	if !dirRe.MatchString(*dir) {
		return errors.New("-dir may hold letters, digits and . _ / - only")
	}
	t := &tool{sh: shell{host: *nas, dir: *dir}, out: os.Stdout, rnd: rand.Reader, now: time.Now,
		poll: 2 * time.Second, patience: 2 * time.Minute}

	sub := flag.NewFlagSet(fs.Arg(0), flag.ContinueOnError)
	switch fs.Arg(0) {
	case "set":
		rotate := sub.Bool("rotate", false, "new codes for the addresses already there; their sessions end")
		if err := sub.Parse(fs.Args()[1:]); err != nil {
			return err
		}
		return t.set(ctx, *rotate)
	case "show":
		n := sub.Int("n", reviewer, "which login, counted from 1; 2 is the craftsman of the app review")
		if err := sub.Parse(fs.Args()[1:]); err != nil {
			return err
		}
		return t.show(ctx, *n, os.Stdin, os.Stdout)
	case "off":
		if err := sub.Parse(fs.Args()[1:]); err != nil {
			return err
		}
		return t.off(ctx)
	}
	return fmt.Errorf("unknown command %q: set, show or off", fs.Arg(0))
}

// runner executes a shell command in the deploy directory of the stack.
// stdin may be nil. Only stdout comes back.
type runner interface {
	run(ctx context.Context, stdin []byte, command string) ([]byte, error)
}

// shell runs commands over ssh, or locally when host is empty.
type shell struct{ host, dir string }

func (s shell) run(ctx context.Context, stdin []byte, command string) ([]byte, error) {
	script := "cd " + s.dir + " && " + command
	cmd := exec.CommandContext(ctx, "sh", "-c", script)
	if s.host != "" {
		cmd = exec.CommandContext(ctx, "ssh", "-o", "BatchMode=yes", s.host, script)
	}
	// Never the terminal: ssh would swallow what the operator types next.
	cmd.Stdin = bytes.NewReader(stdin)
	var out, problems bytes.Buffer
	cmd.Stdout, cmd.Stderr = &out, &problems
	if err := cmd.Run(); err != nil {
		return out.Bytes(), fmt.Errorf("%w: %s", err, lastLines(problems.String(), 4))
	}
	return out.Bytes(), nil
}

func lastLines(s string, n int) string {
	lines := strings.Split(strings.TrimSpace(s), "\n")
	if len(lines) > n {
		lines = lines[len(lines)-n:]
	}
	return strings.Join(lines, " | ")
}

// The cast of the demo (docs/demo.md), in the order of TEST_LOGINS.
var cast = []struct{ local, who string }{
	{"klara", "Klára Dvořáková, coordinator"},
	{"petr", "Petr Novák, craftsman: the account of the app review"},
	{"mykola", "Mykola Kovalenko, craftsman"},
	{"tomas", "Tomáš Marek, craftsman"},
	{"jiri", "Jiří Bureš, craftsman"},
	{"lenka", "Lenka Horáková, craftsman"},
	{"jana", "Jana Svobodová, customer"},
}

const (
	// reviewer is the login of the app review: the second, a craftsman.
	reviewer = 2
	// domain is reserved by RFC 2606: it has no mailboxes and belongs to
	// nobody, so a demo address can be nobody's real one.
	domain = "example.com"
	// alphabet of the random part of an address: no 0/o, 1/l/i to mistype.
	alphabet = "abcdefghjkmnpqrstuvwxyz23456789"
	key      = "TEST_LOGINS"
)

// login is one pair of TEST_LOGINS.
type login struct{ addr, code string }

var (
	addrRe = regexp.MustCompile(`^([a-z0-9._+-]+@[a-z0-9-]+(\.[a-z0-9-]+)+|\+[1-9][0-9]{7,14})$`)
	codeRe = regexp.MustCompile(`^[0-9]{6}$`)
)

// pick returns a uniformly random number below n.
func pick(rnd io.Reader, n int64) (int64, error) {
	v, err := rand.Int(rnd, big.NewInt(n))
	if err != nil {
		return 0, fmt.Errorf("random: %w", err)
	}
	return v.Int64(), nil
}

func newCode(rnd io.Reader) (string, error) {
	v, err := pick(rnd, 1_000_000)
	return fmt.Sprintf("%06d", v), err
}

// generate makes the logins of the demo cast: klara.<six random
// characters>@example.com and a random six-digit code each. The random
// part keeps the address from being guessed: a code can be tried only by
// somebody who knows it.
func generate(rnd io.Reader) ([]login, error) {
	out := make([]login, 0, len(cast))
	for _, c := range cast {
		var tail strings.Builder
		for range 6 {
			i, err := pick(rnd, int64(len(alphabet)))
			if err != nil {
				return nil, err
			}
			tail.WriteByte(alphabet[i])
		}
		code, err := newCode(rnd)
		if err != nil {
			return nil, err
		}
		out = append(out, login{c.local + "." + tail.String() + "@" + domain, code})
	}
	return out, nil
}

// keyLines finds the lines of env that set TEST_LOGINS.
func keyLines(lines []string) []int {
	var at []int
	for i, l := range lines {
		if strings.HasPrefix(strings.TrimLeft(l, " \t"), key+"=") {
			at = append(at, i)
		}
	}
	return at
}

// readLogins reads TEST_LOGINS of an env file. Errors never quote the file.
func readLogins(env []byte) ([]login, error) {
	lines := strings.Split(string(env), "\n")
	at := keyLines(lines)
	switch {
	case len(at) == 0:
		return nil, nil
	case len(at) > 1:
		return nil, fmt.Errorf(".env sets %s %d times: leave one line", key, len(at))
	}
	_, value, _ := strings.Cut(lines[at[0]], "=")
	value = strings.TrimSpace(value)
	for _, q := range []string{`"`, `'`} {
		if len(value) >= 2 && strings.HasPrefix(value, q) && strings.HasSuffix(value, q) {
			value = value[1 : len(value)-1]
		}
	}
	var out []login
	seen := map[string]bool{}
	for _, pair := range strings.Split(value, ",") {
		if pair = strings.TrimSpace(pair); pair == "" {
			continue
		}
		i := strings.LastIndex(pair, ":")
		if i < 0 {
			return nil, fmt.Errorf("%s in .env: login %d is not address:code", key, len(out)+1)
		}
		l := login{strings.ToLower(strings.TrimSpace(pair[:i])), strings.TrimSpace(pair[i+1:])}
		if !addrRe.MatchString(l.addr) || !codeRe.MatchString(l.code) || seen[l.addr] {
			return nil, fmt.Errorf("%s in .env: login %d is not an address with a six-digit code, or repeats", key, len(out)+1)
		}
		seen[l.addr] = true
		out = append(out, l)
	}
	return out, nil
}

// withLogins returns env with TEST_LOGINS set to ls; every other byte stays.
func withLogins(env []byte, ls []login) ([]byte, error) {
	pairs := make([]string, len(ls))
	for i, l := range ls {
		pairs[i] = l.addr + ":" + l.code
	}
	line := key + "=" + strings.Join(pairs, ",")
	lines := strings.Split(string(env), "\n")
	at := keyLines(lines)
	switch {
	case len(at) > 1:
		return nil, fmt.Errorf(".env sets %s %d times: leave one line", key, len(at))
	case len(at) == 1:
		lines[at[0]] = line
	case len(lines) > 0 && lines[len(lines)-1] == "":
		lines = append(lines[:len(lines)-1], line, "")
	default:
		lines = append(lines, line, "")
	}
	return []byte(strings.Join(lines, "\n")), nil
}

type tool struct {
	sh  runner
	out io.Writer
	rnd io.Reader
	now func() time.Time
	// poll and patience: how often and how long to wait for the api.
	poll, patience time.Duration
}

// current reads the env file of the stack and its test logins.
func (t *tool) current(ctx context.Context) ([]byte, []login, error) {
	env, err := t.sh.run(ctx, nil, "cat .env")
	if err != nil {
		return nil, nil, fmt.Errorf("read .env: %w", err)
	}
	cur, err := readLogins(env)
	return env, cur, err
}

// set makes sure the stack has the seven demo logins and the demo job.
func (t *tool) set(ctx context.Context, rotate bool) error {
	env, cur, err := t.current(ctx)
	if err != nil {
		return err
	}
	next, what := cur, "unchanged"
	switch {
	case rotate && len(cur) == 0:
		return fmt.Errorf("%s is empty: nothing to rotate, run set", key)
	case rotate:
		next, what = make([]login, len(cur)), "new codes"
		for i, l := range cur {
			if l.code, err = newCode(t.rnd); err != nil {
				return err
			}
			next[i] = l
		}
	case len(cur) == 0:
		if next, err = generate(t.rnd); err != nil {
			return err
		}
		what = "new"
	case len(cur) < len(cast):
		return fmt.Errorf("%s has %d logins, the demo needs %d: run off first, or complete it by hand", key, len(cur), len(cast))
	}
	backup := ""
	if what != "unchanged" {
		if backup, err = t.write(ctx, env, next); err != nil {
			return err
		}
	}
	if err := t.restart(ctx, len(next), backup); err != nil {
		return err
	}
	fmt.Fprintf(t.out, "%s: %d test logins (%s); api and worker run with them\n", key, len(next), what)
	if rotate {
		n, err := t.signOut(ctx, cur)
		if err != nil {
			return err
		}
		fmt.Fprintf(t.out, "sessions ended: %s\n", n)
		return nil
	}
	demo, err := t.sh.run(ctx, nil, "docker compose run --rm -T api demo")
	if err != nil {
		return fmt.Errorf("demo: %w", err)
	}
	// Names and hints of addresses only (cmd/demo).
	_, err = t.out.Write(demo)
	return err
}

// off removes the test logins and ends the sessions signed in with them.
func (t *tool) off(ctx context.Context) error {
	env, cur, err := t.current(ctx)
	if err != nil {
		return err
	}
	if len(cur) == 0 {
		fmt.Fprintf(t.out, "%s is empty already\n", key)
		return nil
	}
	backup, err := t.write(ctx, env, nil)
	if err != nil {
		return err
	}
	if err := t.restart(ctx, 0, backup); err != nil {
		return err
	}
	n, err := t.signOut(ctx, cur)
	if err != nil {
		return err
	}
	fmt.Fprintf(t.out, "%s: off (%d logins removed); sessions ended: %s\n", key, len(cur), n)
	return nil
}

// write replaces TEST_LOGINS in the env file of the stack and returns the
// name of the copy it made first. The file is swapped in one move and keeps
// its owner and mode.
func (t *tool) write(ctx context.Context, env []byte, ls []login) (string, error) {
	next, err := withLogins(env, ls)
	if err != nil {
		return "", err
	}
	backup := ".env.bak-testlogins-" + t.now().UTC().Format("20060102T150405Z")
	_, err = t.sh.run(ctx, next, "cp -p .env "+backup+" && cp -p .env .env.testlogins.tmp && cat > .env.testlogins.tmp && mv .env.testlogins.tmp .env")
	if err != nil {
		return "", fmt.Errorf("write .env: %w", err)
	}
	return backup, nil
}

// restart brings api and worker up with the env file and waits until the
// api listens with want test logins. If it does not, the env file goes back
// to the copy and the services start again with it.
func (t *tool) restart(ctx context.Context, want int, backup string) error {
	_, err := t.sh.run(ctx, nil, "docker compose up -d api worker")
	if err == nil {
		err = t.await(ctx, want)
	}
	if err == nil || backup == "" {
		return err
	}
	if _, undo := t.sh.run(ctx, nil, "cp -p "+backup+" .env && docker compose up -d api worker"); undo != nil {
		return fmt.Errorf("%w; putting %s back failed too: %v", err, backup, undo)
	}
	if undo := t.await(ctx, -1); undo != nil {
		return fmt.Errorf("%w; .env is back as it was (%s), but the api does not listen: %v", err, backup, undo)
	}
	return fmt.Errorf("%w; .env is back as it was and the api runs again (an older api does not know e-mail test logins: update the stack first)", err)
}

var countRe = regexp.MustCompile(`"msg":"test logins enabled","count":([0-9]+)`)

// started reads the api log: whether the last start got as far as
// listening, and how many test logins it reported.
func started(logs string) (listening bool, count string) {
	lines := strings.Split(logs, "\n")
	for i := len(lines) - 1; i >= 0; i-- {
		if !strings.Contains(lines[i], `"msg":"api listening"`) {
			continue
		}
		for j := i - 1; j >= 0 && !strings.Contains(lines[j], `"msg":"api listening"`); j-- {
			if m := countRe.FindStringSubmatch(lines[j]); m != nil {
				return true, m[1]
			}
		}
		return true, "0"
	}
	return false, ""
}

// await waits until the api listens with want test logins (any number when
// want is negative).
func (t *tool) await(ctx context.Context, want int) error {
	deadline := t.now().Add(t.patience)
	state := "the api does not listen"
	for {
		logs, err := t.sh.run(ctx, nil, "docker compose logs --no-color --tail 200 api")
		if up, n := started(string(logs)); err == nil && up {
			if want < 0 || n == fmt.Sprint(want) {
				return nil
			}
			state = fmt.Sprintf("the api runs with %s test logins, not %d", n, want)
		}
		if !t.now().Before(deadline) {
			return errors.New(state)
		}
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-time.After(t.poll):
		}
	}
}

// signOut ends the sessions of the users behind the logins: a code that no
// longer works must not leave a signed-in phone behind.
func (t *tool) signOut(ctx context.Context, ls []login) (string, error) {
	var emails, phones []string
	for _, l := range ls {
		// addrRe leaves nothing that could end the array literal.
		if strings.Contains(l.addr, "@") {
			emails = append(emails, l.addr)
		} else {
			phones = append(phones, l.addr)
		}
	}
	sql := fmt.Sprintf(`WITH ended AS (
  UPDATE sessions SET revoked_at = now()
  WHERE revoked_at IS NULL AND user_id IN (
    SELECT id FROM users WHERE email = ANY('{%s}'::text[]) OR phone = ANY('{%s}'::text[]))
  RETURNING 1)
SELECT count(*) FROM ended;
`, strings.Join(emails, ","), strings.Join(phones, ","))
	out, err := t.sh.run(ctx, []byte(sql), "docker compose exec -T db psql -U megajob -d megajob -v ON_ERROR_STOP=1 -qAt")
	if err != nil {
		return "", fmt.Errorf("end sessions: %w", err)
	}
	return strings.TrimSpace(string(out)), nil
}

func terminal(f *os.File) bool {
	fi, err := f.Stat()
	return err == nil && fi.Mode()&os.ModeCharDevice != 0
}

// show prints one login for the operator to copy into the review form and
// wipes it from the screen again. It refuses anything but a terminal: the
// code must not end in a file, a pipe or a transcript.
func (t *tool) show(ctx context.Context, n int, in, out *os.File) error {
	if !terminal(in) || !terminal(out) {
		return errors.New("show needs a terminal on both ends: the code must not end in a file, a pipe or a transcript")
	}
	_, cur, err := t.current(ctx)
	if err != nil {
		return err
	}
	if n < 1 || n > len(cur) {
		return fmt.Errorf("%s has %d logins, there is no login %d", key, len(cur), n)
	}
	who := ""
	if n <= len(cast) && strings.HasPrefix(cur[n-1].addr, cast[n-1].local+".") {
		who = " (" + cast[n-1].who + ")"
	}
	fmt.Fprintf(out, "Test login %d of %d%s\n  User Name: %s\n  Password:  %s\nEnter wipes these lines. Do not copy them anywhere but the review form.\n",
		n, len(cur), who, cur[n-1].addr, cur[n-1].code)
	typed := make(chan struct{})
	go func() {
		_, _ = bufio.NewReader(in).ReadString('\n')
		close(typed)
	}()
	up := 5 // four lines and the one Enter made
	select {
	case <-typed:
	case <-ctx.Done():
		up = 4
	}
	// Up to the first line, then clear to the end of the screen.
	fmt.Fprintf(out, "\r\x1b[%dA\x1b[J", up)
	return nil
}
