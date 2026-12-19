// Package messages holds the templates of SMS and e-mail messages (in
// sms/, keys of e-mails end with _email) and the labels of PDF documents
// (cs, uk, en).
package messages

import (
	"embed"
	"encoding/json"
	"fmt"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

//go:embed sms/*.json pdf/*.json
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

// PDFLabels returns the labels of PDF documents in a locale (default cs).
func PDFLabels(locale string) (map[string]string, error) {
	b, err := files.ReadFile("pdf/" + Locale(locale) + ".json")
	if err != nil {
		return nil, fmt.Errorf("pdf labels: %w", err)
	}
	var out map[string]string
	if err := json.Unmarshal(b, &out); err != nil {
		return nil, fmt.Errorf("pdf labels: %w", err)
	}
	return out, nil
}
