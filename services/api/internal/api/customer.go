package api

import (
	"bytes"
	"context"
	"time"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/craft"
)

// ListMyProjectShifts implements GET /v1/projects/{project}/shifts.
func (s *Server) ListMyProjectShifts(ctx context.Context, req gen.ListMyProjectShiftsRequestObject) (gen.ListMyProjectShiftsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListMyProjectShiftsResponseObject, error) {
		return gen.ListMyProjectShiftsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	now := s.Media.Now().In(craft.Prague)
	today := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC)
	from, to := today.AddDate(0, 0, -30), today.AddDate(0, 0, 7)
	if req.Params.From != nil {
		from = req.Params.From.Time
	}
	if req.Params.To != nil {
		to = req.Params.To.Time
	}
	if to.Before(from) || to.Sub(from) > 366*24*time.Hour {
		return fail(problem(400, "invalid_range", ""))
	}
	xs, err := s.Media.CustomerShifts(ctx, uid, req.Project, from, to)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListMyProjectShifts200JSONResponse, 0, len(xs))
	for _, x := range xs {
		c := gen.CustomerShift{Id: x.ID, PlannedDate: openapi_types.Date{Time: x.PlannedDate}, WindowStart: x.WindowStart,
			WindowEnd: x.WindowEnd, MemberName: x.MemberName, NodeTitle: x.NodeTitle, Status: gen.ShiftStatus(x.Status),
			CheckInAt: x.CheckInAt, CheckInVerified: x.CheckInVerified, CheckOutAt: x.CheckOutAt,
			PercentDone: x.PercentDone, Note: x.Note, DiaryClosed: &x.DiaryClosed, Transcripts: x.Transcripts,
			Photos: make([]gen.CustomerPhoto, 0, len(x.Photos))}
		if x.TasksDone != nil {
			c.TasksDone = &x.TasksDone
		}
		for _, p := range x.Photos {
			c.Photos = append(c.Photos, gen.CustomerPhoto{Id: p.ID, Kind: gen.MediaKind(p.Kind), CapturedAt: p.CapturedAt})
		}
		out = append(out, c)
	}
	return out, nil
}

// GetMyProjectPhoto implements GET /v1/projects/{project}/media/{media}/content.
func (s *Server) GetMyProjectPhoto(ctx context.Context, req gen.GetMyProjectPhotoRequestObject) (gen.GetMyProjectPhotoResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetMyProjectPhotoResponseObject, error) {
		return gen.GetMyProjectPhotodefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	b, err := s.Media.CustomerPhotoContent(ctx, uid, req.Project, req.Media)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.GetMyProjectPhoto200ImagejpegResponse{Body: bytes.NewReader(b), ContentLength: int64(len(b))}, nil
}

// ListNotifications implements GET /v1/me/notifications.
func (s *Server) ListNotifications(ctx context.Context, _ gen.ListNotificationsRequestObject) (gen.ListNotificationsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListNotificationsResponseObject, error) {
		return gen.ListNotificationsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Inbox.List(ctx, uid)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListNotifications200JSONResponse, 0, len(xs))
	for _, x := range xs {
		out = append(out, gen.Notification{Id: x.ID, Type: x.Type, Payload: x.Payload, CreatedAt: x.CreatedAt, ReadAt: x.ReadAt})
	}
	return out, nil
}

// MarkNotificationsRead implements POST /v1/me/notifications/read.
func (s *Server) MarkNotificationsRead(ctx context.Context, req gen.MarkNotificationsReadRequestObject) (gen.MarkNotificationsReadResponseObject, error) {
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr == nil {
		pr = s.problem(s.Inbox.MarkRead(ctx, uid, req.Body.UpTo))
	}
	if pr != nil {
		return gen.MarkNotificationsReaddefaultApplicationProblemPlusJSONResponse{Body: *pr, StatusCode: pr.Status}, nil
	}
	return gen.MarkNotificationsRead204Response{}, nil
}
