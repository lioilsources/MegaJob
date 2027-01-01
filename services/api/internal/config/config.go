// Package config reads the process configuration from the environment.
package config

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net"
	"net/mail"
	"net/smtp"
	"os"
	"strings"
	"time"

	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/auth"
)

// Config is the process configuration.
type Config struct {
	DatabaseURL        string // login role of the api
	MigrateDatabaseURL string // schema owner; defaults to DatabaseURL
	HTTPAddr           string
	Version            string
	// SMTPAddr (host:port) is the relay of sign-in codes and invitations
	// sent by e-mail. Empty means nothing is delivered: the log names the
	// masked recipient and the template, never the text.
	SMTPAddr string
	SMTPFrom string
	// SMTPUser and SMTPPassword sign in to the relay (PLAIN, only over
	// TLS). SMTPTLS is "starttls" (required), "implicit" (SMTPS, port 465)
	// or "none" (Mailpit in development); empty means starttls when a user
	// is set, none otherwise.
	SMTPUser, SMTPPassword, SMTPTLS string
	// SMSViaSMTP sends SMS as e-mail to the relay (Mailpit in development
	// shows them). There is no SMS gateway: without it SMS are only logged.
	SMSViaSMTP bool
	// SignupEmails ("a@x,b@y") may sign in by e-mail without an invitation:
	// the first coordinators.
	SignupEmails string
	// PublicURL is the base of links sent by SMS (invitations).
	PublicURL string
	// S3 keeps the photos (SeaweedFS on the NAS, any S3 compatible store).
	// An empty S3Endpoint keeps them in memory: development only.
	S3Endpoint, S3AccessKey, S3SecretKey, S3Bucket, S3Region string
	S3UseSSL                                                 bool
	// Transcription of voice notes (OpenAI-compatible /audio/transcriptions,
	// e.g. the LLM gateway). An empty TranscribeURL leaves notes as sound.
	TranscribeURL, TranscribeKey, TranscribeModel, TranscribeLanguage string
	// TestLogins ("phone:code,…") sign testers in with a fixed code and no
	// SMS. The codes are secrets: they live only in .env.
	TestLogins string
}

// Load reads the configuration; DATABASE_URL is required.
func Load() (Config, error) {
	c := Config{
		DatabaseURL:        os.Getenv("DATABASE_URL"),
		MigrateDatabaseURL: os.Getenv("MIGRATE_DATABASE_URL"),
		HTTPAddr:           os.Getenv("HTTP_ADDR"),
		Version:            os.Getenv("VERSION"),
		SMTPAddr:           os.Getenv("SMTP_ADDR"),
		SMTPFrom:           os.Getenv("SMTP_FROM"),
		SMTPUser:           os.Getenv("SMTP_USER"),
		SMTPPassword:       os.Getenv("SMTP_PASSWORD"),
		SMTPTLS:            os.Getenv("SMTP_TLS"),
		SMSViaSMTP:         os.Getenv("SMS_VIA_SMTP") == "true",
		SignupEmails:       os.Getenv("SIGNUP_EMAILS"),
		PublicURL:          os.Getenv("PUBLIC_URL"),
		S3Endpoint:         os.Getenv("S3_ENDPOINT"),
		S3AccessKey:        os.Getenv("S3_ACCESS_KEY"),
		S3SecretKey:        os.Getenv("S3_SECRET_KEY"),
		S3Bucket:           os.Getenv("S3_BUCKET"),
		S3Region:           os.Getenv("S3_REGION"),
		S3UseSSL:           os.Getenv("S3_USE_SSL") == "true",
		TranscribeURL:      os.Getenv("TRANSCRIBE_URL"),
		TranscribeKey:      os.Getenv("TRANSCRIBE_KEY"),
		TranscribeModel:    os.Getenv("TRANSCRIBE_MODEL"),
		TranscribeLanguage: os.Getenv("TRANSCRIBE_LANGUAGE"),
		TestLogins:         os.Getenv("TEST_LOGINS"),
	}
	if c.TranscribeModel == "" {
		c.TranscribeModel = "whisper-1"
	}
	if c.S3Bucket == "" {
		c.S3Bucket = "megajob"
	}
	if c.DatabaseURL == "" {
		return c, errors.New("DATABASE_URL is required")
	}
	if c.MigrateDatabaseURL == "" {
		c.MigrateDatabaseURL = c.DatabaseURL
	}
	if c.HTTPAddr == "" {
		c.HTTPAddr = ":8080"
	}
	if c.PublicURL == "" {
		c.PublicURL = "http://localhost:5173"
	}
	if c.SMTPFrom == "" {
		c.SMTPFrom = "noreply@localhost"
	}
	if c.Version == "" {
		c.Version = "dev"
	}
	if c.SMTPTLS == "" {
		c.SMTPTLS = "none"
		if c.SMTPUser != "" {
			c.SMTPTLS = "starttls"
		}
	}
	switch c.SMTPTLS {
	case "starttls", "implicit":
	case "none":
		if c.SMTPUser != "" {
			return c, errors.New("SMTP_TLS=none with SMTP_USER: the password would travel unencrypted")
		}
	default:
		return c, errors.New("SMTP_TLS must be starttls, implicit or none")
	}
	return c, nil
}

// Sender delivers messages: e-mail through the SMTP relay, SMS nowhere
// (there is no gateway) unless development asks for them as e-mail. What
// is not delivered is logged without its text.
func (c Config) Sender(log *slog.Logger) notify.Sender {
	undelivered := notify.Log{L: log}
	r := notify.Router{Email: undelivered, SMS: undelivered}
	if c.SMTPAddr == "" {
		log.Warn("SMTP_ADDR is empty: sign-in codes and invitations by e-mail are not delivered")
		return r
	}
	relay := &notify.SMTP{Addr: c.SMTPAddr, From: c.SMTPFrom, IDDomain: mailDomain(c.SMTPFrom),
		RequireTLS: c.SMTPTLS == "starttls", ImplicitTLS: c.SMTPTLS == "implicit",
		// Sent inside the request: short and tried twice.
		Timeout: 5 * time.Second, Attempts: 2}
	if c.SMTPUser != "" {
		host, _, _ := net.SplitHostPort(c.SMTPAddr)
		relay.Auth = smtp.PlainAuth("", c.SMTPUser, c.SMTPPassword, host)
	}
	r.Email = relay
	if c.SMTPTLS != "none" {
		// A real relay: mail for test logins and demo people stays here.
		r.Email = unreserved{next: relay, log: log}
	}
	if c.SMSViaSMTP {
		r.SMS = notify.SMSViaEmail{Email: relay}
	}
	// The name is what a recipient reads as the author. A relay shared with
	// another product is copied with that product's name: the log shows it
	// (never the address).
	log.Info("e-mail relay configured", "tls", c.SMTPTLS, "auth", c.SMTPUser != "", "sms_as_email", c.SMSViaSMTP,
		"from_name", senderName(c.SMTPFrom))
	return r
}

// unreserved keeps messages for reserved domains (test logins, the people
// of the demo) away from the relay: nothing can be delivered there, and a
// bounce costs the sender's reputation.
type unreserved struct {
	next notify.Sender
	log  *slog.Logger
}

func (u unreserved) Send(ctx context.Context, m notify.Message) error {
	if auth.ReservedEmail(m.To) {
		u.log.Info("message for a reserved domain not sent", "template", m.Template)
		return nil
	}
	return u.next.Send(ctx, m)
}

// senderName is the display name of "Name <address>"; empty for a bare
// address.
func senderName(from string) string {
	if a, err := mail.ParseAddress(from); err == nil {
		return a.Name
	}
	return ""
}

// mailDomain is the domain of the sender, for Message-ID; empty for an
// address without one.
func mailDomain(from string) string {
	from = strings.Trim(from[strings.LastIndex(from, "<")+1:], "<> ")
	if i := strings.LastIndex(from, "@"); i >= 0 {
		return from[i+1:]
	}
	return ""
}

// Blob opens the object store of photos and voice notes; without
// S3_ENDPOINT it keeps them in memory (development only).
func (c Config) Blob(log *slog.Logger) (storage.Blob, error) {
	if c.S3Endpoint == "" {
		log.Warn("S3_ENDPOINT is empty: photos and voice notes are kept in memory and lost on restart")
		return storage.NewMemory("memory://megajob"), nil
	}
	b, err := storage.NewS3(storage.S3Config{Endpoint: c.S3Endpoint, AccessKey: c.S3AccessKey, SecretKey: c.S3SecretKey,
		Bucket: c.S3Bucket, Region: c.S3Region, UseSSL: c.S3UseSSL})
	if err != nil {
		return nil, fmt.Errorf("storage: %w", err)
	}
	return b, nil
}
