package auth

import "testing"

func TestNormalizePhone(t *testing.T) {
	for in, want := range map[string]string{
		"+420 777 123 456":   "+420777123456",
		"777123456":          "+420777123456",
		"00420-777-123-456":  "+420777123456",
		"+380 (67) 123 4567": "+380671234567",
	} {
		got, err := NormalizePhone(in)
		if err != nil || got != want {
			t.Errorf("NormalizePhone(%q) = %q, %v; want %q", in, got, err, want)
		}
	}
	for _, in := range []string{"", "12345", "+0123456789", "abc", "+4207771234567890123"} {
		if _, err := NormalizePhone(in); err == nil {
			t.Errorf("NormalizePhone(%q) accepted", in)
		}
	}
}

func TestCodeAndToken(t *testing.T) {
	c, err := NewCode()
	if err != nil || len(c) != 6 {
		t.Fatalf("code %q: %v", c, err)
	}
	a, _ := NewToken()
	b, _ := NewToken()
	if a == b || len(a) < 40 {
		t.Fatalf("tokens %q %q", a, b)
	}
	if string(codeHash("+420777123456", "123456")) == string(codeHash("+420777123457", "123456")) {
		t.Fatal("code hash ignores phone")
	}
}

func TestRendererHasAllLocales(t *testing.T) {
	r, err := NewRenderer()
	if err != nil {
		t.Fatal(err)
	}
	for _, l := range Locales {
		m, err := r.Render("sms", "+420777123456", l, "login_code", map[string]any{"Code": "123456", "Minutes": 5})
		if err != nil || len(m.Text) == 0 {
			t.Fatalf("%s: %v", l, err)
		}
	}
}
