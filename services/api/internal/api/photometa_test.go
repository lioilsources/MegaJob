package api

import (
	"archive/zip"
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"image"
	"image/jpeg"
	"io"
	"net/http"
	"os/exec"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/lioilsources/megajob/services/api/internal/photoclean"
	"github.com/lioilsources/megajob/services/api/internal/photoclean/phototest"
)

// Acceptance (A5, privacy): a photo that really carries a GPS position and
// the phone's data is stored without them, whatever build of the app sent
// it. The file the coordinator, the customer and the owner's export get is
// the picture only, lying the same way as before; the PDF holds none of the
// camera's data either. The fingerprints are those of the stored file, so
// the same picture with other metadata is still caught as a repeat. A photo
// that cannot be cleaned is refused and nothing of it is stored.
func TestPhotoMetadata(t *testing.T) {
	hs, coordA, wsA, provider := netFixture(t)
	crafts := hs.signIn("+420777200300")
	const customerPhone = "+420777300600"
	customer := hs.signIn(customerPhone)
	ctx := context.Background()
	hs.now = time.Date(2026, 11, 2, 7, 0, 0, 0, time.UTC)
	at := func(d time.Duration) string { return hs.now.Add(d).Format(time.RFC3339) }
	job, job2 := hs.jobFor(coordA, wsA, "Koupelna"), hs.jobFor(coordA, wsA, "Kuchyně")
	jobID := job[strings.LastIndex(job, "/")+1:]
	if _, err := hs.pool.Exec(ctx, `INSERT INTO project_contacts (project_id, user_id, role, notify)
		SELECT $1, id, 'manager', '{"presence": false, "daily_summary": true}' FROM users WHERE phone = $2`, jobID, customerPhone); err != nil {
		t.Fatal(err)
	}
	s1 := hs.offer(coordA, job, "pm-s1", provider, "2026-11-02", "07:30", "15:30")
	s2 := hs.offer(coordA, job2, "pm-s2", provider, "2026-11-02", "16:00", "18:00")
	for i, s := range []string{s1, s2} {
		if st, _ := hs.do("POST", "/v1/shifts/"+s+"/accept", "pm-acc-"+string(rune('a'+i)), crafts, nil); st != http.StatusOK {
			t.Fatal(st)
		}
	}

	// The photo as a phone sends it: held upright (orientation 6), with GPS.
	pic := photo(t, 1, 90)
	cam := phototest.Camera(pic, 6)
	if lat, lon, ok := phototest.GPS(cam); !ok || lat < 50 || lon < 14 {
		t.Fatalf("the test photo has no GPS position: %v %v %v", lat, lon, ok)
	}
	want, err := photoclean.Clean(cam)
	if err != nil {
		t.Fatal(err)
	}
	sum := sha256.Sum256(want)
	st, m := hs.upload(crafts, s1, "pm-1", "after", at(0), cam)
	if st != http.StatusOK || m["bytes"] != float64(len(want)) || m["sha256"] != hex.EncodeToString(sum[:]) ||
		m["width"] != float64(320) || m["height"] != float64(240) {
		t.Fatalf("upload of a camera photo: %d %v", st, m)
	}
	id := m["id"].(string)

	// safe fails when a file handed out is anything but the cleaned picture.
	safe := func(who string, st int, b []byte) {
		t.Helper()
		if st != http.StatusOK {
			t.Fatalf("%s: status %d", who, st)
		}
		if _, _, ok := phototest.GPS(b); ok {
			t.Fatalf("%s gets the GPS position", who)
		}
		for _, s := range phototest.Leaks {
			if bytes.Contains(b, []byte(s)) {
				t.Fatalf("%s gets %q from the camera", who, s)
			}
		}
		if left, err := photoclean.Extras(b); err != nil || len(left) != 0 {
			t.Fatalf("%s gets metadata: %v %v", who, left, err)
		}
		if o := photoclean.Orientation(b); o != 6 {
			t.Fatalf("%s gets the photo with orientation %d", who, o)
		}
		if !bytes.Equal(b, want) {
			t.Fatalf("%s gets %d bytes, the cleaned photo has %d", who, len(b), len(want))
		}
	}
	st, b := hs.raw(coordA, "/v1/w/"+wsA+"/media/"+id+"/content")
	safe("the coordinator", st, b)
	st, b = hs.raw(customer, "/v1/projects/"+jobID+"/media/"+id+"/content")
	safe("the customer", st, b)
	// The picture is the one the camera took, pixel for pixel.
	got, err := jpeg.Decode(bytes.NewReader(b))
	plain, _ := jpeg.Decode(bytes.NewReader(pic))
	if err != nil || !bytes.Equal(got.(*image.YCbCr).Y, plain.(*image.YCbCr).Y) ||
		!bytes.Equal(got.(*image.YCbCr).Cb, plain.(*image.YCbCr).Cb) {
		t.Fatalf("the stored picture differs from the camera's: %v", err)
	}
	// Nothing in the store holds the original: what is not stored cannot
	// reach a backup or a later export.
	keys := hs.blob.Keys()
	if len(keys) != 1 {
		t.Fatalf("objects in the store: %v", keys)
	}
	stored, err := hs.blob.Get(ctx, keys[0])
	if err != nil {
		t.Fatal(err)
	}
	safe("the store", http.StatusOK, stored)

	// B7: the owner's export.
	st, body := hs.raw(coordA, "/v1/w/"+wsA+"/export")
	if st != http.StatusOK {
		t.Fatalf("export: %d", st)
	}
	z, err := zip.NewReader(bytes.NewReader(body), int64(len(body)))
	if err != nil {
		t.Fatal(err)
	}
	exported := 0
	for _, f := range z.File {
		if !strings.HasPrefix(f.Name, "photos/") {
			continue
		}
		r, _ := f.Open()
		b, _ := io.ReadAll(r)
		r.Close()
		safe("the export", http.StatusOK, b)
		exported++
	}
	if exported != 1 {
		t.Fatalf("photos in the export: %d", exported)
	}
	for _, s := range phototest.Leaks {
		if bytes.Contains(body, []byte(s)) {
			t.Fatalf("the export holds %q from the camera", s)
		}
	}

	// A11: the PDF, where the renderer is installed (CI installs typst).
	if _, err := exec.LookPath("typst"); err == nil {
		for who, path := range map[string]string{"the coordinator's PDF": job + "/export.pdf?lang=cs",
			"the customer's PDF": "/v1/projects/" + jobID + "/export.pdf"} {
			token := coordA
			if strings.HasPrefix(who, "the customer") {
				token = customer
			}
			st, pdf := hs.raw(token, path)
			if st != http.StatusOK || !bytes.HasPrefix(pdf, []byte("%PDF")) {
				t.Fatalf("%s: %d", who, st)
			}
			for _, s := range append([]string{"Exif"}, phototest.Leaks...) {
				// A PDF has an XMP packet of its own, with Adobe's namespaces.
				if s != "ns.adobe.com" && bytes.Contains(pdf, []byte(s)) {
					t.Fatalf("%s holds %q from the camera", who, s)
				}
			}
		}
	}

	// The queue retries with the same key and the same bytes: stored once.
	if st, again := hs.upload(crafts, s1, "pm-1", "after", at(0), cam); st != http.StatusOK || again["id"] != id ||
		again["sha256"] != m["sha256"] || len(hs.blob.Keys()) != 1 {
		t.Fatalf("retry: %d %v", st, again)
	}
	// A6: the same picture at another job, saved by the phone with other
	// metadata. Its bytes differ, the stored file does not: an exact match.
	other := append(slices.Clone(cam), "a different motion photo"...)
	if bytes.Equal(other, cam) {
		t.Fatal("the second upload must differ")
	}
	if st, m2 := hs.upload(crafts, s2, "pm-2", "after", at(time.Minute), other); st != http.StatusOK || m2["sha256"] != m["sha256"] {
		t.Fatalf("same picture, other metadata: %d %v", st, m2)
	}
	list := hs.list(coordA, job2+"/media")
	if mm, _ := list[0].(map[string]any)["match"].(map[string]any); len(list) != 1 || mm == nil || mm["kind"] != "exact" {
		t.Fatalf("A6 repeat of a camera photo: %v", list)
	}

	// A photo the decoder reads but the cleaner refuses is not stored as it
	// came: the upload fails and leaves no object and no row behind.
	hostile := []byte{0xFF, 0xD8}
	for range 5000 {
		hostile = append(hostile, 0xFF, 0xFE, 0x00, 0x08, 's', 'e', 'c', 'r', 'e', 't')
	}
	hostile = append(hostile, pic[2:]...)
	if _, err := jpeg.Decode(bytes.NewReader(hostile)); err != nil {
		t.Fatalf("the hostile photo should decode: %v", err)
	}
	objects := len(hs.blob.Keys())
	var rows int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM media`).Scan(&rows); err != nil {
		t.Fatal(err)
	}
	if st, body := hs.upload(crafts, s1, "pm-3", "after", at(2*time.Minute), hostile); st != http.StatusUnsupportedMediaType ||
		code(body) != "unsupported_media" {
		t.Fatalf("a photo that cannot be cleaned: %d %v", st, body)
	}
	var after int
	if err := hs.pool.QueryRow(ctx, `SELECT count(*) FROM media`).Scan(&after); err != nil || after != rows ||
		len(hs.blob.Keys()) != objects {
		t.Fatalf("a refused photo left something behind: rows %d→%d, objects %d→%d %v", rows, after, objects, len(hs.blob.Keys()), err)
	}
	for _, k := range hs.blob.Keys() {
		if b, _ := hs.blob.Get(ctx, k); bytes.Contains(b, []byte("secret")) {
			t.Fatalf("the refused photo is in the store as %s", k)
		}
	}
}
