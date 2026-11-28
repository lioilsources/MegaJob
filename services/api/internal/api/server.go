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
	"github.com/lioilsources/megajob/services/api/internal/auth"
)

// Versions reports the applied migration versions (app, kit).
type Versions func(ctx context.Context) (app, kit int64, err error)

// Server implements gen.StrictServerInterface.
type Server struct {
	Version  string
	Versions Versions
	Auth     *auth.Service
	Log      *slog.Logger
}

var _ gen.StrictServerInterface = (*Server)(nil)

// Handler returns the routed HTTP handler.
func (s *Server) Handler() http.Handler {
	r := chi.NewRouter()
	r.Use(middleware.RequestID, middleware.Recoverer, s.authenticate)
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
	out, err := s.Auth.RequestCode(ctx, req.Params.IdempotencyKey, req.Body.Phone, locale(req.Body.Locale))
	if p := s.problem(err); p != nil {
		return gen.RequestOtpdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	return gen.RequestOtp202JSONResponse{Phone: out.Phone, ExpiresIn: out.ExpiresIn, ResendAfter: out.ResendAfter}, nil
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
	sess, err := s.Auth.Verify(ctx, req.Params.IdempotencyKey, auth.VerifyInput{Phone: b.Phone, Code: b.Code,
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

func toMe(m auth.Me) gen.Me {
	out := gen.Me{Id: m.ID, Phone: m.Phone, Name: m.Name, Locale: gen.Locale(m.Locale),
		Roles: make([]gen.MeRoles, 0, len(m.Roles)), Workspaces: make([]gen.WorkspaceRole, 0, len(m.Workspaces))}
	for _, r := range m.Roles {
		out.Roles = append(out.Roles, gen.MeRoles(r))
	}
	for _, w := range m.Workspaces {
		out.Workspaces = append(out.Workspaces, gen.WorkspaceRole{Id: w.ID, Name: w.Name, Role: gen.WorkspaceRoleRole(w.Role)})
	}
	return out
}

// problem maps expected service errors; others are logged as internal.
func (s *Server) problem(err error) *gen.Problem {
	if err == nil {
		return nil
	}
	var e *auth.Error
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
