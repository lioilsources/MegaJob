// Package outline is the outline of a job (osnova, increment 1.4c): an
// ordered tree of nodes that can be inserted, moved and delegated to a crew
// at any time, also in a running job (B3). The lead of a delegated crew
// manages everything below the delegated node and nothing else (B6); the
// project_nodes policies enforce the same in the database.
package outline

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

var (
	kinds    = map[string]bool{"layer": true, "package": true, "inspection": true, "delivery": true, "service": true, "approval": true, "gate": true, "wait": true}
	statuses = map[string]bool{"planned": true, "ready": true, "in_progress": true, "done": true, "cancelled": true}
)

// farPosition parks a moving node behind all siblings while gaps shift.
const farPosition = 1 << 30

// Service implements the outline.
type Service struct {
	Pool     *pgxpool.Pool
	Now      func() time.Time
	Projects *projects.Service // customer view
}

// Node is one node of the outline.
type Node struct {
	ID                  uuid.UUID
	ParentID            *uuid.UUID
	Kind, Title         string
	TradeTags           []string
	Position            int
	Status              string
	PlannedStart        *time.Time
	PlannedEnd          *time.Time
	DelegatedProviderID *uuid.UUID
	Editable            bool
}

func node(r db.GetNodeRow, editable bool) Node {
	return Node{ID: r.ID, ParentID: r.ParentID, Kind: r.Kind, Title: r.Title, TradeTags: r.TradeTags, Position: int(r.Position),
		Status: r.Status, PlannedStart: r.PlannedStart, PlannedEnd: r.PlannedEnd, DelegatedProviderID: r.DelegatedProviderID,
		Editable: editable}
}

// access is what the caller may do in one job's outline.
type access struct {
	manager  bool               // owner or coordinator: everything
	lead     bool               // crew lead: below delegated nodes
	writable map[uuid.UUID]bool // lead: nodes strictly below a delegated node
}

func (a access) canEdit(id uuid.UUID) bool { return a.manager || a.writable[id] }

// resolve finds the caller's access. Workspace members must see the job; a
// crew lead must have a node of the job delegated. Anybody else gets 404.
func resolve(ctx context.Context, q *db.Queries, orgID, projectID uuid.UUID) (access, error) {
	r, err := workspaces.MemberRole(ctx, q, orgID)
	switch {
	case err == nil:
		if _, err := q.GetProject(ctx, db.GetProjectParams{OrgID: orgID, ID: projectID}); errors.Is(err, pgx.ErrNoRows) {
			return access{}, apperr.NotFound
		} else if err != nil {
			return access{}, fmt.Errorf("project: %w", err)
		}
		return access{manager: r.Role == "owner" || r.Role == "coordinator"}, nil
	case !errors.Is(err, apperr.NotFound):
		return access{}, err
	}
	lead, err := q.LeadsInProject(ctx, db.LeadsInProjectParams{ProjectID: projectID, OrgID: orgID})
	if err != nil {
		return access{}, fmt.Errorf("lead: %w", err)
	}
	if !lead {
		return access{}, apperr.NotFound
	}
	ids, err := q.WritableByLead(ctx, projectID)
	if err != nil {
		return access{}, fmt.Errorf("writable: %w", err)
	}
	a := access{lead: true, writable: make(map[uuid.UUID]bool, len(ids))}
	for _, id := range ids {
		a.writable[id] = true
	}
	return a, nil
}

// write runs fn for a caller who may change the outline, serialised per job
// so positions stay dense.
func (s *Service) write(ctx context.Context, userID, orgID, projectID uuid.UUID, fn func(q *db.Queries, tx pgx.Tx, a access) error) error {
	return app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, "outline:"+projectID.String()); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		a, err := resolve(ctx, q, orgID, projectID)
		if err != nil {
			return err
		}
		if !a.manager && !a.lead {
			return apperr.Forbidden
		}
		return fn(q, tx, a)
	})
}

func getNode(ctx context.Context, q *db.Queries, projectID, id uuid.UUID) (db.GetNodeRow, error) {
	r, err := q.GetNode(ctx, db.GetNodeParams{ProjectID: projectID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return r, apperr.NotFound
	} else if err != nil {
		return r, fmt.Errorf("node: %w", err)
	}
	return r, nil
}

// List returns the outline the caller may see: all of it for members, the
// delegated parts for a crew lead.
func (s *Service) List(ctx context.Context, userID, orgID, projectID uuid.UUID) ([]Node, error) {
	var out []Node
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		a, err := resolve(ctx, q, orgID, projectID)
		if err != nil {
			return err
		}
		rows, err := q.ListNodes(ctx, projectID)
		for _, r := range rows {
			out = append(out, node(db.GetNodeRow(r), a.canEdit(r.ID)))
		}
		return err
	})
	return out, err
}

// Input is a new node.
type Input struct {
	ParentID                 *uuid.UUID
	Kind, Title              string
	Position                 *int
	TradeTags                []string
	PlannedStart, PlannedEnd *time.Time
}

type record struct {
	ID uuid.UUID `json:"id"`
}

func cleanTitle(t string) (string, error) {
	t = strings.Join(strings.Fields(t), " ")
	if t == "" || len([]rune(t)) > 200 {
		return "", apperr.New(http.StatusBadRequest, "invalid_title")
	}
	return t, nil
}

func checkDates(from, to *time.Time) error {
	if from != nil && to != nil && to.Before(*from) {
		return apperr.New(http.StatusBadRequest, "invalid_dates")
	}
	return nil
}

func checkTags(ctx context.Context, q *db.Queries, orgID uuid.UUID, tags []string) ([]string, error) {
	if tags == nil {
		return []string{}, nil
	}
	seen := map[string]bool{}
	out := make([]string, 0, len(tags))
	for _, t := range tags {
		if !seen[t] {
			seen[t] = true
			out = append(out, t)
		}
	}
	found, err := q.VisibleTradeTagsIn(ctx, db.VisibleTradeTagsInParams{Slugs: out, OrgID: &orgID})
	if err != nil {
		return nil, fmt.Errorf("tags: %w", err)
	}
	if len(found) != len(out) {
		return nil, apperr.New(http.StatusBadRequest, "unknown_trade_tag")
	}
	return out, nil
}

// parentAllowed checks the caller may put children under parent. A lead may
// do so under the delegated node itself and anywhere below it.
func parentAllowed(ctx context.Context, q *db.Queries, a access, projectID uuid.UUID, parent *uuid.UUID) error {
	if parent == nil {
		if a.manager {
			return nil
		}
		return apperr.New(http.StatusForbidden, "outside_delegation")
	}
	if _, err := getNode(ctx, q, projectID, *parent); errors.Is(err, apperr.NotFound) {
		if a.manager {
			return apperr.New(http.StatusBadRequest, "unknown_parent")
		}
		return apperr.New(http.StatusForbidden, "outside_delegation")
	} else if err != nil {
		return err
	}
	return nil
}

func sameID(a, b *uuid.UUID) bool {
	return (a == nil && b == nil) || (a != nil && b != nil && *a == *b)
}

func clamp(p *int, n int) int {
	if p == nil || *p > n {
		return n
	}
	if *p < 0 {
		return 0
	}
	return *p
}

func day(t *time.Time) any {
	if t == nil {
		return nil
	}
	return t.Format(time.DateOnly)
}

func audited(ctx context.Context, tx pgx.Tx, orgID, nodeID uuid.UUID, action string, diff map[string]any) error {
	if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "project_node", EntityID: &nodeID,
		Action: action, Diff: diff}); err != nil {
		return fmt.Errorf("audit: %w", err)
	}
	return nil
}

// Create inserts a node at a position among its siblings; later siblings
// move one down.
func (s *Service) Create(ctx context.Context, userID, orgID, projectID uuid.UUID, key string, in Input) (Node, error) {
	if !kinds[in.Kind] {
		return Node{}, apperr.New(http.StatusBadRequest, "invalid_kind")
	}
	title, err := cleanTitle(in.Title)
	if err != nil {
		return Node{}, err
	}
	if err := checkDates(in.PlannedStart, in.PlannedEnd); err != nil {
		return Node{}, err
	}
	scope := idem.UserScope(userID, "node.create:"+projectID.String())
	reqPos := -1 // append
	if in.Position != nil {
		reqPos = *in.Position
	}
	reqHash := auth.Hash(fmt.Sprintf("%v|%s|%s|%d|%v|%v|%v", in.ParentID, in.Kind, title, reqPos, in.TradeTags,
		day(in.PlannedStart), day(in.PlannedEnd)))
	var out Node
	err = s.write(ctx, userID, orgID, projectID, func(q *db.Queries, tx pgx.Tx, a access) error {
		var rec record
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec); err != nil {
			return err
		} else if replay {
			r, err := getNode(ctx, q, projectID, rec.ID)
			out = node(r, true)
			return err
		}
		if err := parentAllowed(ctx, q, a, projectID, in.ParentID); err != nil {
			return err
		}
		tags, err := checkTags(ctx, q, orgID, in.TradeTags)
		if err != nil {
			return err
		}
		n, err := q.CountChildren(ctx, db.CountChildrenParams{ProjectID: projectID, ParentID: in.ParentID})
		if err != nil {
			return fmt.Errorf("count: %w", err)
		}
		pos := clamp(in.Position, int(n))
		if err := q.ShiftSiblings(ctx, db.ShiftSiblingsParams{Delta: 1, ProjectID: projectID, ParentID: in.ParentID,
			FromPosition: int32(pos)}); err != nil {
			return fmt.Errorf("shift: %w", err)
		}
		id, err := uuid.NewV7()
		if err != nil {
			return fmt.Errorf("id: %w", err)
		}
		if err := q.InsertNode(ctx, db.InsertNodeParams{ID: id, OrgID: orgID, ProjectID: projectID, ParentID: in.ParentID,
			Kind: in.Kind, Title: title, TradeTags: tags, Position: int32(pos), PlannedStart: in.PlannedStart,
			PlannedEnd: in.PlannedEnd}); err != nil {
			return fmt.Errorf("insert node: %w", err)
		}
		if err := audited(ctx, tx, orgID, id, "node.create", map[string]any{"project_id": projectID, "parent_id": in.ParentID,
			"kind": in.Kind, "title": title, "position": pos}); err != nil {
			return err
		}
		r, err := getNode(ctx, q, projectID, id)
		if err != nil {
			return err
		}
		out = node(r, true)
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, record{ID: id}, s.Now())
	})
	return out, err
}

// Patch changes a node; nil fields stay.
type Patch struct {
	Kind, Title, Status      *string
	TradeTags                []string // nil keeps
	PlannedStart, PlannedEnd *time.Time
	ClearDates               bool
	DelegatedProviderID      *uuid.UUID
	ClearDelegation          bool
}

// Update changes a node and audits what changed. Only owners and
// coordinators delegate.
func (s *Service) Update(ctx context.Context, userID, orgID, projectID, nodeID uuid.UUID, p Patch) (Node, error) {
	var out Node
	err := s.write(ctx, userID, orgID, projectID, func(q *db.Queries, tx pgx.Tx, a access) error {
		cur, err := getNode(ctx, q, projectID, nodeID)
		if err != nil {
			return err
		}
		if !a.canEdit(nodeID) {
			return apperr.New(http.StatusForbidden, "outside_delegation")
		}
		next := db.UpdateNodeParams{ProjectID: projectID, ID: nodeID, Kind: cur.Kind, Title: cur.Title, TradeTags: cur.TradeTags,
			Status: cur.Status, PlannedStart: cur.PlannedStart, PlannedEnd: cur.PlannedEnd, DelegatedProviderID: cur.DelegatedProviderID}
		diff := map[string]any{}
		if p.Kind != nil && *p.Kind != cur.Kind {
			if !kinds[*p.Kind] {
				return apperr.New(http.StatusBadRequest, "invalid_kind")
			}
			next.Kind, diff["kind"] = *p.Kind, []any{cur.Kind, *p.Kind}
		}
		if p.Title != nil {
			t, err := cleanTitle(*p.Title)
			if err != nil {
				return err
			}
			if t != cur.Title {
				next.Title, diff["title"] = t, []any{cur.Title, t}
			}
		}
		if p.Status != nil && *p.Status != cur.Status {
			if !statuses[*p.Status] {
				return apperr.New(http.StatusBadRequest, "invalid_status")
			}
			next.Status, diff["status"] = *p.Status, []any{cur.Status, *p.Status}
		}
		if p.TradeTags != nil {
			tags, err := checkTags(ctx, q, orgID, p.TradeTags)
			if err != nil {
				return err
			}
			next.TradeTags, diff["trade_tags"] = tags, tags
		}
		if p.ClearDates {
			next.PlannedStart, next.PlannedEnd = nil, nil
		}
		if p.PlannedStart != nil {
			next.PlannedStart = p.PlannedStart
		}
		if p.PlannedEnd != nil {
			next.PlannedEnd = p.PlannedEnd
		}
		if err := checkDates(next.PlannedStart, next.PlannedEnd); err != nil {
			return err
		}
		if day(next.PlannedStart) != day(cur.PlannedStart) || day(next.PlannedEnd) != day(cur.PlannedEnd) {
			diff["planned"] = []any{[]any{day(cur.PlannedStart), day(cur.PlannedEnd)}, []any{day(next.PlannedStart), day(next.PlannedEnd)}}
		}
		if p.DelegatedProviderID != nil || p.ClearDelegation {
			if !a.manager {
				return apperr.New(http.StatusForbidden, "delegation_requires_coordinator")
			}
			next.DelegatedProviderID = nil
			if p.DelegatedProviderID != nil {
				ok, err := q.ActiveInNetwork(ctx, db.ActiveInNetworkParams{OrgID: orgID, ProviderID: *p.DelegatedProviderID})
				if err != nil {
					return fmt.Errorf("network: %w", err)
				}
				if !ok {
					return apperr.New(http.StatusBadRequest, "unknown_provider")
				}
				next.DelegatedProviderID = p.DelegatedProviderID
			}
			if !sameID(next.DelegatedProviderID, cur.DelegatedProviderID) {
				diff["delegated_provider_id"] = []any{cur.DelegatedProviderID, next.DelegatedProviderID}
			}
		}
		if len(diff) > 0 {
			if err := q.UpdateNode(ctx, next); err != nil {
				return fmt.Errorf("update node: %w", err)
			}
			action := "node.update"
			if _, ok := diff["delegated_provider_id"]; ok && len(diff) == 1 {
				action = "node.delegate"
			}
			if err := audited(ctx, tx, orgID, nodeID, action, diff); err != nil {
				return err
			}
		}
		r, err := getNode(ctx, q, projectID, nodeID)
		out = node(r, true)
		return err
	})
	return out, err
}

// Move puts a node under another parent (nil: top level) at a position.
// Siblings on both sides stay densely numbered; moving into the node's own
// subtree is refused. Repeating a move changes nothing.
func (s *Service) Move(ctx context.Context, userID, orgID, projectID, nodeID uuid.UUID, parent *uuid.UUID, position int) (Node, error) {
	var out Node
	err := s.write(ctx, userID, orgID, projectID, func(q *db.Queries, tx pgx.Tx, a access) error {
		cur, err := getNode(ctx, q, projectID, nodeID)
		if err != nil {
			return err
		}
		if !a.canEdit(nodeID) {
			return apperr.New(http.StatusForbidden, "outside_delegation")
		}
		if err := parentAllowed(ctx, q, a, projectID, parent); err != nil {
			return err
		}
		if parent != nil {
			sub, err := q.SubtreeIDs(ctx, db.SubtreeIDsParams{ProjectID: projectID, ID: nodeID})
			if err != nil {
				return fmt.Errorf("subtree: %w", err)
			}
			for _, id := range sub {
				if id == *parent {
					return apperr.New(http.StatusBadRequest, "invalid_move")
				}
			}
		}
		same := sameID(parent, cur.ParentID)
		n, err := q.CountChildren(ctx, db.CountChildrenParams{ProjectID: projectID, ParentID: parent})
		if err != nil {
			return fmt.Errorf("count: %w", err)
		}
		if same {
			n-- // the node itself
		}
		pos := clamp(&position, int(n))
		if same && pos == int(cur.Position) {
			out = node(cur, true)
			return nil
		}
		// Park the node, close its old gap, open the new one, place it.
		steps := []func() error{
			func() error {
				return q.MoveNode(ctx, db.MoveNodeParams{ProjectID: projectID, ID: nodeID, ParentID: cur.ParentID, Position: farPosition})
			},
			func() error {
				return q.ShiftSiblings(ctx, db.ShiftSiblingsParams{Delta: -1, ProjectID: projectID, ParentID: cur.ParentID,
					FromPosition: cur.Position + 1})
			},
			func() error {
				return q.ShiftSiblings(ctx, db.ShiftSiblingsParams{Delta: 1, ProjectID: projectID, ParentID: parent,
					FromPosition: int32(pos)})
			},
			func() error {
				return q.MoveNode(ctx, db.MoveNodeParams{ProjectID: projectID, ID: nodeID, ParentID: parent, Position: int32(pos)})
			},
		}
		for _, step := range steps {
			if err := step(); err != nil {
				return fmt.Errorf("move: %w", err)
			}
		}
		if err := audited(ctx, tx, orgID, nodeID, "node.move", map[string]any{
			"from": map[string]any{"parent_id": cur.ParentID, "position": cur.Position},
			"to":   map[string]any{"parent_id": parent, "position": pos}}); err != nil {
			return err
		}
		r, err := getNode(ctx, q, projectID, nodeID)
		out = node(r, true)
		return err
	})
	return out, err
}

// Delete removes a node with its subtree; later siblings move one up. A
// subtree with live shifts stays: cancel or move the shifts first.
// Deleting a missing node succeeds, so retries are harmless.
func (s *Service) Delete(ctx context.Context, userID, orgID, projectID, nodeID uuid.UUID) error {
	return s.write(ctx, userID, orgID, projectID, func(q *db.Queries, tx pgx.Tx, a access) error {
		cur, err := getNode(ctx, q, projectID, nodeID)
		if errors.Is(err, apperr.NotFound) {
			return nil
		} else if err != nil {
			return err
		}
		if !a.canEdit(nodeID) {
			return apperr.New(http.StatusForbidden, "outside_delegation")
		}
		live, err := q.LiveShiftsUnder(ctx, nodeID)
		if err != nil {
			return fmt.Errorf("live shifts: %w", err)
		}
		if live > 0 {
			return apperr.New(http.StatusConflict, "node_has_shifts")
		}
		sub, err := q.SubtreeIDs(ctx, db.SubtreeIDsParams{ProjectID: projectID, ID: nodeID})
		if err != nil {
			return fmt.Errorf("subtree: %w", err)
		}
		if err := q.DeleteNode(ctx, db.DeleteNodeParams{ProjectID: projectID, ID: nodeID}); err != nil {
			return fmt.Errorf("delete node: %w", err)
		}
		if err := q.ShiftSiblings(ctx, db.ShiftSiblingsParams{Delta: -1, ProjectID: projectID, ParentID: cur.ParentID,
			FromPosition: cur.Position + 1}); err != nil {
			return fmt.Errorf("shift: %w", err)
		}
		return audited(ctx, tx, orgID, nodeID, "node.delete", map[string]any{"parent_id": cur.ParentID, "kind": cur.Kind,
			"title": cur.Title, "position": cur.Position, "nodes": len(sub)})
	})
}

// Outline returns the outline of a job the caller follows as a customer
// contact (C4).
func (s *Service) Outline(ctx context.Context, userID, projectID uuid.UUID) ([]Node, error) {
	if _, err := s.Projects.MineOne(ctx, userID, projectID); err != nil {
		return nil, err
	}
	var out []Node
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		rows, err := db.New(tx).ListNodes(ctx, projectID)
		for _, r := range rows {
			out = append(out, node(db.GetNodeRow(r), false))
		}
		return err
	})
	return out, err
}
