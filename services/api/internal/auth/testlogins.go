package auth

import (
	"fmt"
	"regexp"
	"strings"
)

var sixDigits = regexp.MustCompile(`^[0-9]{6}$`)

// ParseTestLogins reads TEST_LOGINS: "phone:code" pairs separated by commas,
// e.g. "+420777000001:246810". Phones are normalized; codes have 6 digits.
func ParseTestLogins(in string) (map[string]string, error) {
	out := map[string]string{}
	for _, pair := range strings.Split(in, ",") {
		pair = strings.TrimSpace(pair)
		if pair == "" {
			continue
		}
		phoneIn, code, ok := strings.Cut(pair, ":")
		if !ok {
			return nil, fmt.Errorf("test login %q: want phone:code", pair)
		}
		phone, err := NormalizePhone(phoneIn)
		if err != nil {
			return nil, fmt.Errorf("test login %q: %w", phoneIn, err)
		}
		code = strings.TrimSpace(code)
		if !sixDigits.MatchString(code) {
			return nil, fmt.Errorf("test login %s: code must have 6 digits", phone)
		}
		out[phone] = code
	}
	return out, nil
}
