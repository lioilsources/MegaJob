// Package config reads the process configuration from the environment.
package config

import (
	"errors"
	"fmt"
	"log/slog"
	"os"

	"github.com/lioilsources/ol1n_platform_kit/storage"
)

// Config is the process configuration.
type Config struct {
	DatabaseURL        string // login role of the api
	MigrateDatabaseURL string // schema owner; defaults to DatabaseURL
	HTTPAddr           string
	Version            string
	// SMTPAddr (host:port, e.g. Mailpit) receives SMS as e-mail until a real
	// SMS gateway is chosen; empty means SMS are not delivered: the log
	// names the recipient and the template, never the text.
	SMTPAddr string
	SMTPFrom string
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
	return c, nil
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
