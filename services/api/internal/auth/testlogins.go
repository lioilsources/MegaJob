package auth

import (
	"fmt"
	"regexp"
	"strings"
)

var sixDigits = regexp.MustCompile(`^[0-9]{6}$`)

// ParseTestLogins reads TEST_LOGINS: "address:code" pairs separated by
// commas, e.g. "petr.k7m2q9@example.com:246810". The address is an e-mail
// address on a reserved domain (ReservedEmail) or a phone number; both are
// normalized. Codes have 6 digits.
//
// A fixed code is a password. On a reserved domain it can never sit on a
// mailbox somebody owns, and no message for it can be delivered.
func ParseTestLogins(in string) (map[string]string, error) {
	out := map[string]string{}
	n := 0
	for _, pair := range strings.Split(in, ",") {
		pair = strings.TrimSpace(pair)
		if pair == "" {
			continue
		}
		n++
		// Errors name the position, not the pair: the code is a secret and
		// the error ends in the log.
		i := strings.LastIndex(pair, ":")
		if i < 0 {
			return nil, fmt.Errorf("test login %d: want address:code", n)
		}
		addr, code := strings.TrimSpace(pair[:i]), strings.TrimSpace(pair[i+1:])
		if strings.Contains(addr, "@") {
			e, err := NormalizeEmail(addr)
			if err != nil {
				return nil, fmt.Errorf("test login %d: %w", n, err)
			}
			if !ReservedEmail(e) {
				return nil, fmt.Errorf("test login %d: an e-mail address with a fixed code must be on a reserved domain (example.com, .test, .example, .invalid)", n)
			}
			addr = e
		} else {
			p, err := NormalizePhone(addr)
			if err != nil {
				return nil, fmt.Errorf("test login %d: %w", n, err)
			}
			addr = p
		}
		if !sixDigits.MatchString(code) {
			return nil, fmt.Errorf("test login %d: code must have 6 digits", n)
		}
		if _, twice := out[addr]; twice {
			return nil, fmt.Errorf("test login %d: the address repeats", n)
		}
		out[addr] = code
	}
	return out, nil
}

// reservedDomains never deliver mail and belong to nobody: RFC 2606 and
// RFC 6761 keep them for documentation and tests.
var reservedDomains = []string{"example.com", "example.net", "example.org", "example", "test", "invalid", "localhost"}

// ReservedEmail tells whether the address is on a reserved domain or under
// one.
func ReservedEmail(email string) bool {
	at := strings.LastIndex(email, "@")
	if at < 0 {
		return false
	}
	domain := strings.ToLower(strings.TrimSuffix(email[at+1:], "."))
	for _, r := range reservedDomains {
		if domain == r || strings.HasSuffix(domain, "."+r) {
			return true
		}
	}
	return false
}
