package api

import (
	"bytes"
	"context"
	"errors"
	"net/http"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/export"
)

func lang(l *gen.Locale) string {
	if l == nil {
		return ""
	}
	return string(*l)
}

// pdf renders a built document; a missing renderer is a 503, not a 500.
func (s *Server) pdf(ctx context.Context, doc export.Doc, err error) ([]byte, *gen.Problem) {
	if err == nil {
		var b []byte
		if b, err = s.Export.Render(ctx, doc); err == nil {
			return b, nil
		}
	}
	if errors.Is(err, export.ErrNoTypst) {
		s.log().Error("export: typst missing")
		return nil, problem(http.StatusServiceUnavailable, "pdf_unavailable", "")
	}
	return nil, s.problem(err)
}

// ExportProjectPdf implements GET /v1/w/{ws}/projects/{project}/export.pdf.
func (s *Server) ExportProjectPdf(ctx context.Context, req gen.ExportProjectPdfRequestObject) (gen.ExportProjectPdfResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ExportProjectPdfResponseObject, error) {
		return gen.ExportProjectPdfdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	doc, err := s.Export.ForMember(ctx, uid, req.Ws, req.Project, lang(req.Params.Lang))
	b, pr := s.pdf(ctx, doc, err)
	if pr != nil {
		return fail(pr)
	}
	return gen.ExportProjectPdf200ApplicationpdfResponse{Body: bytes.NewReader(b), ContentLength: int64(len(b))}, nil
}

// ExportMyProjectPdf implements GET /v1/projects/{project}/export.pdf.
func (s *Server) ExportMyProjectPdf(ctx context.Context, req gen.ExportMyProjectPdfRequestObject) (gen.ExportMyProjectPdfResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ExportMyProjectPdfResponseObject, error) {
		return gen.ExportMyProjectPdfdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	doc, err := s.Export.ForContact(ctx, uid, req.Project, lang(req.Params.Lang))
	b, pr := s.pdf(ctx, doc, err)
	if pr != nil {
		return fail(pr)
	}
	return gen.ExportMyProjectPdf200ApplicationpdfResponse{Body: bytes.NewReader(b), ContentLength: int64(len(b))}, nil
}
