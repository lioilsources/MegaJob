// Package apperr carries expected failures with an HTTP status and a stable
// machine-readable code (Problem.code in the contract).
package apperr

import "net/http"

// Error is an expected failure.
type Error struct {
	Status     int
	Code       string
	RetryAfter int // seconds, 0 if not applicable
}

func (e *Error) Error() string { return e.Code }

// New returns an Error.
func New(status int, code string) *Error { return &Error{Status: status, Code: code} }

// Common errors.
var (
	KeyReused = New(http.StatusUnprocessableEntity, "idempotency_key_reused")
	NotFound  = New(http.StatusNotFound, "not_found")
	Forbidden = New(http.StatusForbidden, "forbidden")
)
