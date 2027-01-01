package export

import (
	"bytes"
	"image"
	"image/color"
	"image/jpeg"
	"testing"
	"time"

	"github.com/lioilsources/megajob/services/api/internal/photoclean"
	"github.com/lioilsources/megajob/services/api/internal/photoclean/phototest"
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

// upright is checked on a 2×3 picture whose six pixels all differ: for each
// EXIF orientation the corners land where a viewer would show them.
func TestUprightFollowsTheOrientation(t *testing.T) {
	src := image.NewRGBA(image.Rect(0, 0, 2, 3))
	at := func(x, y int) uint8 { return uint8(10*y + x + 1) } // 1 2 / 11 12 / 21 22
	for y := range 3 {
		for x := range 2 {
			src.SetRGBA(x, y, color.RGBA{at(x, y), 0, 0, 255})
		}
	}
	// The rows of the shown picture, top to bottom.
	want := map[int][][]uint8{
		1: {{1, 2}, {11, 12}, {21, 22}},
		2: {{2, 1}, {12, 11}, {22, 21}},
		3: {{22, 21}, {12, 11}, {2, 1}},
		4: {{21, 22}, {11, 12}, {1, 2}},
		5: {{1, 11, 21}, {2, 12, 22}},
		6: {{21, 11, 1}, {22, 12, 2}},
		7: {{22, 12, 2}, {21, 11, 1}},
		8: {{2, 12, 22}, {1, 11, 21}},
	}
	for o, rows := range want {
		got := upright(src, o)
		if got.Bounds().Dx() != len(rows[0]) || got.Bounds().Dy() != len(rows) {
			t.Errorf("orientation %d: %v", o, got.Bounds())
			continue
		}
		for y, row := range rows {
			for x, v := range row {
				if r := got.RGBAAt(x, y).R; r != v {
					t.Errorf("orientation %d: pixel %d,%d is %d, want %d", o, x, y, r, v)
				}
			}
		}
	}
	if upright(src, 0) != src || upright(src, 9) != src {
		t.Error("an unknown orientation must leave the picture alone")
	}
}

// A photo taken with the phone held upright is stored lying on its side
// with orientation 6. In the PDF it stands: red, the left half of the
// stored picture, is the top half of the shown one; and the file for the
// PDF carries no metadata.
func TestShrinkTurnsThePhotoUpright(t *testing.T) {
	img := image.NewRGBA(image.Rect(0, 0, 400, 200))
	for y := range 200 {
		for x := range 400 {
			c := color.RGBA{220, 20, 20, 255}
			if x >= 200 {
				c = color.RGBA{20, 20, 220, 255}
			}
			img.SetRGBA(x, y, c)
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, nil); err != nil {
		t.Fatal(err)
	}
	for _, photo := range [][]byte{phototest.Camera(buf.Bytes(), 6), mustClean(t, phototest.Camera(buf.Bytes(), 6))} {
		b, err := shrink(photo)
		if err != nil {
			t.Fatal(err)
		}
		out, err := jpeg.Decode(bytes.NewReader(b))
		if err != nil || out.Bounds().Dx() != 200 || out.Bounds().Dy() != 400 {
			t.Fatalf("shown picture: %v %v", out.Bounds(), err)
		}
		top, _, _, _ := out.At(100, 100).RGBA()
		_, _, bottom, _ := out.At(100, 300).RGBA()
		if top>>8 < 150 || bottom>>8 < 150 {
			t.Fatalf("red is not on top: top red %d, bottom blue %d", top>>8, bottom>>8)
		}
		if left, err := photoclean.Extras(b); err != nil || len(left) != 0 || photoclean.Orientation(b) != 1 {
			t.Fatalf("the photo for the PDF carries %v %v", left, err)
		}
	}
}

func mustClean(t *testing.T, b []byte) []byte {
	t.Helper()
	out, err := photoclean.Clean(b)
	if err != nil {
		t.Fatal(err)
	}
	return out
}
