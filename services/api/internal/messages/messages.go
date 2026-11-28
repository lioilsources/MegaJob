// Package messages holds the SMS templates (cs, uk, en).
package messages

import (
	"embed"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

//go:embed sms/*.json
var files embed.FS

// Locales are the supported user locales; the first is the default.
var Locales = []string{"cs", "uk", "en"}

// NewRenderer parses the templates of every locale.
func NewRenderer() (*notify.Renderer, error) {
	return notify.NewRenderer(notify.RendererConfig{FS: files, Dir: "sms", Locales: Locales})
}

// Locale returns l if supported, else the default.
func Locale(l string) string {
	for _, x := range Locales {
		if l == x {
			return l
		}
	}
	return Locales[0]
}
