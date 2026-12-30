package api

import (
	"context"
	"time"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// ListProjects implements GET /v1/w/{ws}/projects.
func (s *Server) ListProjects(ctx context.Context, req gen.ListProjectsRequestObject) (gen.ListProjectsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListProjectsResponseObject, error) {
		return gen.ListProjectsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	ps, err := s.Projects.List(ctx, uid, req.Ws)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListProjects200JSONResponse, 0, len(ps))
	for _, p := range ps {
		out = append(out, toProject(p))
	}
	return out, nil
}

// CreateProject implements POST /v1/w/{ws}/projects.
func (s *Server) CreateProject(ctx context.Context, req gen.CreateProjectRequestObject) (gen.CreateProjectResponseObject, error) {
	fail := func(p *gen.Problem) (gen.CreateProjectResponseObject, error) {
		return gen.CreateProjectdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	p, err := s.Projects.Create(ctx, uid, req.Ws, req.Params.IdempotencyKey, projects.Input{SiteID: b.SiteId, Title: b.Title,
		StartsOn: fromDate(b.StartsOn), EndsOn: fromDate(b.EndsOn)})
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.CreateProject201JSONResponse(toProject(p)), nil
}

// GetProject implements GET /v1/w/{ws}/projects/{project}.
func (s *Server) GetProject(ctx context.Context, req gen.GetProjectRequestObject) (gen.GetProjectResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetProjectResponseObject, error) {
		return gen.GetProjectdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	p, err := s.Projects.Get(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.GetProject200JSONResponse(toProject(p)), nil
}

// UpdateProject implements PATCH /v1/w/{ws}/projects/{project}.
func (s *Server) UpdateProject(ctx context.Context, req gen.UpdateProjectRequestObject) (gen.UpdateProjectResponseObject, error) {
	fail := func(p *gen.Problem) (gen.UpdateProjectResponseObject, error) {
		return gen.UpdateProjectdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	patch := projects.Patch{SiteID: b.SiteId, Title: b.Title, StartsOn: fromDate(b.StartsOn), EndsOn: fromDate(b.EndsOn),
		ClearDates: b.ClearDates != nil && *b.ClearDates}
	if b.Status != nil {
		st := string(*b.Status)
		patch.Status = &st
	}
	p, err := s.Projects.Update(ctx, uid, req.Ws, req.Project, patch)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.UpdateProject200JSONResponse(toProject(p)), nil
}

// ListContacts implements GET /v1/w/{ws}/projects/{project}/contacts.
func (s *Server) ListContacts(ctx context.Context, req gen.ListContactsRequestObject) (gen.ListContactsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListContactsResponseObject, error) {
		return gen.ListContactsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	cs, err := s.Projects.Contacts(ctx, uid, req.Ws, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListContacts200JSONResponse, 0, len(cs))
	for _, c := range cs {
		out = append(out, gen.ProjectContact{UserId: c.UserID, Name: c.Name, Phone: c.Phone, Email: ptrIf(c.Email), Role: gen.ContactRole(c.Role),
			AddedAt: c.AddedAt, Notify: gen.ContactNotify{Presence: c.Notify["presence"],
				DailySummary: c.Notify["daily_summary"], Approvals: c.Notify["approvals"]}})
	}
	return out, nil
}

// InviteContact implements POST /v1/w/{ws}/projects/{project}/contacts.
func (s *Server) InviteContact(ctx context.Context, req gen.InviteContactRequestObject) (gen.InviteContactResponseObject, error) {
	fail := func(p *gen.Problem) (gen.InviteContactResponseObject, error) {
		return gen.InviteContactdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	b := req.Body
	project := req.Project
	in := workspaces.InviteInput{Kind: workspaces.KindCustomer, Phone: str(b.Phone), Email: str(b.Email), Locale: locale(b.Locale),
		ProjectID: &project, ContactRole: string(b.Role)}
	if b.Name != nil {
		in.Name = *b.Name
	}
	inv, err := s.Workspaces.CreateInvite(ctx, uid, req.Ws, req.Params.IdempotencyKey, in)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.InviteContact201JSONResponse(toInvite(inv)), nil
}

// RemoveContact implements DELETE /v1/w/{ws}/projects/{project}/contacts/{user}.
func (s *Server) RemoveContact(ctx context.Context, req gen.RemoveContactRequestObject) (gen.RemoveContactResponseObject, error) {
	fail := func(p *gen.Problem) (gen.RemoveContactResponseObject, error) {
		return gen.RemoveContactdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := writer(ctx, req.Params.IdempotencyKey)
	if pr != nil {
		return fail(pr)
	}
	if pr := s.problem(s.Projects.RemoveContact(ctx, uid, req.Ws, req.Project, req.User)); pr != nil {
		return fail(pr)
	}
	return gen.RemoveContact204Response{}, nil
}

// ListMyProjects implements GET /v1/projects.
func (s *Server) ListMyProjects(ctx context.Context, _ gen.ListMyProjectsRequestObject) (gen.ListMyProjectsResponseObject, error) {
	fail := func(p *gen.Problem) (gen.ListMyProjectsResponseObject, error) {
		return gen.ListMyProjectsdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	ps, err := s.Projects.Mine(ctx, uid)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	out := make(gen.ListMyProjects200JSONResponse, 0, len(ps))
	for _, p := range ps {
		out = append(out, toCustomerProject(p))
	}
	return out, nil
}

// GetMyProject implements GET /v1/projects/{project}.
func (s *Server) GetMyProject(ctx context.Context, req gen.GetMyProjectRequestObject) (gen.GetMyProjectResponseObject, error) {
	fail := func(p *gen.Problem) (gen.GetMyProjectResponseObject, error) {
		return gen.GetMyProjectdefaultApplicationProblemPlusJSONResponse{Body: *p, StatusCode: p.Status}, nil
	}
	uid, pr := caller(ctx)
	if pr != nil {
		return fail(pr)
	}
	p, err := s.Projects.MineOne(ctx, uid, req.Project)
	if pr := s.problem(err); pr != nil {
		return fail(pr)
	}
	return gen.GetMyProject200JSONResponse(toCustomerProject(p)), nil
}

func toProject(p projects.Project) gen.Project {
	return gen.Project{Id: p.ID, SiteId: p.SiteID, AddressText: p.AddressText, Title: p.Title,
		Status: gen.ProjectStatus(p.Status), StartsOn: toDate(p.StartsOn), EndsOn: toDate(p.EndsOn),
		Contacts: p.Contacts, CreatedAt: p.CreatedAt}
}

func toCustomerProject(p projects.CustomerProject) gen.CustomerProject {
	return gen.CustomerProject{Id: p.ID, Title: p.Title, Status: gen.ProjectStatus(p.Status), AddressText: p.AddressText,
		StartsOn: toDate(p.StartsOn), EndsOn: toDate(p.EndsOn), MyRole: gen.ContactRole(p.MyRole)}
}

func fromDate(d *openapi_types.Date) *time.Time {
	if d == nil {
		return nil
	}
	t := d.Time
	return &t
}

func toDate(t *time.Time) *openapi_types.Date {
	if t == nil {
		return nil
	}
	return &openapi_types.Date{Time: *t}
}
