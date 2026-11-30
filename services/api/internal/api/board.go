package api

import (
	"context"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
)

// GetBoard implements GET /v1/w/{ws}/board.
func (s *Server) GetBoard(ctx context.Context, req gen.GetBoardRequestObject) (gen.GetBoardResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetBoardResponseObject, error) {
		return gen.GetBoarddefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	day := s.Board.Today()
	if req.Params.Day != nil {
		day = req.Params.Day.Time
	}
	b, err := s.Board.Get(ctx, uid, req.Ws, day)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := gen.GetBoard200JSONResponse{Day: openapi_types.Date{Time: b.Day}, Shifts: make([]gen.BoardShift, 0, len(b.Shifts)),
		Alerts: make([]gen.Notification, 0, len(b.Alerts))}
	for _, x := range b.Shifts {
		out.Shifts = append(out.Shifts, gen.BoardShift{Id: x.ID, ProjectId: x.ProjectID, ProjectTitle: x.ProjectTitle,
			WindowStart: x.WindowStart, WindowEnd: x.WindowEnd, MemberName: x.MemberName, NodeTitle: x.NodeTitle,
			Status: gen.ShiftStatus(x.Status), CheckInAt: x.CheckInAt, CheckInVerified: x.CheckInVerified,
			CheckOutAt: x.CheckOutAt, Late: x.Late, PercentDone: x.PercentDone, DiaryClosed: x.DiaryClosed,
			PhotosBefore: x.PhotosBefore, PhotosAfter: x.PhotosAfter})
	}
	for _, n := range b.Alerts {
		out.Alerts = append(out.Alerts, gen.Notification{Id: n.ID, Type: n.Type, Payload: n.Payload, CreatedAt: n.CreatedAt,
			ReadAt: n.ReadAt})
	}
	return out, nil
}
