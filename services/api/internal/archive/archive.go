// Package archive gives a workspace its history and all its data: the audit
// trail of who changed what and why (A12) and the export of everything in
// one ZIP (B7). The kit's audit_events table is outside sqlc's schema, so
// these queries are plain pgx; RLS limits them to the caller's workspace.
package archive

import (
	"archive/zip"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Service implements the archive.
type Service struct {
	Pool *pgxpool.Pool
	Blob storage.Blob
	Now  func() time.Time
}

// Event is one audit record.
type Event struct {
	ID         uuid.UUID
	OccurredAt time.Time
	ActorID    *uuid.UUID
	ActorName  string
	Entity     string
	EntityID   *uuid.UUID
	Action     string
	Diff       map[string]any
}

// auditLimit is the page size of the audit trail.
const auditLimit = 200

func managers(role string) bool { return role == "owner" || role == "coordinator" }

// Audit returns the workspace's audit trail, newest first, for its owners
// and coordinators; optionally of one entity and before a time.
func (s *Service) Audit(ctx context.Context, userID, orgID uuid.UUID, entityID *uuid.UUID, before *time.Time) ([]Event, error) {
	out := []Event{}
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		r, err := workspaces.MemberRole(ctx, db.New(tx), orgID)
		if err != nil {
			return err
		}
		if !managers(r.Role) {
			return apperr.New(http.StatusForbidden, "forbidden")
		}
		rows, err := tx.Query(ctx, `SELECT a.id, a.occurred_at, a.actor_id, coalesce(nullif(u.name, ''), u.phone, u.email, ''),
				a.entity, a.entity_id, a.action, a.diff
			FROM audit_events a LEFT JOIN users u ON u.id = a.actor_id
			WHERE a.org_id = $1 AND ($2::uuid IS NULL OR a.entity_id = $2)
			  AND ($3::timestamptz IS NULL OR a.occurred_at < $3)
			ORDER BY a.occurred_at DESC, a.id DESC LIMIT $4`, orgID, entityID, before, auditLimit)
		if err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		defer rows.Close()
		for rows.Next() {
			var e Event
			var diff []byte
			if err := rows.Scan(&e.ID, &e.OccurredAt, &e.ActorID, &e.ActorName, &e.Entity, &e.EntityID, &e.Action, &diff); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
			if err := json.Unmarshal(diff, &e.Diff); err != nil {
				return fmt.Errorf("audit diff: %w", err)
			}
			out = append(out, e)
		}
		return rows.Err()
	})
	return out, err
}

// tables is what the export holds: one JSON file each, rows of the
// workspace ($1). Invite tokens stay out.
var tables = []struct{ name, sql string }{
	{"workspace", `SELECT to_jsonb(o) FROM organizations o WHERE o.id = $1`},
	{"members", `SELECT jsonb_build_object('user_id', m.user_id, 'role', m.role, 'name', u.name, 'phone', u.phone, 'email', u.email)
		FROM memberships m JOIN users u ON u.id = m.user_id WHERE m.org_id = $1 ORDER BY m.user_id`},
	{"network", `SELECT to_jsonb(wp) FROM workspace_providers wp WHERE wp.org_id = $1 ORDER BY wp.provider_id`},
	{"invites", `SELECT to_jsonb(i) - 'token_hash' FROM invites i WHERE i.org_id = $1 ORDER BY i.created_at, i.id`},
	{"sites", `SELECT to_jsonb(t) FROM sites t WHERE t.org_id = $1 ORDER BY t.id`},
	{"projects", `SELECT to_jsonb(t) FROM projects t WHERE t.org_id = $1 ORDER BY t.id`},
	{"contacts", `SELECT to_jsonb(c) || jsonb_build_object('name', u.name, 'phone', u.phone, 'email', u.email)
		FROM project_contacts c JOIN projects p ON p.id = c.project_id JOIN users u ON u.id = c.user_id
		WHERE p.org_id = $1 ORDER BY c.project_id, c.user_id`},
	{"outline", `SELECT to_jsonb(t) FROM project_nodes t WHERE t.org_id = $1 ORDER BY t.project_id, t.id`},
	{"dependencies", `SELECT to_jsonb(d) FROM node_dependencies d JOIN project_nodes n ON n.id = d.node_id
		WHERE n.org_id = $1 ORDER BY d.node_id, d.depends_on_node_id`},
	{"shifts", `SELECT to_jsonb(t) FROM shifts t WHERE t.org_id = $1 ORDER BY t.planned_date, t.id`},
	{"presence", `SELECT to_jsonb(t) FROM presence_events t WHERE t.org_id = $1 ORDER BY t.captured_at, t.id`},
	{"diary", `SELECT to_jsonb(t) FROM diary_entries t WHERE t.org_id = $1 ORDER BY t.shift_id`},
	{"media", `SELECT to_jsonb(t) FROM media t WHERE t.org_id = $1 ORDER BY t.captured_at, t.id`},
	{"voice_notes", `SELECT to_jsonb(t) FROM voice_notes t WHERE t.org_id = $1 ORDER BY t.captured_at, t.id`},
	{"audit", `SELECT to_jsonb(t) FROM audit_events t WHERE t.org_id = $1 ORDER BY t.occurred_at, t.id`},
}

// Export is a workspace's data ready to be written as a ZIP.
type Export struct {
	JSON  map[string][]json.RawMessage
	files []file
	blob  storage.Blob
}

type file struct{ name, key string }

// Export collects everything of the workspace for its owner (B7).
func (s *Service) Export(ctx context.Context, userID, orgID uuid.UUID) (*Export, error) {
	out := &Export{JSON: map[string][]json.RawMessage{}, blob: s.Blob}
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		r, err := workspaces.MemberRole(ctx, db.New(tx), orgID)
		if err != nil {
			return err
		}
		if r.Role != "owner" {
			return apperr.New(http.StatusForbidden, "owner_only")
		}
		for _, t := range tables {
			rows, err := tx.Query(ctx, t.sql, orgID)
			if err != nil {
				return fmt.Errorf("export %s: %w", t.name, err)
			}
			list := []json.RawMessage{}
			for rows.Next() {
				var b []byte
				if err := rows.Scan(&b); err != nil {
					rows.Close()
					return fmt.Errorf("export %s: %w", t.name, err)
				}
				list = append(list, b)
			}
			rows.Close()
			if err := rows.Err(); err != nil {
				return fmt.Errorf("export %s: %w", t.name, err)
			}
			out.JSON[t.name] = list
		}
		for _, t := range []struct{ table, dir, ext string }{{"media", "photos", ".jpg"}, {"voice_notes", "voice", ".m4a"}} {
			rows, err := tx.Query(ctx, `SELECT id, storage_key FROM `+t.table+` WHERE org_id = $1 ORDER BY id`, orgID)
			if err != nil {
				return fmt.Errorf("export files: %w", err)
			}
			for rows.Next() {
				var id uuid.UUID
				var key string
				if err := rows.Scan(&id, &key); err != nil {
					rows.Close()
					return fmt.Errorf("export files: %w", err)
				}
				out.files = append(out.files, file{name: t.dir + "/" + id.String() + t.ext, key: key})
			}
			rows.Close()
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	return out, nil
}

// Write streams the ZIP: one JSON file per table, then the photos and the
// recordings. A missing object is listed in missing.json, not fatal.
func (e *Export) Write(ctx context.Context, w io.Writer) error {
	z := zip.NewWriter(w)
	for _, t := range tables {
		f, err := z.Create(t.name + ".json")
		if err != nil {
			return fmt.Errorf("zip: %w", err)
		}
		enc := json.NewEncoder(f)
		enc.SetIndent("", "  ")
		if err := enc.Encode(e.JSON[t.name]); err != nil {
			return fmt.Errorf("zip %s: %w", t.name, err)
		}
	}
	missing := []string{}
	for _, f := range e.files {
		b, err := e.blob.Get(ctx, f.key)
		if errors.Is(err, storage.ErrNotFound) {
			missing = append(missing, f.name)
			continue
		} else if err != nil {
			return fmt.Errorf("read %s: %w", f.name, err)
		}
		zf, err := z.CreateHeader(&zip.FileHeader{Name: f.name, Method: zip.Store})
		if err != nil {
			return fmt.Errorf("zip: %w", err)
		}
		if _, err := zf.Write(b); err != nil {
			return fmt.Errorf("zip %s: %w", f.name, err)
		}
	}
	if len(missing) > 0 {
		f, err := z.Create("missing.json")
		if err != nil {
			return fmt.Errorf("zip: %w", err)
		}
		if err := json.NewEncoder(f).Encode(missing); err != nil {
			return fmt.Errorf("zip: %w", err)
		}
	}
	return z.Close()
}
