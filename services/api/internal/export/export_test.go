package export

import (
	"bytes"
	"image"
	"image/jpeg"
	"testing"
	"time"
)

func TestDateFollowsLocale(t *testing.T) {
	d := time.Date(2026, 11, 2, 0, 0, 0, 0, time.UTC)
	for lang, want := range map[string]string{"cs": "2. 11. 2026", "uk": "02.11.2026", "en": "2 November 2026"} {
		if got := date(d, lang); got != want {
			t.Errorf("%s: %q, want %q", lang, got, want)
		}
	}
}

func TestShrinkKeepsShape(t *testing.T) {
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, image.NewRGBA(image.Rect(0, 0, 4000, 3000)), nil); err != nil {
		t.Fatal(err)
	}
	b, err := shrink(buf.Bytes())
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := jpeg.DecodeConfig(bytes.NewReader(b))
	if err != nil || cfg.Width != photoSide || cfg.Height != photoSide*3/4 {
		t.Fatalf("%dx%d %v", cfg.Width, cfg.Height, err)
	}
}
