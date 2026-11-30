package messages

import "testing"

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
