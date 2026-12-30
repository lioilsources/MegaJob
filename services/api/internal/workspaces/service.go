// Package workspaces creates workspaces (pracovní prostory) and invites
// craftsmen and colleagues by SMS link (increment 1.3).
package workspaces

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"
	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/contacts"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
	"github.com/lioilsources/megajob/services/api/internal/messages"
)

// Invite kinds and member roles.
const (
	KindProvider = "provider"
	KindMember   = "member"
	KindCustomer = "customer" // a customer contact of one job (C4)
)

// Config holds invitation limits.
type Config struct {
	InviteTTL     time.Duration // how long an SMS link stays valid
	InvitesPerDay int           // per workspace, keeps SMS cost bounded
	PublicURL     string        // base of links in SMS, e.g. https://app.example
}

// DefaultConfig is used by the API (PublicURL comes from the environment).
var DefaultConfig = Config{InviteTTL: 14 * 24 * time.Hour, InvitesPerDay: 100}

// Service implements workspaces and invitations.
type Service struct {
	Pool     *pgxpool.Pool
	Sender   notify.Sender
	Renderer *notify.Renderer
	Now      func() time.Time
	Log      *slog.Logger
	Cfg      Config
}

// Workspace is a workspace with the caller's role.
type Workspace struct {
	ID   uuid.UUID `json:"id"`
	Name string    `json:"name"`
	Role string    `json:"role"`
}

// List returns the caller's workspaces.
func (s *Service) List(ctx context.Context, userID uuid.UUID) ([]Workspace, error) {
	var out []Workspace
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		rows, err := db.New(tx).MyWorkspaces(ctx)
		for _, r := range rows {
			out = append(out, Workspace{ID: r.ID, Name: r.Name, Role: r.Role})
		}
		return err
	})
	if err != nil {
		return nil, fmt.Errorf("list workspaces: %w", err)
	}
	return out, nil
}

// Create makes a workspace owned by the caller. It runs as system code: the
// new workspace is not yet the caller's under row-level security.
func (s *Service) Create(ctx context.Context, userID uuid.UUID, key, name string) (Workspace, error) {
	name = strings.TrimSpace(name)
	if name == "" || len([]rune(name)) > 200 {
		return Workspace{}, apperr.New(http.StatusBadRequest, "invalid_name")
	}
	scope := idem.UserScope(userID, "workspace.create")
	reqHash := auth.Hash(name)
	var out Workspace
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &out); err != nil || replay {
			return err
		}
		w, err := q.InsertWorkspace(ctx, db.InsertWorkspaceParams{Name: name, OwnerUserID: userID})
		if err != nil {
			return fmt.Errorf("insert workspace: %w", err)
		}
		if err := q.InsertMembership(ctx, db.InsertMembershipParams{OrgID: w.ID, UserID: userID, Role: "owner"}); err != nil {
			return fmt.Errorf("insert owner: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: audit.Ptr(w.ID), Entity: "workspace", EntityID: audit.Ptr(w.ID),
			Action: "workspace.create", Diff: map[string]any{"name": name}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		out = Workspace{ID: w.ID, Name: w.Name, Role: "owner"}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, out, s.Now())
	})
	return out, err
}

// InviteInput is a new invitation.
type InviteInput struct {
	Kind, MemberRole, Locale string
	Phone, Email             string     // exactly one: where the invitation goes
	Name                     string     // of the invited person; may be empty
	ProjectID                *uuid.UUID // kind customer only
	ContactRole              string     // kind customer only
}

// Invite is an invitation as coordinators see it (never the token).
type Invite struct {
	ID          uuid.UUID  `json:"id"`
	Kind        string     `json:"kind"`
	MemberRole  *string    `json:"member_role,omitempty"`
	Phone       string     `json:"phone"`
	Email       string     `json:"email,omitempty"`
	Name        string     `json:"name,omitempty"`
	ProjectID   *uuid.UUID `json:"project_id,omitempty"`
	ContactRole *string    `json:"contact_role,omitempty"`
	CreatedAt   time.Time  `json:"created_at"`
	ExpiresAt   time.Time  `json:"expires_at"`
	AcceptedAt  *time.Time `json:"accepted_at,omitempty"`
}

// MemberRole checks under row-level security that the caller is a member
// of the workspace. Another workspace looks like a missing one (B1).
func MemberRole(ctx context.Context, q *db.Queries, orgID uuid.UUID) (db.MyRoleRow, error) {
	r, err := q.MyRole(ctx, orgID)
	if errors.Is(err, pgx.ErrNoRows) {
		return r, apperr.NotFound
	} else if err != nil {
		return r, fmt.Errorf("role: %w", err)
	}
	return r, nil
}

// ManagerRole is MemberRole for owners and coordinators only; viewers get
// apperr.Forbidden.
func ManagerRole(ctx context.Context, q *db.Queries, orgID uuid.UUID) (db.MyRoleRow, error) {
	r, err := MemberRole(ctx, q, orgID)
	if err == nil && r.Role != "owner" && r.Role != "coordinator" {
		return r, apperr.Forbidden
	}
	return r, err
}

// CreateInvite records an invitation and sends its link to the e-mail
// address or, by SMS, to the phone number.
func (s *Service) CreateInvite(ctx context.Context, userID, orgID uuid.UUID, key string, in InviteInput) (Invite, error) {
	to, code := auth.ParseAddress(in.Phone, in.Email)
	if code != "" {
		return Invite{}, apperr.New(http.StatusBadRequest, code)
	}
	name, ok := auth.CleanName(in.Name)
	if !ok {
		return Invite{}, apperr.New(http.StatusBadRequest, "invalid_name")
	}
	var role, contactRole *string
	if in.Kind != KindCustomer && (in.ProjectID != nil || in.ContactRole != "") {
		return Invite{}, apperr.New(http.StatusBadRequest, "project_not_allowed")
	}
	switch in.Kind {
	case KindProvider:
		if in.MemberRole != "" {
			return Invite{}, apperr.New(http.StatusBadRequest, "member_role_not_allowed")
		}
	case KindCustomer:
		if in.MemberRole != "" {
			return Invite{}, apperr.New(http.StatusBadRequest, "member_role_not_allowed")
		}
		if in.ProjectID == nil {
			return Invite{}, apperr.New(http.StatusBadRequest, "project_required")
		}
		if !contacts.Valid(in.ContactRole) {
			return Invite{}, apperr.New(http.StatusBadRequest, "invalid_contact_role")
		}
		r := in.ContactRole
		contactRole = &r
	case KindMember:
		r := in.MemberRole
		if r == "" {
			r = "coordinator"
		}
		if r != "coordinator" && r != "viewer" {
			return Invite{}, apperr.New(http.StatusBadRequest, "invalid_member_role")
		}
		role = &r
	default:
		return Invite{}, apperr.New(http.StatusBadRequest, "invalid_kind")
	}
	scope := idem.UserScope(userID, "invite.create:"+orgID.String())
	reqHash := auth.Hash(in.Kind + "\x00" + to.String() + "\x00" + in.MemberRole + "\x00" + in.ContactRole + "\x00" + fmt.Sprint(in.ProjectID) + "\x00" + name)
	var out Invite
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		ws, err := ManagerRole(ctx, q, orgID)
		if err != nil {
			return err
		}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &out); err != nil || replay {
			return err
		}
		smsKey, smsData := "invite", map[string]any{"Workspace": ws.Name}
		if in.Kind == KindCustomer {
			title, err := q.ProjectTitle(ctx, db.ProjectTitleParams{OrgID: orgID, ID: *in.ProjectID})
			if errors.Is(err, pgx.ErrNoRows) {
				return apperr.New(http.StatusNotFound, "project_not_found")
			} else if err != nil {
				return fmt.Errorf("project: %w", err)
			}
			smsKey, smsData["Project"] = "invite_customer", title
		}
		now := s.Now()
		n, err := q.CountInvitesSince(ctx, db.CountInvitesSinceParams{OrgID: orgID, Since: now.Add(-24 * time.Hour)})
		if err != nil {
			return fmt.Errorf("count invites: %w", err)
		}
		if int(n) >= s.Cfg.InvitesPerDay {
			return &apperr.Error{Status: http.StatusTooManyRequests, Code: "too_many_invites", RetryAfter: 3600}
		}
		token, err := auth.NewToken()
		if err != nil {
			return err
		}
		r, err := q.InsertInvite(ctx, db.InsertInviteParams{OrgID: orgID, Kind: in.Kind, MemberRole: role, Phone: to.Phone,
			Email: to.Email, Name: name, ProjectID: in.ProjectID, ContactRole: contactRole, TokenHash: auth.Hash(token), InvitedBy: userID,
			CreatedAt: now, ExpiresAt: now.Add(s.Cfg.InviteTTL)})
		if err != nil {
			return fmt.Errorf("insert invite: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: audit.Ptr(orgID), Entity: "invite", EntityID: audit.Ptr(r.ID),
			Action: "invite.create", Diff: map[string]any{"kind": in.Kind, "member_role": role, "project_id": in.ProjectID,
				"contact_role": contactRole}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		smsData["Link"] = s.link(token)
		channel, unavailable := notify.SMS, "sms_unavailable"
		if to.Email != "" {
			channel, unavailable, smsKey = notify.Email, "email_unavailable", smsKey+"_email"
		}
		msg, err := s.Renderer.Render(channel, to.String(), messages.Locale(in.Locale), smsKey, smsData)
		if err != nil {
			return fmt.Errorf("render invite: %w", err)
		}
		// Sent before commit: if the message fails, no invite is left behind.
		if err := s.Sender.Send(ctx, msg); err != nil {
			s.log().Error("send invite", "channel", channel, "err", err)
			return apperr.New(http.StatusServiceUnavailable, unavailable)
		}
		out = Invite{ID: r.ID, Kind: r.Kind, MemberRole: r.MemberRole, Phone: r.Phone, Email: r.Email, Name: r.Name,
			ProjectID: r.ProjectID, ContactRole: r.ContactRole, CreatedAt: r.CreatedAt, ExpiresAt: r.ExpiresAt,
			AcceptedAt: r.AcceptedAt}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, out, now)
	})
	return out, err
}

// InviteLink is a fresh link of an invitation. It is shown once.
type InviteLink struct {
	Link      string
	ExpiresAt time.Time
}

type linkRecord struct {
	InviteID uuid.UUID `json:"invite_id"`
}

// IssueInviteLink gives an open invitation a new link, for a coordinator
// who hands it over without SMS. Only the hash of a link is stored, so a
// link cannot be shown again: every call replaces it, and the links issued
// before (the one sent by SMS too) stop working. The stored answer of the
// Idempotency-Key holds no link; a retry issues one more, like a retried
// sign-in issues a new session token.
func (s *Service) IssueInviteLink(ctx context.Context, userID, orgID, inviteID uuid.UUID, key string) (InviteLink, error) {
	scope := idem.UserScope(userID, "invite.link:"+orgID.String())
	reqHash := auth.Hash(inviteID.String())
	var out InviteLink
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if _, err := ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		var rec linkRecord
		replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec)
		if err != nil {
			return err
		}
		r, err := q.InviteForLink(ctx, db.InviteForLinkParams{OrgID: orgID, ID: inviteID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("invite: %w", err)
		}
		now := s.Now()
		switch {
		case r.AcceptedAt != nil:
			return apperr.New(http.StatusConflict, "invite_used")
		case !now.Before(r.ExpiresAt):
			return apperr.New(http.StatusGone, "invite_expired")
		}
		token, err := auth.NewToken()
		if err != nil {
			return err
		}
		if err := q.SetInviteToken(ctx, db.SetInviteTokenParams{TokenHash: auth.Hash(token), ID: r.ID}); err != nil {
			return fmt.Errorf("invite token: %w", err)
		}
		out = InviteLink{Link: s.link(token), ExpiresAt: r.ExpiresAt}
		if replay {
			return nil
		}
		// The diff never holds the link or the phone.
		if err := audit.Record(ctx, tx, audit.Event{OrgID: audit.Ptr(orgID), Entity: "invite", EntityID: audit.Ptr(r.ID),
			Action: "invite.link", Diff: map[string]any{"kind": r.Kind, "delivery": "by_hand"}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusOK, linkRecord{InviteID: r.ID}, now)
	})
	return out, err
}

// link is the address an invitation opens.
func (s *Service) link(token string) string {
	return strings.TrimRight(s.Cfg.PublicURL, "/") + "/i/" + token
}

// ListInvites returns a workspace's invitations, newest first.
func (s *Service) ListInvites(ctx context.Context, userID, orgID uuid.UUID) ([]Invite, error) {
	var out []Invite
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		rows, err := q.ListInvites(ctx, orgID)
		for _, r := range rows {
			out = append(out, Invite{ID: r.ID, Kind: r.Kind, MemberRole: r.MemberRole, Phone: r.Phone, Email: r.Email, Name: r.Name,
				ProjectID: r.ProjectID, ContactRole: r.ContactRole, CreatedAt: r.CreatedAt, ExpiresAt: r.ExpiresAt,
				AcceptedAt: r.AcceptedAt})
		}
		return err
	})
	return out, err
}

// Preview is what an SMS link shows before sign-in.
type Preview struct {
	WorkspaceName, Kind, PhoneHint, Status string
	EmailHint                              string // for an invitation by e-mail; PhoneHint is then empty
	ProjectTitle                           string // kind customer only
}

// PreviewInvite resolves a link without sign-in. It shows only the
// workspace name and a masked number.
func (s *Service) PreviewInvite(ctx context.Context, token string) (Preview, error) {
	r, err := db.New(s.Pool).InviteByToken(ctx, auth.Hash(token))
	if errors.Is(err, pgx.ErrNoRows) {
		return Preview{}, apperr.New(http.StatusNotFound, "invite_not_found")
	} else if err != nil {
		return Preview{}, fmt.Errorf("invite: %w", err)
	}
	p := Preview{WorkspaceName: r.WorkspaceName, Kind: r.Kind, Status: status(r, s.Now()), ProjectTitle: r.ProjectTitle}
	if r.Email != "" {
		p.EmailHint = auth.EmailHint(r.Email)
	} else {
		p.PhoneHint = PhoneHint(r.Phone)
	}
	return p, nil
}

func status(r db.InviteByTokenRow, now time.Time) string {
	switch {
	case r.AcceptedAt != nil:
		return "accepted"
	case !now.Before(r.ExpiresAt):
		return "expired"
	}
	return "open"
}

// Accepted is the result of accepting an invitation.
type Accepted struct {
	Kind          string
	WorkspaceID   uuid.UUID
	WorkspaceName string
	ProjectID     *uuid.UUID // kind customer only
}

// AcceptInvite joins the caller to the workspace: a colleague becomes a
// member, a craftsman joins the workspace's network with one provider per
// person across workspaces (B2), without IČO (B5), a customer becomes a
// contact of the job with the invited role (C4). A person without a name
// takes the one the invitation gives them. It runs as system code
// (the caller is not a member yet) and authorises by token and by the
// phone or e-mail address the caller signed in with.
// Accepting again answers the same.
func (s *Service) AcceptInvite(ctx context.Context, userID uuid.UUID, token string) (Accepted, error) {
	var out Accepted
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		r, err := q.InviteByToken(ctx, auth.Hash(token))
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.New(http.StatusNotFound, "invite_not_found")
		} else if err != nil {
			return fmt.Errorf("invite: %w", err)
		}
		if err := q.LockInvite(ctx, r.ID); err != nil {
			return fmt.Errorf("lock invite: %w", err)
		}
		if r, err = q.InviteByToken(ctx, auth.Hash(token)); err != nil { // re-read under the lock
			return fmt.Errorf("invite: %w", err)
		}
		out = Accepted{Kind: r.Kind, WorkspaceID: r.OrgID, WorkspaceName: r.WorkspaceName, ProjectID: r.ProjectID}
		if r.AcceptedAt != nil {
			if r.AcceptedBy != nil && *r.AcceptedBy == userID {
				return nil
			}
			return apperr.New(http.StatusConflict, "invite_used")
		}
		now := s.Now()
		if !now.Before(r.ExpiresAt) {
			return apperr.New(http.StatusGone, "invite_expired")
		}
		u, err := q.UserByID(ctx, userID)
		if err != nil {
			return fmt.Errorf("user: %w", err)
		}
		// The person signed in with the address the invitation was sent to.
		if (r.Email != "" && u.Email != r.Email) || (r.Email == "" && u.Phone != r.Phone) {
			return apperr.New(http.StatusForbidden, "invite_phone_mismatch")
		}
		diff := map[string]any{"kind": r.Kind}
		// The coordinator's name for the person holds until they have their
		// own. The audit says so without the name.
		if u.Name == "" && r.Name != "" {
			if err := auth.ApplyName(ctx, q, userID, "", r.Name); err != nil {
				return err
			}
			u.Name = r.Name
			diff["name"] = "from_invite"
		}
		switch r.Kind {
		case KindMember:
			if err := q.InsertMembership(ctx, db.InsertMembershipParams{OrgID: r.OrgID, UserID: userID, Role: *r.MemberRole}); err != nil {
				return fmt.Errorf("membership: %w", err)
			}
		case KindProvider:
			pid, err := q.LeadProviderOf(ctx, userID)
			if errors.Is(err, pgx.ErrNoRows) {
				if pid, err = q.InsertProvider(ctx, u.Name); err != nil {
					return fmt.Errorf("provider: %w", err)
				}
				if err := q.InsertProviderMember(ctx, db.InsertProviderMemberParams{ProviderID: pid, UserID: userID, DisplayName: u.Name}); err != nil {
					return fmt.Errorf("provider member: %w", err)
				}
			} else if err != nil {
				return fmt.Errorf("provider of user: %w", err)
			}
			if err := q.AddWorkspaceProvider(ctx, db.AddWorkspaceProviderParams{OrgID: r.OrgID, ProviderID: pid}); err != nil {
				return fmt.Errorf("workspace provider: %w", err)
			}
			diff["provider_id"] = pid
		case KindCustomer:
			notifyJSON, err := json.Marshal(contacts.Defaults(*r.ContactRole))
			if err != nil {
				return fmt.Errorf("notify: %w", err)
			}
			if err := q.UpsertContact(ctx, db.UpsertContactParams{ProjectID: *r.ProjectID, UserID: userID,
				Role: *r.ContactRole, Notify: notifyJSON}); err != nil {
				return fmt.Errorf("contact: %w", err)
			}
			diff["project_id"], diff["contact_role"] = *r.ProjectID, *r.ContactRole
		default:
			return apperr.New(http.StatusBadRequest, "invite_kind_unsupported")
		}
		if err := q.MarkInviteAccepted(ctx, db.MarkInviteAcceptedParams{Now: now, UserID: userID, ID: r.ID}); err != nil {
			return fmt.Errorf("accept: %w", err)
		}
		return audit.Record(ctx, tx, audit.Event{OrgID: audit.Ptr(r.OrgID), Entity: "invite", EntityID: audit.Ptr(r.ID),
			Action: "invite.accept", Diff: diff, ActorID: audit.Ptr(userID)})
	})
	return out, err
}

// PhoneHint hides the middle of a number: +420777123456 → +420 *** *** 456.
func PhoneHint(e164 string) string {
	if len(e164) < 8 {
		return "***"
	}
	cc := 4 // "+420"; other prefixes keep the same shape
	return e164[:cc] + " *** *** " + e164[len(e164)-3:]
}

func (s *Service) log() *slog.Logger {
	if s.Log != nil {
		return s.Log
	}
	return slog.Default()
}
