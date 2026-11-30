package media

import (
	"bytes"
	"image"
	"image/color"
	"image/jpeg"
	"testing"
)

func scene(t *testing.T, seed, quality, w, h int) []byte {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, w, h))
	for y := range h {
		for x := range w {
			v := uint8((x*320/w*(seed+1) + y*240/h*(3-seed%3)*2 + (x*320/w/40)*seed*37) % 256)
			img.Set(x, y, color.RGBA{v, v / 2, 255 - v, 255})
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: quality}); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func TestFingerprint(t *testing.T) {
	a, err := Fingerprint(scene(t, 1, 90, 320, 240))
	if err != nil || len(a.SHA256) != 64 || a.Width != 320 || a.Height != 240 {
		t.Fatalf("%+v %v", a, err)
	}
	for _, c := range []struct {
		name string
		b    []byte
		near bool
	}{
		{"re-encoded", scene(t, 1, 50, 320, 240), true},
		{"scaled", scene(t, 1, 85, 160, 120), true},
		{"another scene", scene(t, 5, 90, 320, 240), false},
	} {
		p, err := Fingerprint(c.b)
		if err != nil {
			t.Fatal(err)
		}
		if d := Distance(a.PHash, p.PHash); (d <= Similar) != c.near || p.SHA256 == a.SHA256 {
			t.Errorf("%s: distance %d", c.name, d)
		}
	}
	if _, err := Fingerprint([]byte("GIF89a")); err == nil {
		t.Fatal("not a jpeg accepted")
	}
}
