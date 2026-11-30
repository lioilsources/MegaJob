package api

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"image"
	"image/color"
	"image/jpeg"
	"image/png"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

// photo draws a test picture; seed changes the scene, quality the bytes.
func photo(t *testing.T, seed, quality int) []byte {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, 320, 240))
	for y := range 240 {
		for x := range 320 {
			v := uint8((x*(seed+1) + y*(3-seed%3)*2 + (x/40)*seed*37) % 256)
			img.Set(x, y, color.RGBA{v, v / 2, 255 - v, 255})
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: quality}); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

// upload sends a photo as the app does: a multipart form.
func (hs *harness) upload(token, shift, key, kind, at string, file []byte) (int, map[string]any) {
	hs.t.Helper()
	var buf bytes.Buffer
	w := multipart.NewWriter(&buf)
	_ = w.WriteField("kind", kind)
	_ = w.WriteField("captured_at", at)
	f, _ := w.CreateFormFile("file", "photo.jpg")
	_, _ = f.Write(file)
	_ = w.Close()
	req := httptest.NewRequest("POST", "/v1/shifts/"+shift+"/media", &buf)
	req.Header.Set("Content-Type", w.FormDataContentType())
	req.Header.Set("Idempotency-Key", "test-key-"+key)
	req.Header.Set("Authorization", "Bearer "+token)
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	var out map[string]any
	if err := json.Unmarshal(rec.Body.Bytes(), &out); err != nil {
		hs.t.Fatalf("upload: %d %s", rec.Code, rec.Body)
	}
	return rec.Code, out
}

func (hs *harness) raw(token, path string) (int, []byte) {
	req := httptest.NewRequest("GET", path, nil)
	req.Header.Set("Authorization", "Bearer "+token)
	rec := httptest.NewRecorder()
	hs.h.ServeHTTP(rec, req)
	return rec.Code, rec.Body.Bytes()
}

// Acceptance (1.7, A5–A6): a photo is bound to the shift and its day, so an
// old picture from a gallery does not pass; every stored photo has sha256,
// phash, captured_at and its shift. The same photo uploaded again to another
// job is marked as a match in the console, also when re-encoded; a match in
// another workspace shows no details.
func TestMedia(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	ctx := context.Background()
	hs.now = time.Date(2026, 11, 2, 7, 0, 0, 0, time.UTC)
	at := func(d time.Duration) string { return hs.now.Add(d).Format(time.RFC3339) }
	job1, job2 := hs.jobFor(coordA, wsA, "Koupelna"), hs.jobFor(coordA, wsA, "Kuchyně")
	s1 := hs.offer(coordA, job1, "md-s1", provider, "2026-11-02", "07:30", "15:30")
	s2 := hs.offer(coordA, job2, "md-s2", provider, "2026-11-02", "16:00", "18:00")
	for i, s := range []string{s1, s2} {
		if st, _ := hs.do("POST", "/v1/shifts/"+s+"/accept", fmt.Sprintf("md-acc-%d", i), crafts, nil); st != http.StatusOK {
			t.Fatal(st)
		}
	}

	pic := photo(t, 1, 90)
	st, m := hs.upload(crafts, s1, "md-1", "before", at(-time.Minute), pic)
	if st != http.StatusOK || m["shift_id"] != s1 || m["kind"] != "before" || len(m["sha256"].(string)) != 64 ||
		len(m["phash"].(string)) != 16 || m["width"] != float64(320) || m["late_sync"] != false {
		t.Fatalf("A5 upload: %d %v", st, m)
	}
	// The queue retries: same key, same photo, stored once.
	if st, again := hs.upload(crafts, s1, "md-1", "before", at(-time.Minute), pic); st != http.StatusOK || again["id"] != m["id"] {
		t.Fatalf("retry: %d %v", st, again)
	}
	if st, body := hs.upload(crafts, s1, "md-1", "after", at(0), pic); st != http.StatusUnprocessableEntity {
		t.Fatalf("key reused: %d %v", st, body)
	}
	// A5: a picture from another day (a gallery) is refused.
	if st, body := hs.upload(crafts, s1, "md-2", "before", at(-72*time.Hour), photo(t, 2, 90)); st != http.StatusConflict ||
		code(body) != "shift_not_today" {
		t.Fatalf("A5 old photo: %d %v", st, body)
	}
	var pngBuf bytes.Buffer
	_ = png.Encode(&pngBuf, image.NewRGBA(image.Rect(0, 0, 8, 8)))
	if st, body := hs.upload(crafts, s1, "md-3", "before", at(0), pngBuf.Bytes()); st != http.StatusUnsupportedMediaType ||
		code(body) != "unsupported_media" {
		t.Fatalf("not a jpeg: %d %v", st, body)
	}
	if st, _ := hs.upload(coordA, s1, "md-4", "before", at(0), pic); st != http.StatusNotFound {
		t.Fatalf("stranger: %d", st)
	}
	if st, body := hs.upload(crafts, s1, "md-5", "selfie", at(0), pic); st != http.StatusBadRequest || code(body) != "invalid_kind" {
		t.Fatalf("kind: %d %v", st, body)
	}
	var bad int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM media WHERE sha256 IS NULL OR phash IS NULL
		OR captured_at IS NULL OR shift_id IS NULL`).Scan(&bad); err != nil || bad != 0 {
		t.Fatalf("A5 prints: %d %v", bad, err)
	}

	// A6: the same photo at another job, once byte for byte, once re-encoded.
	if st, _ := hs.upload(crafts, s2, "md-6", "after", at(0), pic); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.upload(crafts, s2, "md-7", "after", at(time.Minute), photo(t, 1, 55)); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.upload(crafts, s2, "md-8", "problem", at(2*time.Minute), photo(t, 5, 90)); st != http.StatusOK {
		t.Fatal(st)
	}
	got := hs.list(coordA, job2+"/media")
	if len(got) != 3 {
		t.Fatalf("job 2 media: %v", got)
	}
	match := func(x any) map[string]any { mm, _ := x.(map[string]any)["match"].(map[string]any); return mm }
	if mm := match(got[0]); mm == nil || mm["kind"] != "exact" || mm["same_workspace"] != true || mm["project_title"] != "Koupelna" {
		t.Fatalf("A6 exact: %v", got[0])
	}
	if mm := match(got[1]); mm == nil || mm["kind"] != "similar" {
		t.Fatalf("A6 re-encoded: %v", got[1])
	}
	if match(got[2]) != nil {
		t.Fatalf("A6 a new scene matched: %v", got[2])
	}
	if hs.notifications("+420600000021", "media_match") != 2 {
		t.Fatal("A6: coordinator not told")
	}
	if !strings.Contains(hs.auditActions(s2), "shift.media") {
		t.Fatal("media not audited")
	}
	// The photo itself, for the workspace only.
	id := m["id"].(string)
	if st, b := hs.raw(coordA, "/v1/w/"+wsA+"/media/"+id+"/content"); st != http.StatusOK || !bytes.Equal(b, pic) {
		t.Fatalf("content: %d %d bytes", st, len(b))
	}

	// Another workspace with the same craftsman sees only that a match exists.
	coordB := hs.signIn("+420600000031")
	wsB := hs.createWorkspace(coordB, "Studio B")
	if st, _ := hs.do("POST", "/v1/w/"+wsB+"/invites", "md-inv-b", coordB, map[string]any{"kind": "provider", "phone": "+420777200300"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	if st, _ := hs.do("POST", "/v1/invites/"+hs.lastInviteToken()+"/accept", "md-acc-b", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	jobB := hs.jobFor(coordB, wsB, "Chodba")
	sB := hs.offer(coordB, jobB, "md-sb", provider, "2026-11-02", "18:30", "20:00")
	if st, _ := hs.do("POST", "/v1/shifts/"+sB+"/accept", "md-acc-sb", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	if st, _ := hs.upload(crafts, sB, "md-9", "before", at(3*time.Minute), pic); st != http.StatusOK {
		t.Fatal(st)
	}
	gotB := hs.list(coordB, jobB+"/media")
	if mm := match(gotB[0]); len(gotB) != 1 || mm == nil || mm["same_workspace"] != false || mm["project_title"] != nil ||
		mm["project_id"] != nil {
		t.Fatalf("A6 other workspace: %v", gotB)
	}
	if st, _ := hs.raw(coordB, "/v1/w/"+wsB+"/media/"+id+"/content"); st != http.StatusNotFound {
		t.Fatalf("another workspace's photo: %d", st)
	}
	if st, _ := hs.raw(coordB, "/v1/w/"+wsA+"/media/"+id+"/content"); st != http.StatusNotFound {
		t.Fatalf("not a member: %d", st)
	}
}
