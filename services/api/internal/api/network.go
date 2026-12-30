package api

import (
	"context"

	"github.com/google/uuid"
	"github.com/lioilsources/ol1n_platform_kit/principal"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/network"
)

// caller returns the signed-in user, or the 401 problem.
func caller(ctx context.Context) (uuid.UUID, *gen.Problem) {
	p, ok := principal.From(ctx)
	if !ok {
		return uuid.Nil, unauthenticated
	}
	return p.UserID, nil
}

// writer is caller plus a valid Idempotency-Key.
func writer(ctx context.Context, key string) (uuid.UUID, *gen.Problem) {
	uid, p := caller(ctx)
	if p != nil {
		return uid, p
	}
	return uid, checkKey(key)
}

// ListTradeTags implements GET /v1/trade-tags.
func (s *Server) ListTradeTags(ctx context.Context, _ gen.ListTradeTagsRequestObject) (gen.ListTradeTagsResponseObject, error) {
	uid, pr := caller(ctx)
	if pr != nil {
		return gen.ListTradeTagsdefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	tags, err := s.Network.TradeTags(ctx, uid)
	if err != nil {
		return nil, err
	}
	out := make(gen.ListTradeTags200JSONResponse, 0, len(tags))
	for _, t := range tags {
		out = append(out, toTradeTag(t))
	}
	return out, nil
}

// CreateTradeTag implements POST /v1/trade-tags.
func (s *Server) CreateTradeTag(ctx context.Context, req gen.CreateTradeTagRequestObject) (gen.CreateTradeTagResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateTradeTagResponseObject, error) {
		return gen.CreateTradeTagdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	t, _, err := s.Network.AddTradeTag(ctx, uid, req.Body.WorkspaceId, req.Params.IdempotencyKey, req.Body.Label)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateTradeTag201JSONResponse(toTradeTag(t)), nil
}

func toTradeTag(t network.TradeTag) gen.TradeTag {
	return gen.TradeTag{Slug: t.Slug, Label: t.Label, Synonyms: t.Synonyms, WorkspaceId: t.WorkspaceID}
}

// SearchAddresses implements GET /v1/addresses.
func (s *Server) SearchAddresses(ctx context.Context, req gen.SearchAddressesRequestObject) (gen.SearchAddressesResponseObject, error) {
	fail := func(p *gen.Problem) (gen.SearchAddressesResponseObject, error) {
		return gen.SearchAddressesdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	if _, pr := caller(ctx); pr != nil {
		return fail(pr)
	}
	as, err := s.Network.SearchAddresses(ctx, req.Params.Q)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.SearchAddresses200JSONResponse, 0, len(as))
	for _, a := range as {
		out = append(out, gen.Address{RuianId: a.RuianID, Label: a.Label, Lat: a.Lat, Lon: a.Lon})
	}
	return out, nil
}

// ListNetwork implements GET /v1/w/{ws}/providers.
func (s *Server) ListNetwork(ctx context.Context, req gen.ListNetworkRequestObject) (gen.ListNetworkResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListNetworkResponseObject, error) {
		return gen.ListNetworkdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	es, err := s.Network.Network(ctx, uid, req.Ws)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListNetwork200JSONResponse, 0, len(es))
	for _, e := range es {
		out = append(out, toEntry(e))
	}
	return out, nil
}

// UpdateNetworkEntry implements PATCH /v1/w/{ws}/providers/{provider}.
func (s *Server) UpdateNetworkEntry(ctx context.Context, req gen.UpdateNetworkEntryRequestObject) (gen.UpdateNetworkEntryResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateNetworkEntryResponseObject, error) {
		return gen.UpdateNetworkEntrydefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	p := network.Patch{PrivateNote: b.PrivateNote, PrivateRating: i32(b.PrivateRating)}
	if b.Status != nil {
		st := string(*b.Status)
		p.Status = &st
	}
	if b.TradeTags != nil {
		p.TradeTags = *b.TradeTags
		if p.TradeTags == nil {
			p.TradeTags = []string{}
		}
	}
	e, err := s.Network.UpdateEntry(ctx, uid, req.Ws, req.Provider, p)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdateNetworkEntry200JSONResponse(toEntry(e)), nil
}

func toEntry(e network.Entry) gen.NetworkEntry {
	out := gen.NetworkEntry{ProviderId: e.ProviderID, Name: e.Name, Phone: e.Phone, Email: ptrIf(e.Email), Ico: e.Ico,
		Status: gen.NetworkStatus(e.Status), PrivateNote: e.PrivateNote, TradeTags: e.TradeTags, AddedAt: e.AddedAt}
	if e.PrivateRating != nil {
		out.PrivateRating = ptr(int(*e.PrivateRating))
	}
	return out
}

// ListSites implements GET /v1/w/{ws}/sites.
func (s *Server) ListSites(ctx context.Context, req gen.ListSitesRequestObject) (gen.ListSitesResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListSitesResponseObject, error) {
		return gen.ListSitesdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	ss, err := s.Network.Sites(ctx, uid, req.Ws)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListSites200JSONResponse, 0, len(ss))
	for _, x := range ss {
		out = append(out, toSite(x))
	}
	return out, nil
}

// CreateSite implements POST /v1/w/{ws}/sites.
func (s *Server) CreateSite(ctx context.Context, req gen.CreateSiteRequestObject) (gen.CreateSiteResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateSiteResponseObject, error) {
		return gen.CreateSitedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	in := network.SiteInput{RuianID: b.RuianId, AddressText: str(b.AddressText), Lat: b.Lat, Lon: b.Lon,
		GeofenceRadiusM: i32(b.GeofenceRadiusM), AccessNote: str(b.AccessNote), BuildingNote: str(b.BuildingNote)}
	x, err := s.Network.CreateSite(ctx, uid, req.Ws, req.Params.IdempotencyKey, in)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateSite201JSONResponse(toSite(x)), nil
}

// UpdateSite implements PATCH /v1/w/{ws}/sites/{site}.
func (s *Server) UpdateSite(ctx context.Context, req gen.UpdateSiteRequestObject) (gen.UpdateSiteResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateSiteResponseObject, error) {
		return gen.UpdateSitedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	x, err := s.Network.UpdateSite(ctx, uid, req.Ws, req.Site, network.SitePatch{GeofenceRadiusM: i32(b.GeofenceRadiusM),
		AccessNote: b.AccessNote, BuildingNote: b.BuildingNote})
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdateSite200JSONResponse(toSite(x)), nil
}

func toSite(x network.Site) gen.Site {
	return gen.Site{Id: x.ID, AddressText: x.AddressText, RuianId: x.RuianID, Lat: x.Lat, Lon: x.Lon,
		GeofenceRadiusM: int(x.GeofenceRadiusM), AccessNote: x.AccessNote, BuildingNote: x.BuildingNote}
}

func i32(p *int) *int32 {
	if p == nil {
		return nil
	}
	v := int32(*p)
	return &v
}

func str(p *string) string {
	if p == nil {
		return ""
	}
	return *p
}
