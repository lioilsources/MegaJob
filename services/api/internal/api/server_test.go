package api

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHealth(t *testing.T) {
	for _, tc := range []struct {
		name string
		err  error
		code int
	}{{"ok", nil, http.StatusOK}, {"db down", errors.New("down"), http.StatusServiceUnavailable}} {
		t.Run(tc.name, func(t *testing.T) {
			s := &Server{Version: "test", Versions: func(context.Context) (int64, int64, error) { return 1, 4, tc.err }}
			rec := httptest.NewRecorder()
			s.Handler().ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/v1/health", nil))
			if rec.Code != tc.code {
				t.Fatalf("status %d, want %d: %s", rec.Code, tc.code, rec.Body)
			}
			var body map[string]any
			if err := json.Unmarshal(rec.Body.Bytes(), &body); err != nil {
				t.Fatal(err)
			}
			if tc.err == nil && (body["schema_version"] != 1.0 || body["kit_schema_version"] != 4.0 || body["version"] != "test") {
				t.Fatalf("body %v", body)
			}
			if tc.err != nil && body["code"] != "database_unavailable" {
				t.Fatalf("problem %v", body)
			}
		})
	}
}
