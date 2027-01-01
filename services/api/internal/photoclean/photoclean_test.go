package photoclean_test

import (
	"bytes"
	"errors"
	"image"
	"image/color"
	"image/jpeg"
	"image/png"
	"math"
	"math/rand/v2"
	"slices"
	"testing"

	"github.com/lioilsources/megajob/services/api/internal/photoclean"
	"github.com/lioilsources/megajob/services/api/internal/photoclean/phototest"
)

// picture is a plain JPEG as Go writes it: no metadata at all.
func picture(t testing.TB) []byte {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, 96, 64))
	for y := range 64 {
		for x := range 96 {
			img.Set(x, y, color.RGBA{uint8(x * 2), uint8(y * 3), uint8(x + y), 255})
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: 85}); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func decode(t testing.TB, b []byte) *image.YCbCr {
	t.Helper()
	img, err := jpeg.Decode(bytes.NewReader(b))
	if err != nil {
		t.Fatalf("decode: %v", err)
	}
	return img.(*image.YCbCr)
}

func samePixels(a, b *image.YCbCr) bool {
	return a.Rect == b.Rect && bytes.Equal(a.Y, b.Y) && bytes.Equal(a.Cb, b.Cb) && bytes.Equal(a.Cr, b.Cr)
}

// Acceptance: a photo that really carries a GPS position and the phone's
// data comes out with none of it, with the same pixels and the same
// orientation, and cleaning it again changes nothing.
func TestCleanTakesCameraDataOut(t *testing.T) {
	pic := picture(t)
	cam := phototest.Camera(pic, 6)

	lat, lon, ok := phototest.GPS(cam)
	if !ok || math.Abs(lat-phototest.Lat) > 1e-9 || math.Abs(lon-phototest.Lon) > 1e-9 {
		t.Fatalf("the test photo has no GPS position: %v %v %v", lat, lon, ok)
	}
	for _, s := range phototest.Leaks {
		if !bytes.Contains(cam, []byte(s)) {
			t.Fatalf("the test photo lacks %q", s)
		}
	}
	before, err := photoclean.Extras(cam)
	want := []string{"jfif thumbnail", "exif", "xmp", "app2", "app13", "comment", "trailing data"}
	if err != nil || !slices.Equal(before, want) {
		t.Fatalf("extras of the camera photo: %v %v", before, err)
	}

	clean, err := photoclean.Clean(cam)
	if err != nil {
		t.Fatal(err)
	}
	if _, _, ok := phototest.GPS(clean); ok {
		t.Fatal("the cleaned photo still has a GPS position")
	}
	for _, s := range phototest.Leaks {
		if bytes.Contains(clean, []byte(s)) {
			t.Errorf("the cleaned photo still holds %q", s)
		}
	}
	if left, err := photoclean.Extras(clean); err != nil || len(left) != 0 {
		t.Fatalf("extras after cleaning: %v %v", left, err)
	}
	if !samePixels(decode(t, clean), decode(t, pic)) {
		t.Fatal("cleaning changed the picture")
	}
	if o := photoclean.Orientation(clean); o != 6 {
		t.Fatalf("orientation after cleaning: %d", o)
	}
	if !bytes.HasSuffix(clean, pic[2:]) {
		t.Fatal("the coded picture was not copied byte for byte")
	}
	again, err := photoclean.Clean(clean)
	if err != nil || !bytes.Equal(again, clean) {
		t.Fatalf("cleaning twice differs: %v", err)
	}
	// What hides the picture's origin must not decide its bytes: the same
	// picture with other data behind its end cleans to the same file.
	other, err := photoclean.Clean(append(slices.Clone(cam), "another video"...))
	if err != nil || !bytes.Equal(other, clean) {
		t.Fatalf("same picture, other metadata: %v", err)
	}
}

// A photo without metadata passes unchanged, byte for byte: photos stored
// before the cleaning keep their fingerprints.
func TestCleanKeepsACleanPhoto(t *testing.T) {
	pic := picture(t)
	clean, err := photoclean.Clean(pic)
	if err != nil || !bytes.Equal(clean, pic) {
		t.Fatalf("a clean photo changed: %v", err)
	}
	if left, _ := photoclean.Extras(pic); len(left) != 0 {
		t.Fatalf("extras of a clean photo: %v", left)
	}
	if o := photoclean.Orientation(pic); o != 1 {
		t.Fatalf("orientation of a photo without EXIF: %d", o)
	}
}

// Every orientation survives; an upright photo gets no EXIF at all.
func TestCleanKeepsTheOrientation(t *testing.T) {
	pic := picture(t)
	for o := 1; o <= 8; o++ {
		clean, err := photoclean.Clean(phototest.Camera(pic, o))
		if err != nil {
			t.Fatal(err)
		}
		if got := photoclean.Orientation(clean); got != o {
			t.Errorf("orientation %d became %d", o, got)
		}
		if hasExif := bytes.Contains(clean, []byte("Exif\x00\x00")); hasExif != (o != 1) {
			t.Errorf("orientation %d: EXIF present = %v", o, hasExif)
		}
	}
	// A value outside 1–8 is not an orientation.
	clean, err := photoclean.Clean(phototest.Camera(pic, 9))
	if err != nil || photoclean.Orientation(clean) != 1 || bytes.Contains(clean, []byte("Exif")) {
		t.Fatalf("orientation 9: %v", err)
	}
}

// insert puts segments right behind the start of image.
func insert(pic []byte, segs ...[]byte) []byte {
	out := []byte{0xFF, 0xD8}
	for _, s := range segs {
		out = append(out, s...)
	}
	return append(out, pic[2:]...)
}

func seg(marker byte, data string) []byte {
	return append([]byte{0xFF, marker, byte((len(data) + 2) >> 8), byte(len(data) + 2)}, data...)
}

// What a decoder needs for the right colours stays: the colour profile and
// Adobe's transform. Bytes between segments that belong to none go.
func TestCleanKeepsColourData(t *testing.T) {
	pic := picture(t)
	icc := seg(0xE2, "ICC_PROFILE\x00\x01\x01 a colour profile")
	adobe := seg(0xEE, "Adobe\x00\x64\x00\x00\x00\x00\x01")
	withColour := insert(pic, icc, adobe)
	clean, err := photoclean.Clean(withColour)
	if err != nil || !bytes.Equal(clean, withColour) {
		t.Fatalf("colour data changed: %v", err)
	}
	stray := insert(pic, []byte{0x00, 0x11}, icc, []byte{0x22}, adobe)
	if left, _ := photoclean.Extras(stray); !slices.Equal(left, []string{"stray bytes"}) {
		t.Fatalf("extras of a photo with stray bytes: %v", left)
	}
	if clean, err = photoclean.Clean(stray); err != nil || !bytes.Equal(clean, withColour) {
		t.Fatalf("stray bytes stayed: %v", err)
	}
	// Restart markers and stuffed bytes inside the picture data are part of
	// it; the data ends at the next real marker.
	scan := []byte{0xFF, 0xD8, 0xFF, 0xDA, 0x00, 0x02, 0x01, 0xFF, 0x00, 0x02, 0xFF, 0xD3, 0x03, 0xFF, 0xFF, 0xD9, 'x'}
	want := scan[:len(scan)-1]
	if clean, err = photoclean.Clean(scan); err != nil || !bytes.Equal(clean, want) {
		t.Fatalf("scan data: % x %v", clean, err)
	}
}

// What is not a whole JPEG is refused, and the refusal returns no bytes: a
// caller cannot store the original by mistake.
func TestCleanRefuses(t *testing.T) {
	pic := picture(t)
	cam := phototest.Camera(pic, 3)
	var pngBuf bytes.Buffer
	_ = png.Encode(&pngBuf, image.NewRGBA(image.Rect(0, 0, 4, 4)))
	many := []byte{0xFF, 0xD8}
	for range 5000 {
		many = append(many, seg(0xFE, "x")...)
	}
	many = append(many, pic[2:]...)
	cases := map[string][]byte{
		"empty":                nil,
		"text":                 []byte("not a photo"),
		"png":                  pngBuf.Bytes(),
		"no end of image":      pic[:len(pic)-2],
		"cut inside a segment": cam[:40],
		"cut inside the scan":  pic[:len(pic)/2],
		"length past the end":  {0xFF, 0xD8, 0xFF, 0xE1, 0xFF, 0xFF, 0x00, 0xFF, 0xD9},
		"length below two":     {0xFF, 0xD8, 0xFF, 0xE1, 0x00, 0x01, 0xFF, 0xD9},
		"second start":         {0xFF, 0xD8, 0xFF, 0xD8, 0xFF, 0xD9},
		"too many segments":    many,
	}
	for name, b := range cases {
		out, err := photoclean.Clean(b)
		if err == nil || out != nil {
			t.Errorf("%s: cleaned to %d bytes, error %v", name, len(out), err)
		}
		if err != nil && !errors.Is(err, photoclean.ErrNotJPEG) {
			t.Errorf("%s: error is not ErrNotJPEG: %v", name, err)
		}
		if photoclean.Orientation(b) != 1 {
			t.Errorf("%s: orientation of a broken file", name)
		}
	}
	// The decoder would still read the photo with too many segments: the
	// refusal is the cleaner's, so the upload must ask the cleaner first.
	if _, err := jpeg.Decode(bytes.NewReader(many)); err != nil {
		t.Fatalf("the photo with many segments should decode: %v", err)
	}
}

// Damaged and hostile files never panic, and whatever does come out clean
// holds no metadata.
func TestCleanSurvivesDamage(t *testing.T) {
	cam := phototest.Camera(picture(t), 8)
	check := func(b []byte) {
		out, err := photoclean.Clean(b)
		if err != nil {
			return
		}
		if left, err := photoclean.Extras(out); err != nil || len(left) != 0 {
			t.Fatalf("damaged input cleaned with extras %v %v", left, err)
		}
		// An upload is stored only when it also decodes. Damage can turn a
		// metadata segment into a table, which is kept; such a file does
		// not decode.
		if _, err := jpeg.Decode(bytes.NewReader(out)); err != nil {
			return
		}
		for _, s := range phototest.Leaks {
			if bytes.Contains(out, []byte(s)) {
				t.Fatalf("damaged input leaked %q", s)
			}
		}
	}
	for n := 0; n <= len(cam); n += 3 {
		check(cam[:n])
	}
	r := rand.New(rand.NewPCG(1, 2))
	for range 3000 {
		b := slices.Clone(cam)
		for range 1 + r.IntN(4) {
			b[r.IntN(len(b))] = byte(r.IntN(256))
		}
		check(b)
	}
}

func BenchmarkClean(b *testing.B) {
	cam := phototest.Camera(picture(b), 6)
	for b.Loop() {
		if _, err := photoclean.Clean(cam); err != nil {
			b.Fatal(err)
		}
	}
}
