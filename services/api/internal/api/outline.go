package api

import (
	"context"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/outline"
)

// ListNodes implements GET /v1/w/{ws}/projects/{project}/nodes.
func (s *Server) ListNodes(ctx context.Context, req gen.ListNodesRequestObject) (gen.ListNodesResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListNodesResponseObject, error) {
		return gen.ListNodesdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	ns, err := s.Outline.List(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListNodes200JSONResponse, 0, len(ns))
	for _, n := range ns {
		out = append(out, toNode(n))
	}
	return out, nil
}

// CreateNode implements POST /v1/w/{ws}/projects/{project}/nodes.
func (s *Server) CreateNode(ctx context.Context, req gen.CreateNodeRequestObject) (gen.CreateNodeResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateNodeResponseObject, error) {
		return gen.CreateNodedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	in := outline.Input{ParentID: b.ParentId, Kind: string(b.Kind), Title: b.Title, Position: b.Position,
		PlannedStart: fromDate(b.PlannedStart), PlannedEnd: fromDate(b.PlannedEnd)}
	if b.TradeTags != nil {
		in.TradeTags = *b.TradeTags
	}
	n, err := s.Outline.Create(ctx, uid, req.Ws, req.Project, req.Params.IdempotencyKey, in)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateNode201JSONResponse(toNode(n)), nil
}

// UpdateNode implements PATCH /v1/w/{ws}/projects/{project}/nodes/{node}.
func (s *Server) UpdateNode(ctx context.Context, req gen.UpdateNodeRequestObject) (gen.UpdateNodeResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateNodeResponseObject, error) {
		return gen.UpdateNodedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	p := outline.Patch{Title: b.Title, PlannedStart: fromDate(b.PlannedStart), PlannedEnd: fromDate(b.PlannedEnd),
		ClearDates: b.ClearDates != nil && *b.ClearDates, DelegatedProviderID: b.DelegatedProviderId,
		ClearDelegation: b.ClearDelegation != nil && *b.ClearDelegation}
	if b.Kind != nil {
		k := string(*b.Kind)
		p.Kind = &k
	}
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
	n, err := s.Outline.Update(ctx, uid, req.Ws, req.Project, req.Node, p)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdateNode200JSONResponse(toNode(n)), nil
}

// DeleteNode implements DELETE /v1/w/{ws}/projects/{project}/nodes/{node}.
func (s *Server) DeleteNode(ctx context.Context, req gen.DeleteNodeRequestObject) (gen.DeleteNodeResponseObject, error) {
	fail := func(p *gen.Problem) (gen.DeleteNodeResponseObject, error) {
		return gen.DeleteNodedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	if pr := s.problem(s.Outline.Delete(ctx, uid, req.Ws, req.Project, req.Node)); pr != nil {
		return fail(pr)
	}
	return gen.DeleteNode204Response{}, nil
}

// MoveNode implements POST /v1/w/{ws}/projects/{project}/nodes/{node}/move.
func (s *Server) MoveNode(ctx context.Context, req gen.MoveNodeRequestObject) (gen.MoveNodeResponseObject, error) {
	fail := func(p *gen.Problem) (gen.MoveNodeResponseObject, error) {
		return gen.MoveNodedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	n, err := s.Outline.Move(ctx, uid, req.Ws, req.Project, req.Node, req.Body.ParentId, req.Body.Position)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.MoveNode200JSONResponse(toNode(n)), nil
}

// GetMyOutline implements GET /v1/projects/{project}/outline.
func (s *Server) GetMyOutline(ctx context.Context, req gen.GetMyOutlineRequestObject) (gen.GetMyOutlineResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetMyOutlineResponseObject, error) {
		return gen.GetMyOutlinedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	ns, err := s.Outline.Outline(ctx, uid, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.GetMyOutline200JSONResponse, 0, len(ns))
	for _, n := range ns {
		out = append(out, gen.OutlineNode{Id: n.ID, ParentId: n.ParentID, Kind: gen.NodeKind(n.Kind), Title: n.Title,
			Position: n.Position, Status: gen.NodeStatus(n.Status), PlannedStart: toDate(n.PlannedStart),
			PlannedEnd: toDate(n.PlannedEnd)})
	}
	return out, nil
}

func toNode(n outline.Node) gen.Node {
	return gen.Node{Id: n.ID, ParentId: n.ParentID, Kind: gen.NodeKind(n.Kind), Title: n.Title, TradeTags: n.TradeTags,
		Position: n.Position, Status: gen.NodeStatus(n.Status), PlannedStart: toDate(n.PlannedStart),
		PlannedEnd: toDate(n.PlannedEnd), DelegatedProviderId: n.DelegatedProviderID, Editable: n.Editable}
}
