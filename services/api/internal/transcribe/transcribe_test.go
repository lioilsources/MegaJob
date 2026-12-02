package transcribe

import (
	"context"
	"io"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestClient(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/v1/audio/transcriptions" || r.Header.Get("Authorization") != "Bearer k" {
			http.Error(w, "no", http.StatusUnauthorized)
			return
		}
		f, _, err := r.FormFile("file")
		if err != nil || r.FormValue("model") != "whisper" || r.FormValue("language") != "cs" {
			http.Error(w, "bad form", http.StatusBadRequest)
			return
		}
		b, _ := io.ReadAll(f)
		if string(b) != "audio" {
			http.Error(w, "bad file", http.StatusBadRequest)
			return
		}
		_, _ = w.Write([]byte(`{"text": " Obklad hotový. "}`))
	}))
	defer srv.Close()
	c := &Client{BaseURL: srv.URL + "/v1/", APIKey: "k", Model: "whisper", Language: "cs", HTTP: srv.Client()}
	got, err := c.Transcribe(context.Background(), []byte("audio"), "audio/mp4")
	if err != nil || got != "Obklad hotový." {
		t.Fatalf("%q %v", got, err)
	}
	c.APIKey = "wrong"
	if _, err := c.Transcribe(context.Background(), []byte("audio"), "audio/mp4"); err == nil {
		t.Fatal("an error status passed")
	}
}
