package network

import "testing"

func TestSlugAndFold(t *testing.T) {
	for in, want := range map[string]string{
		"Obkladač":              "obkladac",
		"  Montáž  kuchyní ":    "montaz-kuchyni",
		"Sádrokarton / SDK":     "sadrokarton-sdk",
		"Плиточник":             "",
		"Řezání betonu – jádro": "rezani-betonu-jadro",
	} {
		if got := slugBase(in); got != want {
			t.Errorf("slugBase(%q) = %q, want %q", in, got, want)
		}
	}
	if fold("ÚKLID  po Stavbě") != "uklid po stavbe" {
		t.Fatal(fold("ÚKLID  po Stavbě"))
	}
}
