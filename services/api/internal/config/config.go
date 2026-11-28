// Package config reads the process configuration from the environment.
package config

import (
	"errors"
	"os"
)

// Config is the process configuration.
type Config struct {
	DatabaseURL        string // login role of the api
	MigrateDatabaseURL string // schema owner; defaults to DatabaseURL
	HTTPAddr           string
	Version            string
	// SMTPAddr (host:port, e.g. Mailpit) receives SMS as e-mail until a real
	// SMS gateway is chosen; empty means SMS only go to the log.
	SMTPAddr string
	SMTPFrom string
	// PublicURL is the base of links sent by SMS (invitations).
	PublicURL string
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
