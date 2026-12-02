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
	// TestLogins maps phones (E.164) to a fixed code that is never sent:
	// testers and the store review sign in without an SMS gateway.
	TestLogins map[string]string
}

// DefaultConfig is used by the API.
var DefaultConfig = Config{
	CodeTTL: 5 * time.Minute, ResendAfter: 30 * time.Second, MaxCodesPerHour: 5, MaxAttempts: 5,
	WebTTL: 14 * 24 * time.Hour, MobileTTL: 90 * 24 * time.Hour, MaxAge: 365 * 24 * time.Hour,
	TouchEvery: time.Hour,
}

// Service implements phone sign-in. Codes go out through Sender right away;
// the outbox worker takes over with increment 1.5.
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
	Phone       string `json:"phone"`
	ExpiresIn   int    `json:"expires_in"`
	ResendAfter int    `json:"resend_after"`
}

// RequestCode sends a sign-in code to phone. It does not reveal whether the
// number has an account.
func (s *Service) RequestCode(ctx context.Context, key, phoneIn, locale string) (Requested, error) {
	phone, err := NormalizePhone(phoneIn)
	if err != nil {
		return Requested{}, &apperr.Error{Status: http.StatusBadRequest, Code: "invalid_phone"}
	}
	locale = messages.Locale(locale)
	scope := "otp.request:" + phone
	reqHash := Hash(phone + "\x00" + locale)
	var out Requested
	err = pgx.BeginFunc(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &out); err != nil || replay {
			return err
		}
		now := s.Now()
		last, err := q.LastLoginCodeAt(ctx, phone)
		switch {
		case err == nil && now.Sub(last) < s.Cfg.ResendAfter:
			return &apperr.Error{Status: http.StatusTooManyRequests, Code: "resend_too_soon", RetryAfter: seconds(s.Cfg.ResendAfter - now.Sub(last))}
		case err != nil && !errors.Is(err, pgx.ErrNoRows):
			return fmt.Errorf("last code: %w", err)
		}
		n, err := q.CountLoginCodesSince(ctx, db.CountLoginCodesSinceParams{Phone: phone, Since: now.Add(-time.Hour)})
		if err != nil {
			return fmt.Errorf("count codes: %w", err)
		}
		if int(n) >= s.Cfg.MaxCodesPerHour {
			return &apperr.Error{Status: http.StatusTooManyRequests, Code: "too_many_codes", RetryAfter: 3600}
		}
		code, test := s.Cfg.TestLogins[phone]
		if !test {
			if code, err = s.NewCode(); err != nil {
				return err
			}
		}
		if err := q.ExpireOpenLoginCodes(ctx, db.ExpireOpenLoginCodesParams{Now: now, Phone: phone}); err != nil {
			return fmt.Errorf("expire codes: %w", err)
		}
		if err := q.InsertLoginCode(ctx, db.InsertLoginCodeParams{Phone: phone, CodeHash: codeHash(phone, code),
			CreatedAt: now, ExpiresAt: now.Add(s.Cfg.CodeTTL)}); err != nil {
			return fmt.Errorf("insert code: %w", err)
		}
		msg, err := s.Renderer.Render(notify.SMS, phone, locale, "login_code",
			map[string]any{"Code": code, "Minutes": int(s.Cfg.CodeTTL.Minutes())})
		if err != nil {
			return fmt.Errorf("render sms: %w", err)
		}
		// Sent before commit: if the SMS fails, no code is left behind.
		if test {
			s.log().Info("test login: code not sent")
		} else if err := s.Sender.Send(ctx, msg); err != nil {
			s.log().Error("send login code", "err", err)
			return &apperr.Error{Status: http.StatusServiceUnavailable, Code: "sms_unavailable"}
		}
		out = Requested{Phone: phone, ExpiresIn: seconds(s.Cfg.CodeTTL), ResendAfter: seconds(s.Cfg.ResendAfter)}
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusAccepted, out, now)
	})
	return out, err
}

// VerifyInput is a code verification.
type VerifyInput struct {
	Phone, Code, Client, Locale string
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
	phone, err := NormalizePhone(in.Phone)
	if err != nil {
		return Session{}, &apperr.Error{Status: http.StatusBadRequest, Code: "invalid_phone"}
	}
	ttl := s.ttl(in.Client)
	scope := "otp.verify:" + phone
	reqHash := Hash(phone + "\x00" + in.Code + "\x00" + in.Client)
	var out Session
	var fail *apperr.Error // committed failures (a wrong guess is counted)
	err = pgx.BeginFunc(ctx, s.Pool, func(tx pgx.Tx) error {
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
		c, err := q.OpenLoginCode(ctx, db.OpenLoginCodeParams{Phone: phone, Now: now})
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
		if subtle.ConstantTimeCompare(c.CodeHash, codeHash(phone, in.Code)) != 1 {
			fail = &apperr.Error{Status: http.StatusBadRequest, Code: "invalid_code"}
			if err := q.BumpLoginCodeAttempts(ctx, c.ID); err != nil {
				return fmt.Errorf("bump attempts: %w", err)
			}
			return nil
		}
		if err := q.UseLoginCode(ctx, db.UseLoginCodeParams{Now: now, ID: c.ID}); err != nil {
			return fmt.Errorf("use code: %w", err)
		}
		if err := q.EnsureUser(ctx, db.EnsureUserParams{Phone: phone, Locale: messages.Locale(in.Locale)}); err != nil {
			return fmt.Errorf("ensure user: %w", err)
		}
		u, err := q.UserByPhone(ctx, phone)
		if err != nil {
			return fmt.Errorf("user: %w", err)
		}
		token, err := NewToken()
		if err != nil {
			return err
		}
		sid, err := q.InsertSession(ctx, db.InsertSessionParams{UserID: u.ID, TokenHash: Hash(token), Client: in.Client,
			Now: now, ExpiresAt: now.Add(ttl)})
		if err != nil {
			return fmt.Errorf("insert session: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{Entity: "session", EntityID: audit.Ptr(sid), Action: "auth.login",
			Diff: map[string]any{"client": in.Client}, ActorID: audit.Ptr(u.ID)}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		out = Session{Token: token, ExpiresAt: now.Add(ttl), UserID: u.ID}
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

// Me is the signed-in user with global and workspace roles.
type Me struct {
	ID         uuid.UUID
	Phone      string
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
	m := Me{ID: u.ID, Phone: u.Phone, Name: u.Name, Locale: u.Locale, Roles: roles}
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
