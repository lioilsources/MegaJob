package config

import (
	"bytes"
	"io"
	"log/slog"
	"strings"
	"testing"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

func TestMailConfig(t *testing.T) {
	t.Setenv("DATABASE_URL", "postgres://example.test/db")
	log := slog.New(slog.NewTextHandler(io.Discard, nil))

	// Nothing set: nothing is delivered.
	c, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	r := c.Sender(log).(notify.Router)
	if _, ok := r.Email.(notify.Log); !ok {
		t.Fatalf("e-mail without a relay goes to %T", r.Email)
	}
	if _, ok := r.SMS.(notify.Log); !ok {
		t.Fatalf("SMS without a relay go to %T", r.SMS)
	}

	// A relay with a user: TLS is required, SMS stay undelivered.
	t.Setenv("SMTP_ADDR", "smtp.example.test:587")
	t.Setenv("SMTP_USER", "megajob")
	t.Setenv("SMTP_PASSWORD", "not-a-real-password")
	t.Setenv("SMTP_FROM", "MegaJob <noreply@mail.example.test>")
	if c, err = Load(); err != nil || c.SMTPTLS != "starttls" {
		t.Fatalf("relay with a user: %v, tls %q", err, c.SMTPTLS)
	}
	r = c.Sender(log).(notify.Router)
	relay, ok := r.Email.(*notify.SMTP)
	if !ok || !relay.RequireTLS || relay.ImplicitTLS || relay.Auth == nil || relay.IDDomain != "mail.example.test" ||
		relay.Timeout == 0 || relay.Attempts != 2 {
		t.Fatalf("relay: %+v", r.Email)
	}
	if _, ok := r.SMS.(notify.Log); !ok {
		t.Fatalf("SMS go to %T", r.SMS)
	}

	// The start log tells whose name the messages carry, and nothing secret.
	var out bytes.Buffer
	c.Sender(slog.New(slog.NewTextHandler(&out, nil)))
	if line := out.String(); !strings.Contains(line, "from_name=MegaJob") || strings.Contains(line, "noreply@") ||
		strings.Contains(line, "not-a-real-password") {
		t.Fatalf("start log: %s", line)
	}
	for from, want := range map[string]string{"noreply@mail.example.test": "", `"Other Product" <noreply@mail.example.test>`: "Other Product", "": ""} {
		if got := senderName(from); got != want {
			t.Fatalf("senderName(%q) = %q, want %q", from, got, want)
		}
	}

	t.Setenv("SMTP_TLS", "implicit")
	if c, err = Load(); err != nil {
		t.Fatal(err)
	}
	if relay := c.Sender(log).(notify.Router).Email.(*notify.SMTP); !relay.ImplicitTLS || relay.RequireTLS {
		t.Fatalf("implicit TLS: %+v", relay)
	}

	// A password never travels in the clear.
	t.Setenv("SMTP_TLS", "none")
	if _, err = Load(); err == nil {
		t.Fatal("SMTP_TLS=none with a user was accepted")
	}
	t.Setenv("SMTP_TLS", "tls")
	if _, err = Load(); err == nil {
		t.Fatal("an unknown SMTP_TLS was accepted")
	}

	// Development: Mailpit without TLS shows SMS too.
	t.Setenv("SMTP_TLS", "")
	t.Setenv("SMTP_USER", "")
	t.Setenv("SMTP_FROM", "")
	t.Setenv("SMS_VIA_SMTP", "true")
	if c, err = Load(); err != nil || c.SMTPTLS != "none" {
		t.Fatalf("development relay: %v, tls %q", err, c.SMTPTLS)
	}
	r = c.Sender(log).(notify.Router)
	if relay := r.Email.(*notify.SMTP); relay.RequireTLS || relay.Auth != nil || relay.IDDomain != "localhost" {
		t.Fatalf("development relay: %+v", relay)
	}
	if _, ok := r.SMS.(notify.SMSViaEmail); !ok {
		t.Fatalf("SMS in development go to %T", r.SMS)
	}
}
