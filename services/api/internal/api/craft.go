package api

import (
	"context"

	"github.com/google/uuid"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/craft"
)

// ListMyShifts implements GET /v1/shifts.
func (s *Server) ListMyShifts(ctx context.Context, req gen.ListMyShiftsRequestObject) (gen.ListMyShiftsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListMyShiftsResponseObject, error) {
		return gen.ListMyShiftsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Craft.Shifts(ctx, uid, fromDate(req.Params.From), fromDate(req.Params.To))
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListMyShifts200JSONResponse, 0, len(xs))
	for _, x := range xs {
		out = append(out, toCraftShift(x))
	}
	return out, nil
}

// step is accept, decline or release with its key check.
func (s *Server) step(ctx context.Context, key string, fn func(uid uuid.UUID) (craft.Shift, error)) (gen.CraftShift, *gen.Problem) {
	uid, pr := writer(ctx, key)
	if pr != nil {
		return gen.CraftShift{}, pr
	}
	x, err := fn(uid)
	if pr := s.problem(err); pr != nil {
		return gen.CraftShift{}, pr
	}
	return toCraftShift(x), nil
}

// AcceptShift implements POST /v1/shifts/{shift}/accept.
func (s *Server) AcceptShift(ctx context.Context, req gen.AcceptShiftRequestObject) (gen.AcceptShiftResponseObject, error) {
	out, pr := s.step(ctx, req.Params.IdempotencyKey, func(uid uuid.UUID) (craft.Shift, error) {
		return s.Craft.Accept(ctx, uid, req.Shift)
	})
	if pr != nil {
		return gen.AcceptShiftdefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	return gen.AcceptShift200JSONResponse(out), nil
}

// DeclineShift implements POST /v1/shifts/{shift}/decline.
func (s *Server) DeclineShift(ctx context.Context, req gen.DeclineShiftRequestObject) (gen.DeclineShiftResponseObject, error) {
	out, pr := s.step(ctx, req.Params.IdempotencyKey, func(uid uuid.UUID) (craft.Shift, error) {
		return s.Craft.Decline(ctx, uid, req.Shift)
	})
	if pr != nil {
		return gen.DeclineShiftdefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	return gen.DeclineShift200JSONResponse(out), nil
}

// ReleaseShift implements POST /v1/shifts/{shift}/release.
func (s *Server) ReleaseShift(ctx context.Context, req gen.ReleaseShiftRequestObject) (gen.ReleaseShiftResponseObject, error) {
	reason := ""
	if req.Body != nil {
		reason = str(req.Body.Reason)
	}
	out, pr := s.step(ctx, req.Params.IdempotencyKey, func(uid uuid.UUID) (craft.Shift, error) {
		return s.Craft.Release(ctx, uid, req.Shift, reason)
	})
	if pr != nil {
		return gen.ReleaseShiftdefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	return gen.ReleaseShift200JSONResponse(out), nil
}

// GetPrivacy implements GET /v1/me/privacy.
func (s *Server) GetPrivacy(ctx context.Context, _ gen.GetPrivacyRequestObject) (gen.GetPrivacyResponseObject, error) {
	uid, pr := caller(ctx)
	if pr != nil {
		return gen.GetPrivacydefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	p, err := s.Craft.Privacy(ctx, uid)
	if pr := s.problem(err); pr != nil {
		return gen.GetPrivacydefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	return gen.GetPrivacy200JSONResponse(toPrivacy(p)), nil
}

// UpdatePrivacy implements PATCH /v1/me/privacy.
func (s *Server) UpdatePrivacy(ctx context.Context, req gen.UpdatePrivacyRequestObject) (gen.UpdatePrivacyResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdatePrivacyResponseObject, error) {
		return gen.UpdatePrivacydefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	p, err := s.Craft.SetPrivacy(ctx, uid, req.Body.BusyVisibleToMyCoordinators, req.Body.ShareAvailabilityNetwork)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdatePrivacy200JSONResponse(toPrivacy(p)), nil
}

// ListProviderBusy implements GET /v1/w/{ws}/providers/{provider}/busy.
func (s *Server) ListProviderBusy(ctx context.Context, req gen.ListProviderBusyRequestObject) (gen.ListProviderBusyResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListProviderBusyResponseObject, error) {
		return gen.ListProviderBusydefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Craft.BusyElsewhere(ctx, uid, req.Ws, req.Provider, fromDate(req.Params.From), fromDate(req.Params.To))
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListProviderBusy200JSONResponse, 0, len(xs))
	for _, x := range xs {
		out = append(out, gen.BusySlot{PlannedDate: *toDate(&x.PlannedDate), WindowStart: x.WindowStart, WindowEnd: x.WindowEnd})
	}
	return out, nil
}

func toPrivacy(p craft.Privacy) gen.Privacy {
	return gen.Privacy{BusyVisibleToMyCoordinators: p.BusyVisible, ShareAvailabilityNetwork: p.ShareNetwork}
}

func toCraftShift(x craft.Shift) gen.CraftShift {
	out := gen.CraftShift{Id: x.ID, WorkspaceId: x.WorkspaceID, WorkspaceName: x.WorkspaceName, ProjectTitle: x.ProjectTitle,
		AddressText: x.AddressText, AccessNote: x.AccessNote, PlannedDate: *toDate(&x.PlannedDate),
		WindowStart: x.WindowStart, WindowEnd: x.WindowEnd, Kind: gen.ShiftKind(x.Kind), TaskSummary: x.TaskSummary,
		Tasks: x.Tasks, Status: gen.ShiftStatus(x.Status), FreezeAt: x.FreezeAt, FirmAt: x.FirmAt}
	if x.NodeTitle != "" {
		out.NodeTitle = ptr(x.NodeTitle)
	}
	if out.Tasks == nil {
		out.Tasks = []string{}
	}
	return out
}

// RecordPresence implements POST /v1/shifts/{shift}/presence. The body's
// coordinates go to the radius check and nowhere else (hard rule 1).
func (s *Server) RecordPresence(ctx context.Context, req gen.RecordPresenceRequestObject) (gen.RecordPresenceResponseObject, error) {
	fail := func(p *gen.Problem) (gen.RecordPresenceResponseObject, error) {
		return gen.RecordPresencedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	c := craft.Capture{Kind: string(b.Kind), Lat: b.Lat, Lon: b.Lon, AccuracyM: b.AccuracyM, CapturedAt: b.CapturedAt,
		MockLocation: b.MockLocation != nil && *b.MockLocation}
	x, err := s.Craft.Record(ctx, uid, req.Shift, req.Params.IdempotencyKey, c)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := gen.RecordPresence200JSONResponse{Id: x.ID, ShiftId: x.ShiftID, Kind: gen.PresenceKind(x.Kind),
		CapturedAt: x.CapturedAt, ReceivedAt: x.ReceivedAt, WithinGeofence: x.Within, AccuracyM: x.AccuracyM,
		LateSync: x.LateSync, MockLocation: x.MockLocation, AttestationOk: x.AttestationOK,
		ShiftStatus: gen.ShiftStatus(x.ShiftStatus)}
	if x.Bucket != nil {
		out.DistanceBucket = (*gen.DistanceBucket)(x.Bucket)
	}
	return out, nil
}
