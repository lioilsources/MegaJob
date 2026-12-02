package api

import (
	"bytes"
	"context"
	"net/http"
	"strconv"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/craft"
)

func toVoice(v craft.VoiceNote) gen.VoiceNote {
	return gen.VoiceNote{Id: v.ID, ShiftId: v.ShiftID, CapturedAt: v.CapturedAt, ReceivedAt: v.ReceivedAt,
		DurationMs: v.DurationMs, Bytes: v.Bytes, LateSync: v.LateSync,
		TranscriptStatus: gen.TranscriptStatus(v.TranscriptStatus), Transcript: v.Transcript}
}

func toDiary(d craft.Diary) gen.DiaryEntry {
	out := gen.DiaryEntry{ShiftId: d.ShiftID, PlannedDate: openapi_types.Date{Time: d.PlannedDate},
		MemberName: d.MemberName, PercentDone: d.PercentDone, Note: d.Note, Material: d.Material,
		TasksDone: d.TasksDone, CapturedAt: d.CapturedAt, ClosedAt: d.ClosedAt, PhotosBefore: d.PhotosBefore,
		PhotosAfter: d.PhotosAfter, VoiceNotes: make([]gen.VoiceNote, 0, len(d.VoiceNotes))}
	if out.TasksDone == nil {
		out.TasksDone = []string{}
	}
	for _, v := range d.VoiceNotes {
		out.VoiceNotes = append(out.VoiceNotes, toVoice(v))
	}
	return out
}

// UploadVoiceNote implements POST /v1/shifts/{shift}/voice.
func (s *Server) UploadVoiceNote(ctx context.Context, req gen.UploadVoiceNoteRequestObject) (gen.UploadVoiceNoteResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UploadVoiceNoteResponseObject, error) {
		return gen.UploadVoiceNotedefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	f, pr := readForm(req.Body, craft.MaxVoiceBytes)
	if pr != nil {
		return fail(pr)
	}
	v := craft.Voice{CapturedAt: f.at, Body: f.file}
	if d, ok := f.fields["duration_ms"]; ok && d != "" {
		n, err := strconv.Atoi(d)
		if err != nil {
			return fail(problem(http.StatusBadRequest, "invalid_duration", ""))
		}
		v.DurationMs = &n
	}
	x, err := s.Craft.UploadVoice(ctx, uid, req.Shift, req.Params.IdempotencyKey, v)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UploadVoiceNote200JSONResponse(toVoice(x)), nil
}

// WriteDiary implements PUT /v1/shifts/{shift}/diary.
func (s *Server) WriteDiary(ctx context.Context, req gen.WriteDiaryRequestObject) (gen.WriteDiaryResponseObject, error) {
	fail := func(p *gen.Problem) (gen.WriteDiaryResponseObject, error) {
		return gen.WriteDiarydefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	w := craft.DiaryWrite{PercentDone: b.PercentDone, Note: b.Note, Material: b.Material, CapturedAt: b.CapturedAt,
		Close: b.Close != nil && *b.Close}
	if b.TasksDone != nil {
		w.TasksDone = *b.TasksDone
	}
	x, err := s.Craft.WriteDiary(ctx, uid, req.Shift, req.Params.IdempotencyKey, w)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.WriteDiary200JSONResponse(toDiary(x)), nil
}

// ListDiary implements GET /v1/w/{ws}/projects/{project}/diary.
func (s *Server) ListDiary(ctx context.Context, req gen.ListDiaryRequestObject) (gen.ListDiaryResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListDiaryResponseObject, error) {
		return gen.ListDiarydefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	xs, err := s.Media.Diary(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListDiary200JSONResponse, 0, len(xs))
	for _, x := range xs {
		out = append(out, toDiary(x))
	}
	return out, nil
}

// GetVoiceContent implements GET /v1/w/{ws}/voice/{voice}/content.
func (s *Server) GetVoiceContent(ctx context.Context, req gen.GetVoiceContentRequestObject) (gen.GetVoiceContentResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetVoiceContentResponseObject, error) {
		return gen.GetVoiceContentdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	b, err := s.Media.Voice(ctx, uid, req.Ws, req.Voice)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.GetVoiceContent200Audiomp4Response{Body: bytes.NewReader(b), ContentLength: int64(len(b))}, nil
}
