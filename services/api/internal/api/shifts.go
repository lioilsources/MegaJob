package api

import (
	"context"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/shifts"
)

// ListShifts implements GET /v1/w/{ws}/projects/{project}/shifts.
func (s *Server) ListShifts(ctx context.Context, req gen.ListShiftsRequestObject) (gen.ListShiftsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListShiftsResponseObject, error) {
		return gen.ListShiftsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Shifts.List(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListShifts200JSONResponse, 0, len(xs))
	for _, x := range xs {
		out = append(out, toShift(x))
	}
	return out, nil
}

// CreateShift implements POST /v1/w/{ws}/projects/{project}/shifts.
func (s *Server) CreateShift(ctx context.Context, req gen.CreateShiftRequestObject) (gen.CreateShiftResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateShiftResponseObject, error) {
		return gen.CreateShiftdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	in := shifts.Input{NodeID: b.NodeId, ProviderID: b.ProviderId, MemberID: b.MemberId, PlannedDate: b.PlannedDate.Time,
		WindowStart: b.WindowStart, WindowEnd: b.WindowEnd, Kind: string(b.Kind), TaskSummary: str(b.TaskSummary)}
	if b.Tasks != nil {
		in.Tasks = *b.Tasks
	}
	x, err := s.Shifts.Create(ctx, uid, req.Ws, req.Project, req.Params.IdempotencyKey, in)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateShift201JSONResponse(toShift(x)), nil
}

// UpdateShift implements PATCH /v1/w/{ws}/projects/{project}/shifts/{shift}.
func (s *Server) UpdateShift(ctx context.Context, req gen.UpdateShiftRequestObject) (gen.UpdateShiftResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateShiftResponseObject, error) {
		return gen.UpdateShiftdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	p := shifts.Patch{NodeID: b.NodeId, ClearNode: b.ClearNode != nil && *b.ClearNode, ProviderID: b.ProviderId,
		MemberID: b.MemberId, PlannedDate: fromDate(b.PlannedDate), WindowStart: b.WindowStart, WindowEnd: b.WindowEnd,
		TaskSummary: b.TaskSummary, Cancel: b.Cancel != nil && *b.Cancel, Reason: str(b.Reason)}
	if b.Kind != nil {
		k := string(*b.Kind)
		p.Kind = &k
	}
	if b.Tasks != nil {
		p.Tasks = *b.Tasks
		if p.Tasks == nil {
			p.Tasks = []string{}
		}
	}
	x, err := s.Shifts.Update(ctx, uid, req.Ws, req.Project, req.Shift, p)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdateShift200JSONResponse(toShift(x)), nil
}

func toShift(x shifts.Shift) gen.Shift {
	out := gen.Shift{Id: x.ID, ProjectId: x.ProjectID, NodeId: x.NodeID, ProviderId: x.ProviderID, MemberId: x.MemberID,
		MemberName: x.MemberName, PlannedDate: *toDate(&x.PlannedDate), WindowStart: x.WindowStart, WindowEnd: x.WindowEnd,
		Kind: gen.ShiftKind(x.Kind), TaskSummary: x.TaskSummary, Tasks: x.Tasks, Status: gen.ShiftStatus(x.Status),
		FirmAt: x.FirmAt, ReleaseReason: x.ReleaseReason, CheckInAt: x.CheckInAt, CheckOutAt: x.CheckOutAt,
		CheckInVerified: x.CheckInVerified, CreatedAt: x.CreatedAt}
	if x.NodeTitle != "" {
		out.NodeTitle = ptr(x.NodeTitle)
	}
	if out.Tasks == nil {
		out.Tasks = []string{}
	}
	return out
}
