package backup

import (
	"bytes"
	"context"
	"image"
	"image/jpeg"
	"slices"
	"testing"

	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/photoclean"
	"github.com/lioilsources/megajob/services/api/internal/photoclean/phototest"
)

// The audit finds the photo stored with its camera data, passes the cleaned
// one and the voice note, and changes nothing in the store.
func TestPhotoAudit(t *testing.T) {
	ctx := context.Background()
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, image.NewRGBA(image.Rect(0, 0, 32, 24)), nil); err != nil {
		t.Fatal(err)
	}
	cam := phototest.Camera(buf.Bytes(), 6)
	clean, err := photoclean.Clean(cam)
	if err != nil {
		t.Fatal(err)
	}
	blob := storage.NewMemory("memory://test")
	objects := map[string][]byte{"media/a/old.jpg": cam, "media/a/new.jpg": clean, "media/a/plain.jpg": buf.Bytes(),
		"media/a/broken.jpg": []byte("not a photo"), "voice/a/note.m4a": cam}
	all := []object{{Key: "media/a/gone.jpg", ContentType: "image/jpeg"}}
	for k, b := range objects {
		ct := "image/jpeg"
		if k == "voice/a/note.m4a" {
			ct = "audio/mp4"
		}
		if err := blob.Put(ctx, k, ct, b); err != nil {
			t.Fatal(err)
		}
		all = append(all, object{Key: k, ContentType: ct})
	}
	slices.SortFunc(all, func(x, y object) int { return bytes.Compare([]byte(x.Key), []byte(y.Key)) })

	a, err := auditPhotos(ctx, blob, all)
	if err != nil {
		t.Fatal(err)
	}
	if a.Photos != 5 || a.WithMetadata != 1 || a.Unreadable != 1 || a.Missing != 1 ||
		!slices.Equal(a.Keys, []string{"media/a/broken.jpg", "media/a/old.jpg"}) {
		t.Fatalf("audit: %+v", a)
	}
	for k, want := range objects {
		if got, err := blob.Get(ctx, k); err != nil || !bytes.Equal(got, want) {
			t.Fatalf("the audit changed %s: %v", k, err)
		}
	}
}
