// Package network covers a workspace's craftsmen network, trades and job
// sites (increment 1.4a).
package network

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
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
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Service implements the network, trades and sites.
type Service struct {
	Pool *pgxpool.Pool
	Now  func() time.Time
}

// TradeTag is a trade.
type TradeTag struct {
	Slug        string     `json:"slug"`
	Label       string     `json:"label"`
	Synonyms    []string   `json:"synonyms"`
	WorkspaceID *uuid.UUID `json:"workspace_id,omitempty"`
}

// TradeTags lists global trades and those of the caller's workspaces.
func (s *Service) TradeTags(ctx context.Context, userID uuid.UUID) ([]TradeTag, error) {
	var out []TradeTag
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		rows, err := db.New(tx).ListTradeTags(ctx)
		for _, r := range rows {
			out = append(out, TradeTag{Slug: r.Slug, Label: r.LabelCs, Synonyms: r.Synonyms, WorkspaceID: r.CreatedByOrgID})
		}
		return err
	})
	return out, err
}

// AddTradeTag adds a workspace trade. A label equal to a visible trade or
// one of its synonyms (ignoring case and diacritics) returns that trade.
func (s *Service) AddTradeTag(ctx context.Context, userID, orgID uuid.UUID, key, label string) (TradeTag, bool, error) {
	label = strings.Join(strings.Fields(label), " ")
	if label == "" || len([]rune(label)) > 80 {
		return TradeTag{}, false, apperr.New(http.StatusBadRequest, "invalid_label")
	}
	scope := idem.UserScope(userID, "trade_tag.create:"+orgID.String())
	reqHash := auth.Hash(label)
	var out struct {
		Tag     TradeTag `json:"tag"`
		Created bool     `json:"created"`
	}
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, "trade_tags:"+orgID.String()); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &out); err != nil || replay {
			return err
		}
		tags, err := q.ListTradeTags(ctx)
		if err != nil {
			return fmt.Errorf("tags: %w", err)
		}
		want := fold(label)
		for _, t := range tags {
			if t.CreatedByOrgID != nil && *t.CreatedByOrgID != orgID {
				continue // another workspace of the same user keeps its own
			}
			match := fold(t.LabelCs) == want
			for _, syn := range t.Synonyms {
				match = match || fold(syn) == want
			}
			if match {
				out.Tag = TradeTag{Slug: t.Slug, Label: t.LabelCs, Synonyms: t.Synonyms, WorkspaceID: t.CreatedByOrgID}
				return idem.Remember(ctx, q, scope, key, reqHash, http.StatusOK, out, s.Now())
			}
		}
		// Workspace slugs carry the workspace and a hash of the label, so two
		// workspaces never collide and non-Latin labels still get a slug.
		h := sha256.Sum256([]byte(orgID.String() + "\x00" + want))
		slug := "w" + hex.EncodeToString(h[:4])
		if base := slugBase(label); base != "" {
			slug = base + "-" + slug
		}
		r, err := q.InsertTradeTag(ctx, db.InsertTradeTagParams{Slug: slug, LabelCs: label, OrgID: &orgID})
		if err != nil {
			return fmt.Errorf("insert tag: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "trade_tag", Action: "trade_tag.create",
			Diff: map[string]any{"slug": slug, "label": label}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		out.Tag = TradeTag{Slug: r.Slug, Label: r.LabelCs, Synonyms: r.Synonyms, WorkspaceID: r.CreatedByOrgID}
		out.Created = true
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, out, s.Now())
	})
	return out.Tag, out.Created, err
}

// Entry is a craftsman in the workspace's network.
type Entry struct {
	ProviderID    uuid.UUID
	Name, Phone   string
	Email         string // set when the craftsman signs in by e-mail
	Ico           *string
	Status        string
	PrivateNote   string
	PrivateRating *int32
	TradeTags     []string
	AddedAt       time.Time
}

func entry(r db.ListNetworkRow) Entry {
	name := r.LeadName
	if name == "" {
		name = r.LegalName
	}
	return Entry{ProviderID: r.ProviderID, Name: name, Phone: r.LeadPhone, Email: r.LeadEmail, Ico: r.Ico, Status: r.Status,
		PrivateNote: r.PrivateNote, PrivateRating: r.PrivateRating, TradeTags: r.TradeTags, AddedAt: r.AddedAt}
}

// Network lists the workspace's craftsmen (any member may read it).
func (s *Service) Network(ctx context.Context, userID, orgID uuid.UUID) ([]Entry, error) {
	var out []Entry
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		rows, err := q.ListNetwork(ctx, orgID)
		for _, r := range rows {
			out = append(out, entry(r))
		}
		return err
	})
	return out, err
}

// Patch changes the workspace's view of a craftsman.
type Patch struct {
	Status        *string
	PrivateNote   *string
	PrivateRating *int32 // 0 clears
	TradeTags     []string
}

// UpdateEntry applies p; trades must be visible to the workspace.
func (s *Service) UpdateEntry(ctx context.Context, userID, orgID, providerID uuid.UUID, p Patch) (Entry, error) {
	if p.PrivateRating != nil && (*p.PrivateRating < 0 || *p.PrivateRating > 5) {
		return Entry{}, apperr.New(http.StatusBadRequest, "invalid_rating")
	}
	if p.Status != nil && *p.Status != "invited" && *p.Status != "active" && *p.Status != "archived" {
		return Entry{}, apperr.New(http.StatusBadRequest, "invalid_status")
	}
	var out Entry
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if p.TradeTags != nil {
			p.TradeTags = dedupe(p.TradeTags)
			found, err := q.VisibleTradeTagsIn(ctx, db.VisibleTradeTagsInParams{Slugs: p.TradeTags, OrgID: &orgID})
			if err != nil {
				return fmt.Errorf("tags: %w", err)
			}
			if len(found) != len(p.TradeTags) {
				return apperr.New(http.StatusBadRequest, "unknown_trade_tag")
			}
		}
		params := db.UpdateNetworkEntryParams{Status: p.Status, PrivateNote: p.PrivateNote, TradeTags: p.TradeTags,
			OrgID: orgID, ProviderID: providerID}
		if p.PrivateRating != nil {
			if *p.PrivateRating == 0 {
				params.ClearRating = true
			} else {
				params.PrivateRating = p.PrivateRating
			}
		}
		if _, err := q.UpdateNetworkEntry(ctx, params); errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("update: %w", err)
		}
		// The private note stays out of the audit diff; only that it changed.
		diff := map[string]any{"status": p.Status, "private_rating": p.PrivateRating, "trade_tags": p.TradeTags,
			"private_note_changed": p.PrivateNote != nil}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "workspace_provider", EntityID: &providerID,
			Action: "network.update", Diff: diff}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		rows, err := q.ListNetwork(ctx, orgID)
		for _, r := range rows {
			if r.ProviderID == providerID {
				out = entry(r)
			}
		}
		return err
	})
	return out, err
}

func dedupe(in []string) []string {
	seen := map[string]bool{}
	out := []string{}
	for _, s := range in {
		if !seen[s] {
			seen[s] = true
			out = append(out, s)
		}
	}
	return out
}

// Address is a RÚIAN address point.
type Address struct {
	RuianID  int64
	Label    string
	Lat, Lon float64
}

// SearchAddresses finds up to 10 RÚIAN addresses containing every word of
// q (ignoring case and diacritics). RÚIAN is public data.
func (s *Service) SearchAddresses(ctx context.Context, q string) ([]Address, error) {
	q = strings.TrimSpace(q)
	if len([]rune(q)) < 3 || len([]rune(q)) > 100 {
		return nil, apperr.New(http.StatusBadRequest, "invalid_query")
	}
	rows, err := s.Pool.Query(ctx, `
		WITH w AS (SELECT '%' || x || '%' AS pat FROM unnest(string_to_array(lower(unaccent($1)), ' ')) x WHERE x <> '')
		SELECT id, label, ST_Y(location::geometry), ST_X(location::geometry) FROM ruian_places
		WHERE search LIKE ALL (SELECT pat FROM w)
		ORDER BY similarity(search, lower(unaccent($1))) DESC, label LIMIT 10`, q)
	if err != nil {
		return nil, fmt.Errorf("search addresses: %w", err)
	}
	out, err := pgx.CollectRows(rows, func(r pgx.CollectableRow) (Address, error) {
		var a Address
		return a, r.Scan(&a.RuianID, &a.Label, &a.Lat, &a.Lon)
	})
	if err != nil {
		return nil, fmt.Errorf("search addresses: %w", err)
	}
	return out, nil
}

// Site is a job site.
type Site struct {
	ID                       uuid.UUID
	AddressText              string
	RuianID                  *int64
	Lat                      float64
	Lon                      float64
	GeofenceRadiusM          int32
	AccessNote, BuildingNote string
}

func site(r db.GetSiteRow) Site {
	return Site{ID: r.ID, AddressText: r.AddressText, RuianID: r.RuianID, Lat: r.Lat, Lon: r.Lon,
		GeofenceRadiusM: r.GeofenceRadiusM, AccessNote: r.AccessNote, BuildingNote: r.BuildingNote}
}

// Sites lists the workspace's sites.
func (s *Service) Sites(ctx context.Context, userID, orgID uuid.UUID) ([]Site, error) {
	var out []Site
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		rows, err := q.ListSites(ctx, orgID)
		for _, r := range rows {
			out = append(out, site(db.GetSiteRow(r)))
		}
		return err
	})
	return out, err
}

// SiteInput creates a site from a RÚIAN address or from text and a point.
type SiteInput struct {
	RuianID                  *int64
	AddressText              string
	Lat, Lon                 *float64
	GeofenceRadiusM          *int32
	AccessNote, BuildingNote string
}

type siteRecord struct {
	ID uuid.UUID `json:"id"`
}

// CreateSite adds a site.
func (s *Service) CreateSite(ctx context.Context, userID, orgID uuid.UUID, key string, in SiteInput) (Site, error) {
	radius := int32(150)
	if in.GeofenceRadiusM != nil {
		radius = *in.GeofenceRadiusM
	}
	if radius < 30 || radius > 2000 {
		return Site{}, apperr.New(http.StatusBadRequest, "invalid_geofence_radius")
	}
	scope := idem.UserScope(userID, "site.create:"+orgID.String())
	reqHash := auth.Hash(fmt.Sprintf("%v|%s|%v|%v|%d|%s|%s", deref(in.RuianID), in.AddressText, derefF(in.Lat), derefF(in.Lon),
		radius, in.AccessNote, in.BuildingNote))
	var out Site
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if err := q.XactLock(ctx, scope); err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		var rec siteRecord
		if replay, err := idem.Replayed(ctx, q, scope, key, reqHash, &rec); err != nil {
			return err
		} else if replay {
			r, err := q.GetSite(ctx, db.GetSiteParams{OrgID: orgID, ID: rec.ID})
			out = site(r)
			return err
		}
		addr := strings.TrimSpace(in.AddressText)
		var lat, lon float64
		switch {
		case in.RuianID != nil:
			var label string
			err := tx.QueryRow(ctx, `SELECT label, ST_Y(location::geometry), ST_X(location::geometry)
				FROM ruian_places WHERE id = $1`, *in.RuianID).Scan(&label, &lat, &lon)
			if errors.Is(err, pgx.ErrNoRows) {
				return apperr.New(http.StatusBadRequest, "unknown_ruian_id")
			} else if err != nil {
				return fmt.Errorf("ruian: %w", err)
			}
			if addr == "" {
				addr = label
			}
		case in.Lat != nil && in.Lon != nil && addr != "":
			lat, lon = *in.Lat, *in.Lon
			if lat < -90 || lat > 90 || lon < -180 || lon > 180 {
				return apperr.New(http.StatusBadRequest, "invalid_point")
			}
		default:
			return apperr.New(http.StatusBadRequest, "location_required")
		}
		if len([]rune(addr)) > 300 {
			return apperr.New(http.StatusBadRequest, "invalid_address")
		}
		id, err := q.InsertSite(ctx, db.InsertSiteParams{OrgID: orgID, AddressText: addr, RuianID: in.RuianID, Lon: lon, Lat: lat,
			GeofenceRadiusM: radius, AccessNote: in.AccessNote, BuildingNote: in.BuildingNote})
		if err != nil {
			return fmt.Errorf("insert site: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "site", EntityID: &id, Action: "site.create",
			Diff: map[string]any{"address_text": addr, "ruian_id": in.RuianID, "geofence_radius_m": radius}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		r, err := q.GetSite(ctx, db.GetSiteParams{OrgID: orgID, ID: id})
		if err != nil {
			return fmt.Errorf("site: %w", err)
		}
		out = site(r)
		return idem.Remember(ctx, q, scope, key, reqHash, http.StatusCreated, siteRecord{ID: id}, s.Now())
	})
	return out, err
}

// SitePatch changes a site.
type SitePatch struct {
	GeofenceRadiusM          *int32
	AccessNote, BuildingNote *string
}

// UpdateSite applies p.
func (s *Service) UpdateSite(ctx context.Context, userID, orgID, siteID uuid.UUID, p SitePatch) (Site, error) {
	if r := p.GeofenceRadiusM; r != nil && (*r < 30 || *r > 2000) {
		return Site{}, apperr.New(http.StatusBadRequest, "invalid_geofence_radius")
	}
	var out Site
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.ManagerRole(ctx, q, orgID); err != nil {
			return err
		}
		if _, err := q.UpdateSite(ctx, db.UpdateSiteParams{GeofenceRadiusM: p.GeofenceRadiusM, AccessNote: p.AccessNote,
			BuildingNote: p.BuildingNote, OrgID: orgID, ID: siteID}); errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("update site: %w", err)
		}
		if err := audit.Record(ctx, tx, audit.Event{OrgID: &orgID, Entity: "site", EntityID: &siteID, Action: "site.update",
			Diff: map[string]any{"geofence_radius_m": p.GeofenceRadiusM, "access_note": p.AccessNote, "building_note": p.BuildingNote}}); err != nil {
			return fmt.Errorf("audit: %w", err)
		}
		r, err := q.GetSite(ctx, db.GetSiteParams{OrgID: orgID, ID: siteID})
		out = site(r)
		return err
	})
	return out, err
}

func deref(p *int64) any {
	if p == nil {
		return nil
	}
	return *p
}

func derefF(p *float64) any {
	if p == nil {
		return nil
	}
	return *p
}
