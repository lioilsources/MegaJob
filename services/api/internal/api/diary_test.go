package api

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

// m4a is the head of an AAC recording in an MP4 container.
func m4a(n int) []byte {
	b := append([]byte("\x00\x00\x00\x18ftypM4A \x00\x00\x00\x00"), bytes.Repeat([]byte{byte(n)}, 64)...)
	return b
}

func (hs *harness) voice(token, shift, key, at string, file []byte) (int, map[string]any) {
	hs.t.Helper()
	var buf bytes.Buffer
	w := multipart.NewWriter(&buf)
	_ = w.WriteField("captured_at", at)
	_ = w.WriteField("duration_ms", "4200")
	f, _ := w.CreateFormFile("file", "note.m4a")
	_, _ = f.Write(file)
	_ = w.Close()
	req := httptest.NewRequest("POST", "/v1/shifts/"+shift+"/voice", &buf)
	req.Header.Set("Content-Type", w.FormDataContentType())
	req.Header.Set("Idempotency-Key", "test-key-"+key)
	req.Header.Set("Authorization", "Bearer "+token)
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	var out map[string]any
	if err := json.Unmarshal(rec.Body.Bytes(), &out); err != nil {
		hs.t.Fatalf("voice: %d %s", rec.Code, rec.Body)
	}
	return rec.Code, out
}

type fakeTranscriber struct {
	down  bool
	calls int
}

func (f *fakeTranscriber) Transcribe(_ context.Context, audio []byte, _ string) (string, error) {
	f.calls++
	if f.down {
		return "", errors.New("gateway down")
	}
	return fmt.Sprintf("Poznámka %d", audio[len(audio)-1]), nil
}

// Acceptance (1.8, A7): without two photos before, two after and the percent
// done the shift's entry does not close. A voice note is kept as sound at
// once and transcribed later; while the AI service is down nothing waits.
func TestDiary(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	ctx := context.Background()
	hs.now = time.Date(2026, 11, 2, 7, 0, 0, 0, time.UTC)
	at := func(d time.Duration) string { return hs.now.Add(d).Format(time.RFC3339) }
	job := hs.jobFor(coordA, wsA, "Koupelna")
	s1 := hs.offer(coordA, job, "dy-s1", provider, "2026-11-02", "07:30", "15:30")
	if st, _ := hs.do("POST", "/v1/shifts/"+s1+"/accept", "dy-acc", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	put := func(key string, body map[string]any) (int, map[string]any) {
		return hs.do("PUT", "/v1/shifts/"+s1+"/diary", key, crafts, body)
	}

	// A voice note is stored as sound at once.
	st, v := hs.voice(crafts, s1, "dy-v1", at(time.Minute), m4a(1))
	if st != http.StatusOK || v["transcript_status"] != "pending" || v["duration_ms"] != float64(4200) {
		t.Fatalf("A7 voice: %d %v", st, v)
	}
	if st, again := hs.voice(crafts, s1, "dy-v1", at(time.Minute), m4a(1)); st != http.StatusOK || again["id"] != v["id"] {
		t.Fatalf("voice retry: %d %v", st, again)
	}
	if st, body := hs.voice(crafts, s1, "dy-v2", at(time.Minute), []byte("not a recording at all")); st != http.StatusUnsupportedMediaType ||
		code(body) != "unsupported_media" {
		t.Fatalf("not audio: %d %v", st, body)
	}

	// An entry without the percent, then a newer note; an older retry changes nothing.
	hs.now = hs.now.Add(10 * time.Minute)
	if st, d := put("dy-1", map[string]any{"note": "Penetrace", "material": "Ceresit CT 17", "captured_at": at(0)}); st != http.StatusOK ||
		d["note"] != "Penetrace" || d["percent_done"] != nil || d["photos_before"] != float64(0) || len(d["voice_notes"].([]any)) != 1 {
		t.Fatalf("diary: %d %v", st, d)
	}
	if st, d := put("dy-2", map[string]any{"note": "Starší", "captured_at": at(-5 * time.Minute)}); st != http.StatusOK || d["note"] != "Penetrace" {
		t.Fatalf("older write: %d %v", st, d)
	}
	closeIt := func(key string, extra map[string]any) (int, map[string]any) {
		body := map[string]any{"close": true, "captured_at": at(0)}
		for k, x := range extra {
			body[k] = x
		}
		return put(key, body)
	}
	// A7: two photos before, one after: no.
	hs.now = hs.now.Add(8 * time.Hour)
	for i, kind := range []string{"before", "before", "after"} {
		if st, _ := hs.upload(crafts, s1, fmt.Sprintf("dy-p%d", i), kind, at(-time.Duration(3-i)*time.Hour), photo(t, i, 90)); st != http.StatusOK {
			t.Fatal(st)
		}
	}
	if st, body := closeIt("dy-3", map[string]any{"percent_done": 60}); st != http.StatusConflict || code(body) != "diary_incomplete" {
		t.Fatalf("A7 one photo after: %d %v", st, body)
	}
	if st, _ := hs.upload(crafts, s1, "dy-p3", "after", at(-5*time.Minute), photo(t, 3, 90)); st != http.StatusOK {
		t.Fatal(st)
	}
	// A7: the photos are there, the percent is not.
	if st, body := closeIt("dy-4", nil); st != http.StatusConflict || code(body) != "diary_incomplete" {
		t.Fatalf("A7 no percent: %d %v", st, body)
	}
	// The AI service is down: closing does not wait for the transcript.
	tr := &fakeTranscriber{down: true}
	if n, err := hs.craft.TranscribePending(ctx, tr, 5); err != nil || n != 0 || tr.calls != 1 {
		t.Fatalf("sweep while down: %d %v %d", n, err, tr.calls)
	}
	st, d := closeIt("dy-5", map[string]any{"percent_done": 60, "tasks_done": []string{"Penetrace"}})
	if st != http.StatusOK || d["closed_at"] == nil || d["percent_done"] != float64(60) || d["photos_after"] != float64(2) ||
		d["note"] != "Penetrace" || d["voice_notes"].([]any)[0].(map[string]any)["transcript_status"] != "pending" {
		t.Fatalf("A7 close: %d %v", st, d)
	}
	if st, again := closeIt("dy-5", map[string]any{"percent_done": 60, "tasks_done": []string{"Penetrace"}}); st != http.StatusOK || again["closed_at"] != d["closed_at"] {
		t.Fatalf("close retry: %d %v", st, again)
	}
	if st, body := put("dy-6", map[string]any{"percent_done": 90, "captured_at": at(time.Minute)}); st != http.StatusConflict || code(body) != "diary_closed" {
		t.Fatalf("closed entry changed: %d %v", st, body)
	}

	// The service is back: the note gets its transcript. A note that keeps
	// failing is given up after three tries, the recording stays.
	if st, _ := hs.voice(crafts, s1, "dy-v3", at(-time.Hour), m4a(3)); st != http.StatusOK {
		t.Fatal(st)
	}
	for range 2 {
		if _, err := hs.craft.TranscribePending(ctx, tr, 5); err != nil {
			t.Fatal(err)
		}
	}
	var statuses string
	if err := hs.pool.QueryRow(ctx, `SELECT string_agg(transcript_status, ',' ORDER BY captured_at) FROM voice_notes`).Scan(&statuses); err != nil ||
		statuses != "failed,pending" {
		t.Fatalf("statuses %q %v", statuses, err)
	}
	tr.down = false
	if n, err := hs.craft.TranscribePending(ctx, tr, 5); err != nil || n != 1 {
		t.Fatalf("sweep: %d %v", n, err)
	}

	// The coordinator reads the diary, hears the note and reads its transcript.
	got := hs.list(coordA, job+"/diary")
	if len(got) != 1 {
		t.Fatalf("diary list: %v", got)
	}
	e := got[0].(map[string]any)
	notes := e["voice_notes"].([]any)
	if e["percent_done"] != float64(60) || e["closed_at"] == nil || e["photos_before"] != float64(2) || len(notes) != 2 ||
		notes[0].(map[string]any)["transcript_status"] != "failed" || notes[1].(map[string]any)["transcript"] != "Poznámka 3" ||
		e["member_name"] == "" || e["planned_date"] != "2026-11-02" {
		t.Fatalf("coordinator's diary: %v", e)
	}
	id := notes[0].(map[string]any)["id"].(string)
	if st, b := hs.raw(coordA, "/v1/w/"+wsA+"/voice/"+id+"/content"); st != http.StatusOK || !bytes.Equal(b, m4a(1)) {
		t.Fatalf("voice content: %d", st)
	}
	if a := hs.auditActions(s1); !strings.Contains(a, "shift.voice") || !strings.Contains(a, "shift.diary") {
		t.Fatalf("audit: %s", a)
	}
}
