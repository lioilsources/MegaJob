// Package projects covers jobs (zakázky) and their customer contacts
// (increment 1.4b, C4). Contacts are invited through workspaces.CreateInvite
// with kind customer.
package projects

import (
	"context"
	"encoding/json"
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
	"github.com/lioilsources/megajob/services/api/internal/contacts"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Job statuses.
var statuses = map[string]bool{"planned": true, "active": true, "done": true, "cancelled": true}

// Service implements jobs and contacts.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
}

// Project is a job as the workspace sees it.
type Project struct {
	ID          uuid.UUID
	SiteID      uuid.UUID
	AddressText string
	Title       string
	Status      string
	StartsOn    *time.Time
	EndsOn      *time.Time
	Contacts    int
	CreatedAt   time.Time
}

func project(r db.GetProjectRow) Project {
	return Project{ID: r.ID, SiteID: r.SiteID, AddressText: r.AddressText, Title: r.Title, Status: r.Status,
		StartsOn: r.StartsOn, EndsOn: r.EndsOn, Contacts: int(r.Contacts), CreatedAt: r.CreatedAt}
}

func get(ctx context.Context, q *db.Queries, orgID, id uuid.UUID) (Project, error) {
	r, err := q.GetProject(ctx, db.GetProjectParams{OrgID: orgID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return Project{}, apperr.NotFound
	} else if err != nil {
		return Project{}, fmt.Errorf("project: %w", err)
	}
	return project(r), nil
}

// List returns the workspace's jobs, open ones first.
func (s *Service) List(ctx context.Context, userID, orgID uuid.UUID) ([]Project, error) {
	var out []Project
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		rows, err := q.ListProjects(ctx, orgID)
		for _, r := range rows {
			out = append(out, project(db.GetProjectRow(r)))
		}
		return err
	})
	return out, err
}

// Get returns one job of the workspace.
func (s *Service) Get(ctx context.Context, userID, orgID, id uuid.UUID) (Project, error) {
	var out Project
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		var err error
		out, err = get(ctx, q, orgID, id)
		return err
	})
	return out, err
}

// Input is a new job.
type Input struct {
	SiteID           uuid.UUID
	Title            string
	StartsOn, EndsOn *time.Time
}

type record struct {
	ID uuid.UUID `json:"id"`
}

func checkDates(from, to *time.Time) error {
	if from != nil && to != nil && to.Before(*from) {
		return apperr.New(http.StatusBadRequest, "invalid_dates")
	}
	return nil
}

func cleanTitle(t string) (string, error) {
	t = strings.Join(strings.Fields(t), " ")
	if t == "" || len([]rune(t)) > 200 {
		return "", apperr.New(http.StatusBadRequest, "invalid_title")
	}
	return t, nil
}

func siteOf(ctx context.Context, q *db.Queries, orgID, siteID uuid.UUID) error {
	if _, err := q.SiteInOrg(ctx, db.SiteInOrgParams{OrgID: orgID, ID: siteID}); errors.Is(err, pgx.ErrNoRows) {
		return apperr.New(http.StatusBadRequest, "unknown_site")
	} else if err != nil {
		return fmt.Errorf("site: %w", err)
	}
	return nil
}

func day(t *time.Time) any {
	if t == nil {
		return nil
	}
	return t.Format(time.DateOnly)
}

// Create adds a job on one of the workspace's sites.
func (s *Service) Create(ctx context.Context, userID, orgID uuid.UUID, key string, in Input) (Project, error) {
	title, err := cleanTitle(in.Title)
	if err != nil {
		return Project{}, err
	}
	if err := checkDates(in.StartsOn, in.EndsOn); err != nil {
		return Project{}, err
	}
	scope := idem.UserScope(userID, "project.create:"+orgID.String())
	reqHash := auth.Hash(fmt.Sprintf("%s|%s|%v|%v", in.SiteID, title, day(in.StartsOn), day(in.EndsOn)))
	var out Project
	err = app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		var rec record
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec); err != nil {
			return err
		} else if replay {
			out, err = get(ctx, q, orgID, rec.ID)
			return err
		}
		if err := siteOf(ctx, q, orgID, in.SiteID); err != nil {
			return err
		}
		id, err := q.InsertProject(ctx, db.InsertProjectParams{OrgID: orgID, SiteID: in.SiteID, Title: title,
			StartsOn: in.StartsOn, EndsOn: in.EndsOn})
		if err != nil {
			return fmt.Errorf("insert project: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "project", EntityID: &id, Action: "project.create",
			Diff: map[string]any{"site_id": in.SiteID, "title": title, "starts_on": day(in.StartsOn), "ends_on": day(in.EndsOn)}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		if out, err = get(ctx, q, orgID, id); err != nil {
			return err
		}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, record{ID: id}, s.Now())
	})
	return out, err
}

// Patch changes a job; nil fields stay.
type Patch struct {
	SiteID           *uuid.UUID
	Title, Status    *string
	StartsOn, EndsOn *time.Time
	ClearDates       bool
}

// Update changes a job and audits what changed. Repeating the same patch is
// harmless, so it needs no stored replay.
func (s *Service) Update(ctx context.Context, userID, orgID, id uuid.UUID, p Patch) (Project, error) {
	var out Project
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		cur, err := q.LockProject(ctx, db.LockProjectParams{OrgID: orgID, ID: id})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("lock project: %w", err)
		}
		next := db.UpdateProjectParams{OrgID: orgID, ID: id, SiteID: cur.SiteID, Title: cur.Title, Status: cur.Status,
			StartsOn: cur.StartsOn, EndsOn: cur.EndsOn}
		diff := map[string]any{}
		if p.SiteID != nil && *p.SiteID != cur.SiteID {
			if err := siteOf(ctx, q, orgID, *p.SiteID); err != nil {
				return err
			}
			next.SiteID, diff["site_id"] = *p.SiteID, []any{cur.SiteID, *p.SiteID}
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
		if p.ClearDates {
			next.StartsOn, next.EndsOn = nil, nil
		}
		if p.StartsOn != nil {
			next.StartsOn = p.StartsOn
		}
		if p.EndsOn != nil {
			next.EndsOn = p.EndsOn
		}
		if err := checkDates(next.StartsOn, next.EndsOn); err != nil {
			return err
		}
		if day(next.StartsOn) != day(cur.StartsOn) {
			diff["starts_on"] = []any{day(cur.StartsOn), day(next.StartsOn)}
		}
		if day(next.EndsOn) != day(cur.EndsOn) {
			diff["ends_on"] = []any{day(cur.EndsOn), day(next.EndsOn)}
		}
		if len(diff) > 0 {
			if err := q.UpdateProject(ctx, next); err != nil {
				return fmt.Errorf("update project: %w", err)
			}
			if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "project", EntityID: &id,
				Action: "project.update", Diff: diff}); err != nil {
				return fmt.Errorf("audit: %w", err)
			}
		}
		out, err = get(ctx, q, orgID, id)
		return err
	})
	return out, err
}

// Contact is a customer contact of a job.
type Contact struct {
	UserID      uuid.UUID
	Name, Phone string
	Email       string // set when the contact signs in by e-mail
	Role        string
	Notify      map[string]bool
	AddedAt     time.Time
}

// Contacts lists a job's customer contacts (owner, coordinator).
func (s *Service) Contacts(ctx context.Context, userID, orgID, projectID uuid.UUID) ([]Contact, error) {
	var out []Contact
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if _, err := get(ctx, q, orgID, projectID); err != nil {
			return err
		}
		rows, err := q.ListContacts(ctx, projectID)
		if err != nil {
			return fmt.Errorf("contacts: %w", err)
		}
		for _, r := range rows {
			n := contacts.Defaults(r.Role)
			if err := json.Unmarshal(r.Notify, &n); err != nil {
				return fmt.Errorf("notify: %w", err)
			}
			out = append(out, Contact{UserID: r.UserID, Name: r.Name, Phone: r.Phone, Email: r.Email, Role: r.Role, Notify: n, AddedAt: r.AddedAt})
		}
		return nil
	})
	return out, err
}

// RemoveContact takes a contact off a job; it then no longer sees the job.
// Removing a missing contact succeeds, so retries are harmless.
func (s *Service) RemoveContact(ctx context.Context, userID, orgID, projectID, contactID uuid.UUID) error {
	return app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if _, err := get(ctx, q, orgID, projectID); err != nil {
			return err
		}
		role, err := q.DeleteContact(ctx, db.DeleteContactParams{ProjectID: projectID, UserID: contactID})
		if errors.Is(err, pgx.ErrNoRows) {
			return nil
		} else if err != nil {
			return fmt.Errorf("delete contact: %w", err)
		}
		return audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "project", EntityID: &projectID,
			Action: "project.contact_remove", Diff: map[string]any{"user_id": contactID, "role": role}})
	})
}

// Recipients returns the contacts of a job that the event reaches by their
// notification settings (system code for the notification worker).
func (s *Service) Recipients(ctx context.Context, projectID uuid.UUID, event string) ([]uuid.UUID, error) {
	ids, err := db.New(s.Pool).ContactRecipients(ctx, db.ContactRecipientsParams{ProjectID: projectID, Event: event})
	if err != nil {
		return nil, fmt.Errorf("recipients: %w", err)
	}
	return ids, nil
}

// CustomerProject is a job as its customer contact sees it.
type CustomerProject struct {
	ID               uuid.UUID
	Title, Status    string
	AddressText      string
	StartsOn, EndsOn *time.Time
	MyRole           string
}

// Mine lists the jobs the caller follows as a customer contact.
func (s *Service) Mine(ctx context.Context, userID uuid.UUID) ([]CustomerProject, error) {
	var out []CustomerProject
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		rows, err := db.New(tx).MyProjects(ctx)
		for _, r := range rows {
			out = append(out, CustomerProject{ID: r.ID, Title: r.Title, Status: r.Status, AddressText: r.AddressText,
				StartsOn: r.StartsOn, EndsOn: r.EndsOn, MyRole: r.Role})
		}
		return err
	})
	if err != nil {
		return nil, fmt.Errorf("my projects: %w", err)
	}
	return out, nil
}

// MineOne returns one job the caller follows; any other job is not found.
func (s *Service) MineOne(ctx context.Context, userID, id uuid.UUID) (CustomerProject, error) {
	all, err := s.Mine(ctx, userID)
	if err != nil {
		return CustomerProject{}, err
	}
	for _, p := range all {
		if p.ID == id {
			return p, nil
		}
	}
	return CustomerProject{}, apperr.NotFound
}
