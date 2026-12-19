package auth

import (
	"strings"
	"testing"
)

func TestCleanName(t *testing.T) {
	for _, tc := range []struct {
		in, want string
		ok       bool
	}{
		{"  Petr   Novák ", "Petr Novák", true},
		{"", "", true},
		{" \t ", "", true},
		{"Олена Коваль", "Олена Коваль", true},
		{strings.Repeat("ž", MaxNameLen), strings.Repeat("ž", MaxNameLen), true},
		{strings.Repeat("ž", MaxNameLen+1), "", false},
		{"Petr\x00Novák", "", false},
	} {
		got, ok := CleanName(tc.in)
		if got != tc.want || ok != tc.ok {
			t.Errorf("CleanName(%q) = %q, %v; want %q, %v", tc.in, got, ok, tc.want, tc.ok)
		}
	}
}
