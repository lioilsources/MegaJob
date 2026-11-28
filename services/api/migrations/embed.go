// Package migrations embeds the goose SQL migrations into the binary.
package migrations

import "embed"

// FS holds the MegaJob migrations at its root.
//
//go:embed *.sql
var FS embed.FS
