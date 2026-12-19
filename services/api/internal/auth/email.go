package auth

import (
	"errors"
	"regexp"
	"strings"
)

// ErrEmail means the input is not a usable e-mail address.
var ErrEmail = errors.New("invalid e-mail address")

// One @, something on both sides, a dot in the domain, no spaces. Whether
// the address exists is found out by sending to it.
var emailRe = regexp.MustCompile(`^[^@\s<>(),;:"\\]+@[^@\s<>(),;:"\\]+\.[^@\s<>(),;:"\\.]+$`)

// NormalizeEmail trims the address and puts it in lower case.
func NormalizeEmail(in string) (string, error) {
	s := strings.ToLower(strings.TrimSpace(in))
	if len(s) > 254 || !emailRe.MatchString(s) || strings.Contains(s, "..") {
		return "", ErrEmail
	}
	for _, r := range s {
		if r < 0x21 || r == 0x7f {
			return "", ErrEmail
		}
	}
	return s, nil
}

// EmailHint hides most of an address: jana.novakova@example.test becomes
// j***@example.test.
func EmailHint(email string) string {
	at := strings.LastIndex(email, "@")
	if at < 1 {
		return "***"
	}
	r := []rune(email[:at])
	return string(r[:1]) + "***" + email[at:]
}

// ParseEmails reads a comma separated list of e-mail addresses
// (SIGNUP_EMAILS) into a set of normalized addresses.
func ParseEmails(in string) (map[string]bool, error) {
	out := map[string]bool{}
	for _, part := range strings.Split(in, ",") {
		if strings.TrimSpace(part) == "" {
			continue
		}
		e, err := NormalizeEmail(part)
		if err != nil {
			// The address stays out of the error: it ends up in logs.
			return nil, errors.New("SIGNUP_EMAILS: an entry is not an e-mail address")
		}
		out[e] = true
	}
	return out, nil
}

// Address is where a sign-in code goes: a phone number or an e-mail.
type Address struct {
	Phone, Email string // exactly one is set, normalized
}

// ParseAddress takes what the client sent. Exactly one of the two must be
// given; the error names the problem code.
func ParseAddress(phone, email string) (Address, string) {
	phone, email = strings.TrimSpace(phone), strings.TrimSpace(email)
	switch {
	case (phone == "") == (email == ""):
		return Address{}, "phone_or_email"
	case email != "":
		e, err := NormalizeEmail(email)
		if err != nil {
			return Address{}, "invalid_email"
		}
		return Address{Email: e}, ""
	}
	p, err := NormalizePhone(phone)
	if err != nil {
		return Address{}, "invalid_phone"
	}
	return Address{Phone: p}, ""
}

// String is the normalized address itself.
func (a Address) String() string {
	if a.Email != "" {
		return a.Email
	}
	return a.Phone
}

// kind names the address for the audit, never the address itself.
func (a Address) kind() string {
	if a.Email != "" {
		return "email"
	}
	return "phone"
}
