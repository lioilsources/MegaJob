// Package api implements the HTTP API generated from
// packages/contracts/openapi.yaml (strict server in ./gen).
package api

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"net"
	"net/http"
	"regexp"
	"strings"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/lioilsources/ol1n_platform_kit/principal"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/archive"
	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/board"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/export"
	"github.com/lioilsources/megajob/services/api/internal/inbox"
	"github.com/lioilsources/megajob/services/api/internal/media"
	"github.com/lioilsources/megajob/services/api/internal/network"
	"github.com/lioilsources/megajob/services/api/internal/outline"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/shifts"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Versions reports the applied migration versions (app, kit).
type Versions func(ctx context.Context) (app, kit int64, err error)

// Server implements gen.StrictServerInterface.
type Server struct {
	Version    string
	Versions   Versions
	Auth       *auth.Service
	Workspaces *workspaces.Service
	Network    *network.Service
	Projects   *projects.Service
	Outline    *outline.Service
	Shifts     *shifts.Service
	Craft      *craft.Service
	Media      *media.Service
	Inbox      *inbox.Service
	Board      *board.Service
	Export     *export.Service
	Archive    *archive.Service
	Log        *slog.Logger
}

var _ gen.StrictServerInterface = (*Server)(nil)

// Handler returns the routed HTTP handler.
func (s *Server) Handler() http.Handler {
	r := chi.NewRouter()
	r.Use(middleware.RequestID, middleware.Recoverer, limitBody, s.authenticate)
	badRequest := func(w http.ResponseWriter, _ *http.Request, err error) {
		writeProblem(w, http.StatusBadRequest, "bad_request", err.Error())
	}
	strict := gen.NewStrictHandlerWithOptions(s, nil, gen.StrictHTTPServerOptions{
		RequestErrorHandlerFunc: badRequest,
		ResponseErrorHandlerFunc: func(w http.ResponseWriter, _ *http.Request, err error) {
			s.log().Error("handler", "err", err)
			writeProblem(w, http.StatusInternalServerError, "internal", "")
		},
	})
	return gen.HandlerWithOptions(strict, gen.ChiServerOptions{BaseRouter: r, ErrorHandlerFunc: badRequest})
}

// limitBody caps every request body (a photo upload is the largest).
func limitBody(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		r.Body = http.MaxBytesReader(w, r.Body, maxBody)
		next.ServeHTTP(w, r)
	})
}

// authenticate resolves a bearer token into a principal. Bad tokens leave
// the request anonymous; operations that need a user answer 401.
func (s *Server) authenticate(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ctx := principal.WithMeta(r.Context(), principal.Meta{IP: clientIP(r.RemoteAddr), UserAgent: truncate(r.UserAgent(), 400),
			RequestID: middleware.GetReqID(r.Context())})
		if tok := bearer(r); tok != "" && s.Auth != nil {
			p, ok, err := s.Auth.Authenticate(ctx, tok)
			if err != nil {
				s.log().Error("authenticate", "err", err)
				writeProblem(w, http.StatusServiceUnavailable, "database_unavailable", "")
				return
			}
			if ok {
				ctx = principal.With(ctx, p)
			}
		}
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

// GetHealth implements GET /v1/health.
func (s *Server) GetHealth(ctx context.Context, _ gen.GetHealthRequestObject) (gen.GetHealthResponseObject, error) {
	app, kit, err := s.Versions(ctx)
	if err != nil {
		s.log().Warn("health: database", "err", err)
		return gen.GetHealth503ApplicationProblemPlusJSONResponse{Type: "about:blank", Title: "Database unavailable",
			Status: http.StatusServiceUnavailable, Code: ptr("database_unavailable")}, nil
	}
	return gen.GetHealth200JSONResponse{Status: gen.Ok, Version: s.Version, SchemaVersion: app, KitSchemaVersion: kit}, nil
}

var codeRe = regexp.MustCompile(`^[0-9]{6}$`)

// RequestOtp implements POST /v1/auth/otp/request.
func (s *Server) RequestOtp(ctx context.Context, req gen.RequestOtpRequestObject) (gen.RequestOtpResponseObject, error) {
	if p := checkKey(req.Params.IdempotencyKey); p != nil {
		return gen.RequestOtpdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	to, code := auth.ParseAddress(str(req.Body.Phone), str(req.Body.Email))
	if code != "" {
		p := problem(http.StatusBadRequest, code, "")
		return gen.RequestOtpdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	out, err := s.Auth.RequestCode(ctx, req.Params.IdempotencyKey, to, locale(req.Body.Locale))
	if p := s.problem(err); p != nil {
		return gen.RequestOtpdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	return gen.RequestOtp202JSONResponse{Phone: ptrIf(out.Phone), Email: ptrIf(out.Email), ExpiresIn: out.ExpiresIn,
		ResendAfter: out.ResendAfter}, nil
}

// VerifyOtp implements POST /v1/auth/otp/verify.
func (s *Server) VerifyOtp(ctx context.Context, req gen.VerifyOtpRequestObject) (gen.VerifyOtpResponseObject, error) {
	fail := func(p *gen.Problem) (gen.VerifyOtpResponseObject, error) {
		return gen.VerifyOtpdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	if p := checkKey(req.Params.IdempotencyKey); p != nil {
		return fail(p)
	}
	b := req.Body
	if !codeRe.MatchString(b.Code) {
		return fail(problem(http.StatusBadRequest, "invalid_code", ""))
	}
	if b.Client != gen.Web && b.Client != gen.Mobile {
		return fail(problem(http.StatusBadRequest, "bad_request", "client must be web or mobile"))
	}
	to, code := auth.ParseAddress(str(b.Phone), str(b.Email))
	if code != "" {
		return fail(problem(http.StatusBadRequest, code, ""))
	}
	sess, err := s.Auth.Verify(ctx, req.Params.IdempotencyKey, auth.VerifyInput{To: to, Code: b.Code,
		Client: string(b.Client), Locale: locale(b.Locale)})
	if p := s.problem(err); p != nil {
		return fail(p)
	}
	me, err := s.Auth.Me(ctx, sess.UserID)
	if err != nil {
		return nil, err
	}
	return gen.VerifyOtp200JSONResponse{Token: sess.Token, ExpiresAt: sess.ExpiresAt, Me: toMe(me)}, nil
}

// Logout implements POST /v1/auth/logout. A request without a live session
// has nothing to end and is answered the same: signing out never fails.
func (s *Server) Logout(ctx context.Context, req gen.LogoutRequestObject) (gen.LogoutResponseObject, error) {
	if p := checkKey(req.Params.IdempotencyKey); p != nil {
		return gen.LogoutdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	if p, ok := principal.From(ctx); ok {
		if pr := s.problem(s.Auth.Logout(ctx, p.UserID, p.SessionID)); pr != nil {
			return gen.LogoutdefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
		}
	}
	return gen.Logout204Response{}, nil
}

// GetMe implements GET /v1/me.
func (s *Server) GetMe(ctx context.Context, _ gen.GetMeRequestObject) (gen.GetMeResponseObject, error) {
	p, ok := principal.From(ctx)
	if !ok {
		pr := problem(http.StatusUnauthorized, "unauthenticated", "")
		return gen.GetMedefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	me, err := s.Auth.Me(ctx, p.UserID)
	if err != nil {
		return nil, err
	}
	return gen.GetMe200JSONResponse(toMe(me)), nil
}

var unauthenticated = problem(http.StatusUnauthorized, "unauthenticated", "")

// UpdateMe implements PATCH /v1/me.
func (s *Server) UpdateMe(ctx context.Context, req gen.UpdateMeRequestObject) (gen.UpdateMeResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateMeResponseObject, error) {
		return gen.UpdateMedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	if pr := s.problem(s.Auth.SetName(ctx, uid, req.Params.IdempotencyKey, req.Body.Name)); pr != nil {
		return fail(pr)
	}
	me, err := s.Auth.Me(ctx, uid)
	if err != nil {
		return nil, err
	}
	return gen.UpdateMe200JSONResponse(toMe(me)), nil
}

// ListWorkspaces implements GET /v1/workspaces.
func (s *Server) ListWorkspaces(ctx context.Context, _ gen.ListWorkspacesRequestObject) (gen.ListWorkspacesResponseObject, error) {
	p, ok := principal.From(ctx)
	if !ok {
		return gen.ListWorkspacesdefaultApplicationProblemPlusJSONResponse{Body: *unauthenticated, StatusCode: 401}, nil
	}
	ws, err := s.Workspaces.List(ctx, p.UserID)
	if err != nil {
		return nil, err
	}
	out := make(gen.ListWorkspaces200JSONResponse, 0, len(ws))
	for _, w := range ws {
		out = append(out, toWorkspace(w))
	}
	return out, nil
}

// CreateWorkspace implements POST /v1/workspaces.
func (s *Server) CreateWorkspace(ctx context.Context, req gen.CreateWorkspaceRequestObject) (gen.CreateWorkspaceResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateWorkspaceResponseObject, error) {
		return gen.CreateWorkspacedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	p, ok := principal.From(ctx)
	if !ok {
		return fail(unauthenticated)
	}
	if pr := checkKey(req.Params.IdempotencyKey); pr != nil {
		return fail(pr)
	}
	w, err := s.Workspaces.Create(ctx, p.UserID, req.Params.IdempotencyKey, req.Body.Name)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateWorkspace201JSONResponse(toWorkspace(w)), nil
}

// ListInvites implements GET /v1/w/{ws}/invites.
func (s *Server) ListInvites(ctx context.Context, req gen.ListInvitesRequestObject) (gen.ListInvitesResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListInvitesResponseObject, error) {
		return gen.ListInvitesdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	p, ok := principal.From(ctx)
	if !ok {
		return fail(unauthenticated)
	}
	inv, err := s.Workspaces.ListInvites(ctx, p.UserID, req.Ws)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListInvites200JSONResponse, 0, len(inv))
	for _, i := range inv {
		out = append(out, toInvite(i))
	}
	return out, nil
}

// CreateInvite implements POST /v1/w/{ws}/invites.
func (s *Server) CreateInvite(ctx context.Context, req gen.CreateInviteRequestObject) (gen.CreateInviteResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateInviteResponseObject, error) {
		return gen.CreateInvitedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	p, ok := principal.From(ctx)
	if !ok {
		return fail(unauthenticated)
	}
	if pr := checkKey(req.Params.IdempotencyKey); pr != nil {
		return fail(pr)
	}
	b := req.Body
	in := workspaces.InviteInput{Kind: string(b.Kind), Phone: str(b.Phone), Email: str(b.Email), Locale: locale(b.Locale)}
	if b.Name != nil {
		in.Name = *b.Name
	}
	if b.MemberRole != nil {
		in.MemberRole = string(*b.MemberRole)
	}
	in.ProjectID = b.ProjectId
	if b.ContactRole != nil {
		in.ContactRole = string(*b.ContactRole)
	}
	inv, err := s.Workspaces.CreateInvite(ctx, p.UserID, req.Ws, req.Params.IdempotencyKey, in)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateInvite201JSONResponse(toInvite(inv)), nil
}

// IssueInviteLink implements POST /v1/w/{ws}/invites/{invite}/link.
func (s *Server) IssueInviteLink(ctx context.Context, req gen.IssueInviteLinkRequestObject) (gen.IssueInviteLinkResponseObject, error) {
	fail := func(p *gen.Problem) (gen.IssueInviteLinkResponseObject, error) {
		return gen.IssueInviteLinkdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	p, ok := principal.From(ctx)
	if !ok {
		return fail(unauthenticated)
	}
	if pr := checkKey(req.Params.IdempotencyKey); pr != nil {
		return fail(pr)
	}
	l, err := s.Workspaces.IssueInviteLink(ctx, p.UserID, req.Ws, req.Invite, req.Params.IdempotencyKey)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.IssueInviteLink200JSONResponse{Link: l.Link, ExpiresAt: l.ExpiresAt}, nil
}

// GetInvite implements GET /v1/invites/{token} (no sign-in).
func (s *Server) GetInvite(ctx context.Context, req gen.GetInviteRequestObject) (gen.GetInviteResponseObject, error) {
	pv, err := s.Workspaces.PreviewInvite(ctx, req.Token)
	if pr := s.problem(err); pr != nil {
		return gen.GetInvitedefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	out := gen.GetInvite200JSONResponse{WorkspaceName: pv.WorkspaceName, Kind: gen.InviteKind(pv.Kind),
		PhoneHint: pv.PhoneHint, EmailHint: ptrIf(pv.EmailHint), Status: gen.InvitePreviewStatus(pv.Status)}
	if pv.ProjectTitle != "" {
		out.ProjectTitle = ptr(pv.ProjectTitle)
	}
	return out, nil
}

// AcceptInvite implements POST /v1/invites/{token}/accept.
func (s *Server) AcceptInvite(ctx context.Context, req gen.AcceptInviteRequestObject) (gen.AcceptInviteResponseObject, error) {
	fail := func(p *gen.Problem) (gen.AcceptInviteResponseObject, error) {
		return gen.AcceptInvitedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	p, ok := principal.From(ctx)
	if !ok {
		return fail(unauthenticated)
	}
	if pr := checkKey(req.Params.IdempotencyKey); pr != nil {
		return fail(pr)
	}
	a, err := s.Workspaces.AcceptInvite(ctx, p.UserID, req.Token)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.AcceptInvite200JSONResponse{Kind: gen.InviteKind(a.Kind), WorkspaceId: a.WorkspaceID,
		WorkspaceName: a.WorkspaceName, ProjectId: a.ProjectID}, nil
}

func toWorkspace(w workspaces.Workspace) gen.WorkspaceRole {
	return gen.WorkspaceRole{Id: w.ID, Name: w.Name, Role: gen.WorkspaceRoleRole(w.Role)}
}

func toInvite(i workspaces.Invite) gen.Invite {
	out := gen.Invite{Id: i.ID, Kind: gen.InviteKind(i.Kind), Phone: i.Phone, CreatedAt: i.CreatedAt,
		ExpiresAt: i.ExpiresAt, AcceptedAt: i.AcceptedAt, ProjectId: i.ProjectID}
	if i.Name != "" {
		out.Name = &i.Name
	}
	out.Email = ptrIf(i.Email)
	if i.MemberRole != nil {
		r := gen.MemberRole(*i.MemberRole)
		out.MemberRole = &r
	}
	if i.ContactRole != nil {
		r := gen.ContactRole(*i.ContactRole)
		out.ContactRole = &r
	}
	return out
}

func toMe(m auth.Me) gen.Me {
	out := gen.Me{Id: m.ID, Phone: m.Phone, Email: ptrIf(m.Email), Name: m.Name, Locale: gen.Locale(m.Locale),
		Roles: make([]gen.MeRoles, 0, len(m.Roles)), Workspaces: make([]gen.WorkspaceRole, 0, len(m.Workspaces))}
	for _, r := range m.Roles {
		out.Roles = append(out.Roles, gen.MeRoles(r))
	}
	for _, w := range m.Workspaces {
		out.Workspaces = append(out.Workspaces, gen.WorkspaceRole{Id: w.ID, Name: w.Name, Role: gen.WorkspaceRoleRole(w.Role)})
	}
	return out
}

// ptrIf is nil for an empty string: optional fields stay out of the answer.
func ptrIf(s string) *string {
	if s == "" {
		return nil
	}
	return &s
}

// problem maps expected service errors; others are logged as internal.
func (s *Server) problem(err error) *gen.Problem {
	if err == nil {
		return nil
	}
	var e *apperr.Error
	if errors.As(err, &e) {
		p := problem(e.Status, e.Code, "")
		if e.RetryAfter > 0 {
			p.RetryAfter = ptr(e.RetryAfter)
		}
		return p
	}
	s.log().Error("request", "err", err)
	return problem(http.StatusInternalServerError, "internal", "")
}

func checkKey(k string) *gen.Problem {
	if n := len(k); n < 8 || n > 128 {
		return problem(http.StatusBadRequest, "invalid_idempotency_key", "Idempotency-Key must have 8 to 128 characters")
	}
	return nil
}

func problem(status int, code, detail string) *gen.Problem {
	p := &gen.Problem{Type: "about:blank", Title: http.StatusText(status), Status: status, Code: ptr(code)}
	if detail != "" {
		p.Detail = ptr(detail)
	}
	return p
}

func writeProblem(w http.ResponseWriter, status int, code, detail string) {
	p := problem(status, code, detail)
	w.Header().Set("Content-Type", "application/problem+json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(p)
}

func locale(l *gen.Locale) string {
	if l == nil {
		return ""
	}
	return string(*l)
}

func bearer(r *http.Request) string {
	h := r.Header.Get("Authorization")
	if len(h) > 7 && strings.EqualFold(h[:7], "bearer ") {
		return strings.TrimSpace(h[7:])
	}
	return ""
}

// clientIP drops the port. Proxy headers are not trusted until the deployment
// defines its proxies.
func clientIP(addr string) string {
	if h, _, err := net.SplitHostPort(addr); err == nil {
		return h
	}
	return addr
}

func truncate(s string, n int) string {
	if len(s) > n {
		return s[:n]
	}
	return s
}

func (s *Server) log() *slog.Logger {
	if s.Log != nil {
		return s.Log
	}
	return slog.Default()
}

func ptr[T any](v T) *T { return &v }
