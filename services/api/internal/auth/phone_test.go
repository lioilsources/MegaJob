package auth

import (
	"strings"
	"testing"
)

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

func TestParseTestLogins(t *testing.T) {
	got, err := ParseTestLogins(" 777 000 001:246810, +380671234567:135790 ,")
	if err != nil || len(got) != 2 || got["+420777000001"] != "246810" || got["+380671234567"] != "135790" {
		t.Fatalf("got %v, %v", got, err)
	}
	if got, err := ParseTestLogins(""); err != nil || len(got) != 0 {
		t.Fatalf("empty: %v, %v", got, err)
	}
	for _, bad := range []string{"777000001", "777000001:12345", "abc:123456", "777000001:12a456"} {
		if _, err := ParseTestLogins(bad); err == nil {
			t.Errorf("accepted %q", bad)
		}
	}

	// An e-mail address with a fixed code: only where no mailbox can be.
	got, err = ParseTestLogins("Petr.K7m2q9@Example.com:246810, jana@demo.megajob.test:135790, +420777000001:111111")
	if err != nil || len(got) != 3 || got["petr.k7m2q9@example.com"] != "246810" || got["jana@demo.megajob.test"] != "135790" {
		t.Fatalf("e-mail: %v, %v", got, err)
	}
	for _, bad := range []string{"petr@gmail.com:246810", "petr@example.com.evil.org:246810", "petr@notexample.com:246810",
		"petr@example.com:12345", "petr@example.com", "a@example.com:111111,A@example.com:222222"} {
		_, err := ParseTestLogins(bad)
		if err == nil {
			t.Errorf("accepted %q", bad)
			continue
		}
		// The error ends in the start log: it names a position, never the
		// address or the code.
		if msg := err.Error(); strings.Contains(msg, "petr") || strings.Contains(msg, "246810") || strings.Contains(msg, "222222") {
			t.Errorf("error tells too much: %v", err)
		}
	}
	for addr, want := range map[string]bool{"a@example.com": true, "a@sub.example.org": true, "a@x.test": true, "a@x.invalid": true,
		"a@x.example": true, "a@example.com.": true, "a@gmail.com": false, "a@myexample.com": false, "a@example.com.cz": false,
		"a@test.cz": false, "+420777000001": false} {
		if got := ReservedEmail(addr); got != want {
			t.Errorf("ReservedEmail(%q) = %v, want %v", addr, got, want)
		}
	}
}
