package auth

import (
	"context"
	"crypto/subtle"
	"errors"
	"fmt"
	"log/slog"
	"math"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"
	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/principal"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/idem"
	"github.com/lioilsources/megajob/services/api/internal/messages"
)

// Config holds the limits of phone sign-in.
type Config struct {
	CodeTTL         time.Duration // how long a code is valid
	ResendAfter     time.Duration // minimum gap between two codes for one number
	MaxCodesPerHour int           // codes per number per hour
	MaxAttempts     int           // wrong guesses per code
	WebTTL          time.Duration // sliding session lifetime, web
	MobileTTL       time.Duration // sliding session lifetime, mobile
	MaxAge          time.Duration // absolute session lifetime
	TouchEvery      time.Duration // how often activity extends a session
	// TestLogins maps addresses (an e-mail address on a reserved domain, or a
	// phone in E.164) to a fixed code that is never sent:
	// testers and the store review sign in without an SMS gateway.
	TestLogins map[string]string
	// SignupEmails may sign in by e-mail without an invitation (the first
	// coordinators). Any other address gets a code only if it is a user's
	// or an open invitation waits for it.
	SignupEmails map[string]bool
}

// DefaultConfig is used by the API.
var DefaultConfig = Config{
	CodeTTL: 5 * time.Minute, ResendAfter: 30 * time.Second, MaxCodesPerHour: 5, MaxAttempts: 5,
	WebTTL: 14 * 24 * time.Hour, MobileTTL: 90 * 24 * time.Hour, MaxAge: 365 * 24 * time.Hour,
	TouchEvery: time.Hour,
}

// Service implements sign-in with a one-time code sent to a phone or to an
// e-mail address. Codes go out through Sender right away (a notify.Router:
// e-mail and SMS have their own senders).
type Service struct {
	Pool     *pgxpool.Pool
	Sender   notify.Sender
	Renderer *notify.Renderer
	Now      func() time.Time
	NewCode  func() (string, error)
	Log      *slog.Logger
	Cfg      Config
}

// Requested is the answer to a code request.
type Requested struct {
	Phone       string `json:"phone,omitempty"`
	Email       string `json:"email,omitempty"`
	ExpiresIn   int    `json:"expires_in"`
	ResendAfter int    `json:"resend_after"`
}

// RequestCode sends a sign-in code to a phone or an e-mail address. It does
// not reveal whether the address has an account: an e-mail address nobody
// may sign in with gets the same answer and no message, so the service
// cannot be used to send mail to strangers.
func (s *Service) RequestCode(ctx context.Context, key string, to Address, locale string) (Requested, error) {
	addr := to.String()
	locale = messages.Locale(locale)
	scope := "otp.request:" + addr
	reqHash := Hash(addr + "\x00" + locale)
	var out Requested
	err := pgx.BeginFunc(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &out); err != nil || replay {
			return err
		}
		now := s.Now()
		out = Requested{Phone: to.Phone, Email: to.Email, ExpiresIn: seconds(s.Cfg.CodeTTL), ResendAfter: seconds(s.Cfg.ResendAfter)}
		// An unknown e-mail address goes the same way with the same limits,
		// but its code is never sent and matches nothing. A test login needs
		// no invitation: its fixed code is the permission.
		code, test := s.Cfg.TestLogins[addr]
		allowed := true
		if to.Email != "" && !test && !s.Cfg.SignupEmails[to.Email] {
			var err error
			if allowed, err = q.EmailKnown(ctx, db.EmailKnownParams{Email: to.Email, Now: now}); err != nil {
				return fmt.Errorf("known e-mail: %w", err)
			}
		}
		last, err := q.LastLoginCodeAt(ctx, addr)
		switch {
		case err == nil && now.Sub(last) < s.Cfg.ResendAfter:
			return &apperr.Error{Status: http.StatusTooManyRequests, Code: "resend_too_soon", RetryAfter: seconds(s.Cfg.ResendAfter - now.Sub(last))}
		case err != nil && !errors.Is(err, pgx.ErrNoRows):
			return fmt.Errorf("last code: %w", err)
		}
		n, err := q.CountLoginCodesSince(ctx, db.CountLoginCodesSinceParams{Address: addr, Since: now.Add(-time.Hour)})
		if err != nil {
			return fmt.Errorf("count codes: %w", err)
		}
		if int(n) >= s.Cfg.MaxCodesPerHour {
			return &apperr.Error{Status: http.StatusTooManyRequests, Code: "too_many_codes", RetryAfter: 3600}
		}
		if !test {
			if code, err = s.NewCode(); err != nil {
				return err
			}
		}
		if err := q.ExpireOpenLoginCodes(ctx, db.ExpireOpenLoginCodesParams{Now: now, Address: addr}); err != nil {
			return fmt.Errorf("expire codes: %w", err)
		}
		hash := codeHash(addr, code)
		if !allowed {
			never, err := NewToken()
			if err != nil {
				return err
			}
			hash = Hash(never)
		}
		if err := q.InsertLoginCode(ctx, db.InsertLoginCodeParams{Address: addr, CodeHash: hash,
			CreatedAt: now, ExpiresAt: now.Add(s.Cfg.CodeTTL)}); err != nil {
			return fmt.Errorf("insert code: %w", err)
		}
		channel, tmpl, unavailable := notify.SMS, "login_code", "sms_unavailable"
		if to.Email != "" {
			channel, tmpl, unavailable = notify.Email, "login_code_email", "email_unavailable"
		}
		msg, err := s.Renderer.Render(channel, addr, locale, tmpl,
			map[string]any{"Code": code, "Minutes": int(s.Cfg.CodeTTL.Minutes())})
		if err != nil {
			return fmt.Errorf("render code: %w", err)
		}
		// Sent before commit: if the message fails, no code is left behind.
		switch {
		case test:
			s.log().Info("test login: code not sent")
		case !allowed:
			s.log().Info("sign-in code not sent: nobody signs in with this e-mail address")
		default:
			err = s.Sender.Send(ctx, msg)
		}
		if err != nil {
			s.log().Error("send login code", "channel", channel, "err", err)
			return &apperr.Error{Status: http.StatusServiceUnavailable, Code: unavailable}
		}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusAccepted, out, now)
	})
	return out, err
}

// VerifyInput is a code verification.
type VerifyInput struct {
	To                   Address
	Code, Client, Locale string
}

// Session is a signed-in session with its token.
type Session struct {
	Token     string
	ExpiresAt time.Time
	UserID    uuid.UUID
}

type verifyRecord struct {
	SessionID uuid.UUID `json:"session_id"`
}

// Verify exchanges a code for a session. A replay of the same
// Idempotency-Key re-issues the token of the session it created.
func (s *Service) Verify(ctx context.Context, key string, in VerifyInput) (Session, error) {
	addr := in.To.String()
	ttl := s.ttl(in.Client)
	scope := "otp.verify:" + addr
	reqHash := Hash(addr + "\x00" + in.Code + "\x00" + in.Client)
	var out Session
	var fail *apperr.Error // committed failures (a wrong guess is counted)
	err := pgx.BeginFunc(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		now := s.Now()
		var rec verifyRecord
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec); err != nil {
			return err
		} else if replay {
			token, err := NewToken()
			if err != nil {
				return err
			}
			r, err := q.RotateSessionToken(ctx, db.RotateSessionTokenParams{TokenHash: Hash(token), Now: now,
				ExpiresAt: now.Add(ttl), ID: rec.SessionID})
			if errors.Is(err, pgx.ErrNoRows) {
				return &apperr.Error{Status: http.StatusConflict, Code: "session_ended"}
			} else if err != nil {
				return fmt.Errorf("rotate session: %w", err)
			}
			out = Session{Token: token, ExpiresAt: r.ExpiresAt, UserID: r.UserID}
			return nil
		}
		c, err := q.OpenLoginCode(ctx, db.OpenLoginCodeParams{Address: addr, Now: now})
		if errors.Is(err, pgx.ErrNoRows) {
			fail = &apperr.Error{Status: http.StatusBadRequest, Code: "code_expired"}
			return nil
		} else if err != nil {
			return fmt.Errorf("open code: %w", err)
		}
		if int(c.Attempts) >= s.Cfg.MaxAttempts {
			fail = &apperr.Error{Status: http.StatusTooManyRequests, Code: "too_many_attempts"}
			return nil
		}
		if subtle.ConstantTimeCompare(c.CodeHash, codeHash(addr, in.Code)) != 1 {
			fail = &apperr.Error{Status: http.StatusBadRequest, Code: "invalid_code"}
			if err := q.BumpLoginCodeAttempts(ctx, c.ID); err != nil {
				return fmt.Errorf("bump attempts: %w", err)
			}
			return nil
		}
		if err := q.UseLoginCode(ctx, db.UseLoginCodeParams{Now: now, ID: c.ID}); err != nil {
			return fmt.Errorf("use code: %w", err)
		}
		userID, err := EnsureUser(ctx, q, in.To, messages.Locale(in.Locale))
		if err != nil {
			return err
		}
		token, err := NewToken()
		if err != nil {
			return err
		}
		sid, err := q.InsertSession(ctx, db.InsertSessionParams{UserID: userID, TokenHash: Hash(token), Client: in.Client,
			Now: now, ExpiresAt: now.Add(ttl)})
		if err != nil {
			return fmt.Errorf("insert session: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{Entity: "session", EntityID: audit.Ptr(sid), Action: "auth.login",
			Diff: map[string]any{"client": in.Client, "by": in.To.kind()}, ActorID: audit.Ptr(userID)}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		out = Session{Token: token, ExpiresAt: now.Add(ttl), UserID: userID}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusOK, verifyRecord{SessionID: sid}, now)
	})
	if err != nil {
		return Session{}, err
	}
	if fail != nil {
		return Session{}, fail
	}
	return out, nil
}

// EnsureUser returns the user of the address; the first sign-in creates it.
func EnsureUser(ctx context.Context, q *db.Queries, to Address, locale string) (uuid.UUID, error) {
	if to.Email != "" {
		if err := q.EnsureUserByEmail(ctx, db.EnsureUserByEmailParams{Email: to.Email, Locale: locale}); err != nil {
			return uuid.Nil, fmt.Errorf("ensure user: %w", err)
		}
		u, err := q.UserByEmail(ctx, to.Email)
		if err != nil {
			return uuid.Nil, fmt.Errorf("user: %w", err)
		}
		return u.ID, nil
	}
	if err := q.EnsureUser(ctx, db.EnsureUserParams{Phone: to.Phone, Locale: locale}); err != nil {
		return uuid.Nil, fmt.Errorf("ensure user: %w", err)
	}
	u, err := q.UserByPhone(ctx, to.Phone)
	if err != nil {
		return uuid.Nil, fmt.Errorf("user: %w", err)
	}
	return u.ID, nil
}

// Authenticate resolves a bearer token. ok is false for unknown, expired,
// revoked or too old sessions. Activity extends the session at most every
// Cfg.TouchEvery, never past created + MaxAge.
func (s *Service) Authenticate(ctx context.Context, token string) (p principal.Principal, ok bool, err error) {
	now := s.Now()
	q := db.New(s.Pool)
	r, err := q.ActiveSession(ctx, db.ActiveSessionParams{TokenHash: Hash(token), Now: now})
	if errors.Is(err, pgx.ErrNoRows) {
		return p, false, nil
	} else if err != nil {
		return p, false, fmt.Errorf("session: %w", err)
	}
	hard := r.CreatedAt.Add(s.Cfg.MaxAge)
	if !now.Before(hard) {
		return p, false, nil
	}
	if now.Sub(r.LastSeenAt) >= s.Cfg.TouchEvery {
		exp := now.Add(s.ttl(r.Client))
		if exp.After(hard) {
			exp = hard
		}
		if err := q.TouchSession(ctx, db.TouchSessionParams{Now: now, ExpiresAt: exp, ID: r.ID}); err != nil {
			s.log().Warn("touch session", "err", err)
		}
	}
	return principal.Principal{UserID: r.UserID, SessionID: r.ID}, true, nil
}

// Logout ends a session: its token stops authenticating at once and a
// repeated sign-in request can no longer renew it. Ending a session that
// is already over changes nothing and is not an error.
func (s *Service) Logout(ctx context.Context, userID, sessionID uuid.UUID) error {
	return pgx.BeginFunc(ctx, s.Pool, func(tx pgx.Tx) error {
		now := s.Now()
		n, err := db.New(tx).RevokeSession(ctx, db.RevokeSessionParams{Now: &now, ID: sessionID, UserID: userID})
		if err != nil {
			return fmt.Errorf("revoke session: %w", err)
		}
		if n == 0 {
			return nil
		}
		if err := audit.Record(ctx, tx, audit.Event{Entity: "session", EntityID: audit.Ptr(sessionID), Action: "auth.logout",
			ActorID: audit.Ptr(userID)}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		return nil
	})
}

// Me is the signed-in user with global and workspace roles.
type Me struct {
	ID         uuid.UUID
	Phone      string
	Email      string // empty when the user signs in by phone only
	Name       string
	Locale     string
	Roles      []string
	Workspaces []db.MyWorkspacesRow
}

// Me loads the user; workspaces are read under row-level security.
func (s *Service) Me(ctx context.Context, userID uuid.UUID) (Me, error) {
	q := db.New(s.Pool)
	u, err := q.UserByID(ctx, userID)
	if err != nil {
		return Me{}, fmt.Errorf("user: %w", err)
	}
	roles, err := q.UserRoles(ctx, userID)
	if err != nil {
		return Me{}, fmt.Errorf("roles: %w", err)
	}
	m := Me{ID: u.ID, Phone: u.Phone, Email: u.Email, Name: u.Name, Locale: u.Locale, Roles: roles}
	err = app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		m.Workspaces, err = db.New(tx).MyWorkspaces(ctx)
		return err
	})
	if err != nil {
		return Me{}, fmt.Errorf("workspaces: %w", err)
	}
	return m, nil
}

func (s *Service) log() *slog.Logger {
	if s.Log != nil {
		return s.Log
	}
	return slog.Default()
}

func (s *Service) ttl(client string) time.Duration {
	if client == "mobile" {
		return s.Cfg.MobileTTL
	}
	return s.Cfg.WebTTL
}

func seconds(d time.Duration) int { return int(math.Ceil(d.Seconds())) }
