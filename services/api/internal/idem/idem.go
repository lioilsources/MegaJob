// Package idem stores answers to writes by Idempotency-Key (CLAUDE.md rule
// 4). Callers take XactLock(scope) first, so retries of one key serialise.
// Stored answers never hold secrets.
package idem

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
)

// UserScope is the scope of a signed-in user's operation. Row-level security
// lets megajob_app read and write only scopes of the current user.
func UserScope(userID uuid.UUID, op string) string { return "u:" + userID.String() + ":" + op }

// Replayed loads the stored answer for (scope, key) into out. A key reused
// with a different request is apperr.KeyReused.
func Replayed(ctx context.Context, q *db.Queries, scope, key string, reqHash []byte, out any) (bool, error) {
	prev, err := q.GetIdempotency(ctx, db.GetIdempotencyParams{Scope: scope, Key: key})
	if errors.Is(err, pgx.ErrNoRows) {
		return false, nil
	} else if err != nil {
		return false, fmt.Errorf("idempotency: %w", err)
	}
	if !bytes.Equal(prev.RequestHash, reqHash) {
		return false, apperr.KeyReused
	}
	if err := json.Unmarshal(prev.Response, out); err != nil {
		return false, fmt.Errorf("idempotency response: %w", err)
	}
	return true, nil
}

// Remember stores the answer v.
func Remember(ctx context.Context, q *db.Queries, scope, key string, reqHash []byte, status int, v any, now time.Time) error {
	b, err := json.Marshal(v)
	if err != nil {
		return err
	}
	if err := q.PutIdempotency(ctx, db.PutIdempotencyParams{Scope: scope, Key: key, RequestHash: reqHash,
		Status: int32(status), Response: b, CreatedAt: now}); err != nil {
		return fmt.Errorf("store idempotency: %w", err)
	}
	return nil
}
