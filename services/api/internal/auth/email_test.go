package auth

import "testing"

func TestNormalizeEmail(t *testing.T) {
	for in, want := range map[string]string{
		"  Jana.Novakova@Example.TEST ": "jana.novakova@example.test",
		"a+b@example.test":              "a+b@example.test",
		"jana@example":                  "",
		"jana example@example.test":     "",
		"@example.test":                 "",
		"jana@@example.test":            "",
		"jana@example..test":            "",
		"Jana <jana@example.test>":      "",
		"jana@example.test\r\nBcc: x@y": "",
		"":                              "",
	} {
		got, err := NormalizeEmail(in)
		if got != want || (err != nil) != (want == "") {
			t.Errorf("NormalizeEmail(%q) = %q, %v; want %q", in, got, err, want)
		}
	}
	if got := EmailHint("jana.novakova@example.test"); got != "j***@example.test" {
		t.Errorf("EmailHint = %q", got)
	}
}

func TestParseAddress(t *testing.T) {
	for _, tc := range []struct{ phone, email, want, code string }{
		{"777 123 456", "", "+420777123456", ""},
		{"", "Jana@Example.test", "jana@example.test", ""},
		{"", "", "", "phone_or_email"},
		{"777123456", "jana@example.test", "", "phone_or_email"},
		{"12", "", "", "invalid_phone"},
		{"", "jana", "", "invalid_email"},
	} {
		a, code := ParseAddress(tc.phone, tc.email)
		if a.String() != tc.want || code != tc.code {
			t.Errorf("ParseAddress(%q, %q) = %q, %q; want %q, %q", tc.phone, tc.email, a.String(), code, tc.want, tc.code)
		}
	}
	set, err := ParseEmails(" A@example.test, ,b@example.test")
	if err != nil || len(set) != 2 || !set["a@example.test"] {
		t.Errorf("ParseEmails = %v, %v", set, err)
	}
	if _, err := ParseEmails("nobody"); err == nil {
		t.Error("ParseEmails took a bad address")
	}
}
