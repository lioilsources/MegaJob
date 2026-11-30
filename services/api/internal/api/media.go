package api

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"net/http"
	"time"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/craft"
)

// maxBody bounds every request body: a photo and its form fields.
const maxBody = craft.MaxPhotoBytes + 1<<20

// UploadMedia implements POST /v1/shifts/{shift}/media.
func (s *Server) UploadMedia(ctx context.Context, req gen.UploadMediaRequestObject) (gen.UploadMediaResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UploadMediaResponseObject, error) {
		return gen.UploadMediadefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	var p craft.Photo
	var seen struct{ file, kind, at bool }
	for {
		part, err := req.Body.NextPart()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return fail(bodyProblem(err))
		}
		switch part.FormName() {
		case "file":
			b, err := io.ReadAll(io.LimitReader(part, craft.MaxPhotoBytes+1))
			if err != nil {
				return fail(bodyProblem(err))
			}
			p.Body, seen.file = b, true
		case "kind":
			b, _ := io.ReadAll(io.LimitReader(part, 64))
			p.Kind, seen.kind = string(bytes.TrimSpace(b)), true
		case "captured_at":
			b, _ := io.ReadAll(io.LimitReader(part, 64))
			t, err := time.Parse(time.RFC3339Nano, string(bytes.TrimSpace(b)))
			if err != nil {
				return fail(problem(http.StatusBadRequest, "invalid_captured_at", ""))
			}
			p.CapturedAt, seen.at = t, true
		}
		_ = part.Close()
	}
	if !seen.file || !seen.kind || !seen.at {
		return fail(problem(http.StatusBadRequest, "file_required", ""))
	}
	x, err := s.Craft.UploadMedia(ctx, uid, req.Shift, req.Params.IdempotencyKey, p)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UploadMedia200JSONResponse{Id: x.ID, ShiftId: x.ShiftID, Kind: gen.MediaKind(x.Kind),
		CapturedAt: x.CapturedAt, ReceivedAt: x.ReceivedAt, Sha256: x.SHA256, Phash: hash(x.PHash),
		Width: x.Width, Height: x.Height, Bytes: x.Bytes, LateSync: x.LateSync}, nil
}

// ListProjectMedia implements GET /v1/w/{ws}/projects/{project}/media.
func (s *Server) ListProjectMedia(ctx context.Context, req gen.ListProjectMediaRequestObject) (gen.ListProjectMediaResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListProjectMediaResponseObject, error) {
		return gen.ListProjectMediadefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Media.List(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListProjectMedia200JSONResponse, 0, len(xs))
	for _, x := range xs {
		it := gen.ProjectMedia{Id: x.ID, ShiftId: x.ShiftID, Kind: gen.MediaKind(x.Kind), CapturedAt: x.CapturedAt,
			ReceivedAt: x.ReceivedAt, Sha256: x.SHA256, Phash: hash(x.PHash), LateSync: x.LateSync,
			MemberName: x.MemberName}
		if m := x.Match; m != nil {
			it.Match = &gen.MediaMatch{Kind: gen.MediaMatchKind(m.Kind), SameWorkspace: m.SameWorkspace,
				ProjectId: m.ProjectID, ProjectTitle: m.ProjectTitle, CapturedAt: m.CapturedAt}
		}
		out = append(out, it)
	}
	return out, nil
}

// GetMediaContent implements GET /v1/w/{ws}/media/{media}/content.
func (s *Server) GetMediaContent(ctx context.Context, req gen.GetMediaContentRequestObject) (gen.GetMediaContentResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetMediaContentResponseObject, error) {
		return gen.GetMediaContentdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	b, _, err := s.Media.Content(ctx, uid, req.Ws, req.Media)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.GetMediaContent200ImagejpegResponse{Body: bytes.NewReader(b), ContentLength: int64(len(b))}, nil
}

// bodyProblem answers a broken or oversized form.
func bodyProblem(err error) *gen.Problem {
	if _, ok := errors.AsType[*http.MaxBytesError](err); ok {
		return problem(http.StatusRequestEntityTooLarge, "file_too_large", "")
	}
	return problem(http.StatusBadRequest, "bad_request", "")
}

func hash(v uint64) string { return fmt.Sprintf("%016x", v) }
