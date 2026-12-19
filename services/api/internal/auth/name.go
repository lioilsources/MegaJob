package auth

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"unicode"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/lioilsources/ol1n_platform_kit/audit"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
)

// MaxNameLen is the longest name of a person, in characters.
const MaxNameLen = 100

// CleanName trims a person's name and folds runs of spaces. ok is false
// for a name that is too long or holds control characters; an empty name
// is ok and means "none".
func CleanName(in string) (name string, ok bool) {
	name = strings.Join(strings.Fields(in), " ")
	if len([]rune(name)) > MaxNameLen {
		return "", false
	}
	for _, r := range name {
		if unicode.IsControl(r) {
			return "", false
		}
	}
	return name, true
}

// ApplyName gives the user the name and lets what was named after them
// follow: their entry in crews, and a crew they lead that carries their
// old name or none. It runs as system code inside the caller's
// transaction; the caller audits.
func ApplyName(ctx context.Context, q *db.Queries, userID uuid.UUID, old, name string) error {
	if err := q.SetUserName(ctx, db.SetUserNameParams{Name: name, ID: userID}); err != nil {
		return fmt.Errorf("user name: %w", err)
	}
	if _, err := q.RenameCrewMember(ctx, db.RenameCrewMemberParams{Name: name, UserID: userID, Old: old}); err != nil {
		return fmt.Errorf("crew member name: %w", err)
	}
	if _, err := q.RenameCrew(ctx, db.RenameCrewParams{Name: name, UserID: userID, Old: old}); err != nil {
		return fmt.Errorf("crew name: %w", err)
	}
	return nil
}

// SetName changes the caller's own name (PATCH /v1/me). The audit says
// that the name changed and who did it, never the name itself.
func (s *Service) SetName(ctx context.Context, userID uuid.UUID, key, in string) error {
	name, ok := CleanName(in)
	if !ok || name == "" {
		return apperr.New(http.StatusBadRequest, "invalid_name")
	}
	scope := idem.UserScope(userID, "me.name")
	reqHash := Hash(name)
	return tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		var stored struct{}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &stored); err != nil || replay {
			return err
		}
		u, err := q.UserByID(ctx, userID)
		if err != nil {
			return fmt.Errorf("user: %w", err)
		}
		if u.Name != name {
			if err := ApplyName(ctx, q, userID, u.Name, name); err != nil {
				return err
			}
			if err := audit.Record(ctx, tx, audit.Event{Entity: "user", EntityID: audit.Ptr(userID), Action: "user.name",
				Diff: map[string]any{"by": "self"}, ActorID: audit.Ptr(userID)}); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
		}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusOK, stored, s.Now())
	})
}
