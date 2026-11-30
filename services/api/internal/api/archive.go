package api

import (
	"context"
	"io"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
)

// ListAudit implements GET /v1/w/{ws}/audit.
func (s *Server) ListAudit(ctx context.Context, req gen.ListAuditRequestObject) (gen.ListAuditResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListAuditResponseObject, error) {
		return gen.ListAuditdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Archive.Audit(ctx, uid, req.Ws, req.Params.EntityId, req.Params.Before)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListAudit200JSONResponse, 0, len(xs))
	for _, x := range xs {
		e := gen.AuditEvent{Id: x.ID, OccurredAt: x.OccurredAt, ActorId: x.ActorID, Entity: x.Entity, EntityId: x.EntityID,
			Action: x.Action, Diff: x.Diff}
		if x.ActorName != "" {
			e.ActorName = &x.ActorName
		}
		out = append(out, e)
	}
	return out, nil
}

// ExportWorkspace implements GET /v1/w/{ws}/export. The data is read before
// the answer starts; the archive then streams.
func (s *Server) ExportWorkspace(ctx context.Context, req gen.ExportWorkspaceRequestObject) (gen.ExportWorkspaceResponseObject, error) {
	uid, pr := caller(ctx)
	if pr == nil {
		x, err := s.Archive.Export(ctx, uid, req.Ws)
		if pr = s.problem(err); pr == nil {
			r, w := io.Pipe()
			go func() { _ = w.CloseWithError(x.Write(ctx, w)) }()
			return gen.ExportWorkspace200ApplicationzipResponse{Body: r}, nil
		}
	}
	return gen.ExportWorkspacedefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
}
