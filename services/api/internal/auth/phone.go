// Package auth signs users in with a phone number and a one-time SMS code
// and resolves bearer session tokens (increment 1.2).
package auth

import (
	"errors"
	"regexp"
	"strings"
)

// ErrPhone means the input is not a usable phone number.
var ErrPhone = errors.New("invalid phone number")

var e164 = regexp.MustCompile(`^\+[1-9][0-9]{7,14}$`)

// NormalizePhone returns the number in E.164. Spaces, dashes, dots and
// brackets are ignored, a leading 00 becomes +, and a bare 9-digit number is
// taken as Czech (+420).
func NormalizePhone(in string) (string, error) {
	s := strings.Map(func(r rune) rune {
		switch r {
		case ' ', '-', '.', '(', ')', ' ':
			return -1
		}
		return r
	}, strings.TrimSpace(in))
	switch {
	case strings.HasPrefix(s, "00"):
		s = "+" + s[2:]
	case len(s) == 9 && !strings.HasPrefix(s, "+"):
		s = "+420" + s
	}
	if !e164.MatchString(s) {
		return "", ErrPhone
	}
	return s, nil
}
