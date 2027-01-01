package messages

import (
	"strings"
	"testing"

	"github.com/lioilsources/ol1n_platform_kit/notify"
)

func TestEveryLocaleRendersEveryMessage(t *testing.T) {
	r, err := NewRenderer()
	if err != nil {
		t.Fatal(err)
	}
	data := map[string]any{"Code": "123456", "Minutes": 5, "Workspace": "Studio", "Project": "Koupelna Dejvická", "Link": "https://example.test/i/x"}
	for _, l := range Locales {
		for _, key := range []string{"login_code", "invite", "invite_customer"} {
			m, err := r.Render("sms", "+420777123456", l, key, data)
			if err != nil || len(m.Text) == 0 || len(m.Text) > 320 {
				t.Fatalf("%s/%s: %q %v", l, key, m.Text, err)
			}
		}
	}
	if Locale("de") != "cs" || Locale("uk") != "uk" {
		t.Fatal("locale fallback")
	}
}

// The relay may be shared with another product and carry its sender name:
// the subject and the text say on their own that the message is MegaJob's.
func TestEveryEmailNamesMegaJob(t *testing.T) {
	r, err := NewRenderer()
	if err != nil {
		t.Fatal(err)
	}
	data := map[string]any{"Code": "123456", "Minutes": 5, "Workspace": "Studio", "Project": "Koupelna Dejvická", "Link": "https://example.test/i/x"}
	for _, l := range Locales {
		for _, key := range []string{"login_code_email", "invite_email", "invite_customer_email"} {
			m, err := r.Render(notify.Email, "anna@example.test", l, key, data)
			if err != nil {
				t.Fatalf("%s/%s: %v", l, key, err)
			}
			if !strings.Contains(m.Subject, "MegaJob") || !strings.Contains(m.Text, "MegaJob") {
				t.Errorf("%s/%s does not name MegaJob: %q / %q", l, key, m.Subject, m.Text)
			}
		}
	}
}

func TestEveryLocaleHasEveryPDFLabel(t *testing.T) {
	base, err := PDFLabels("cs")
	if err != nil {
		t.Fatal(err)
	}
	for _, l := range Locales {
		got, err := PDFLabels(l)
		if err != nil {
			t.Fatal(err)
		}
		if len(got) != len(base) {
			t.Errorf("%s has %d labels, cs %d", l, len(got), len(base))
		}
		for k := range base {
			if got[k] == "" {
				t.Errorf("%s lacks %s", l, k)
			}
		}
	}
}
