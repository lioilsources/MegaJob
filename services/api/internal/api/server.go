// Package api implements the HTTP API generated from
// packages/contracts/openapi.yaml (strict server in ./gen).
package api

import (
	"context"
	"log/slog"
	"net/http"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"

	"github.com/lioilsources/megajob/services/api/internal/api/gen"
)

// Versions reports the applied migration versions (app, kit).
type Versions func(ctx context.Context) (app, kit int64, err error)

// Server implements gen.StrictServerInterface.
type Server struct {
	Version  string
	Versions Versions
	Log      *slog.Logger
}

var _ gen.StrictServerInterface = (*Server)(nil)

// Handler returns the routed HTTP handler.
func (s *Server) Handler() http.Handler {
	r := chi.NewRouter()
	r.Use(middleware.RequestID, middleware.Recoverer)
	gen.HandlerFromMux(gen.NewStrictHandler(s, nil), r)
	return r
}

// GetHealth implements GET /v1/health.
func (s *Server) GetHealth(ctx context.Context, _ gen.GetHealthRequestObject) (gen.GetHealthResponseObject, error) {
	app, kit, err := s.Versions(ctx)
	if err != nil {
		if s.Log != nil {
			s.Log.Warn("health: database", "err", err)
		}
		return gen.GetHealth503ApplicationProblemPlusJSONResponse{Type: "about:blank", Title: "Database unavailable",
			Status: http.StatusServiceUnavailable, Code: ptr("database_unavailable")}, nil
	}
	return gen.GetHealth200JSONResponse{Status: gen.Ok, Version: s.Version, SchemaVersion: app, KitSchemaVersion: kit}, nil
}

func ptr[T any](v T) *T { return &v }
