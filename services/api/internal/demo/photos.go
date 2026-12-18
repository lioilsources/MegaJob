package demo

import (
	"bytes"
	"fmt"
	"image"
	"image/color"
	"image/jpeg"
	"math/rand/v2"
)

// A sample photo is a wall of tiles, 9 by 8: the grid the photo fingerprint
// averages over (internal/phash). Every tile gets its own shade, so two
// sample photos never look alike to the fingerprint and no shift of the demo
// is marked as a repeated photo by accident.
const (
	tilesX, tilesY = 9, 8
	tilePx         = 96
	groutPx        = 4
)

// palette is the look of a wall: tiles between two colours, some of them
// chipped.
type palette struct {
	from, to color.RGBA
	grout    color.RGBA
	chipped  float64 // share of dark, damaged tiles
}

var palettes = map[string]palette{
	// Old bathroom: yellowed tiles, dark grout, damage.
	"before": {color.RGBA{196, 170, 120, 255}, color.RGBA{120, 96, 70, 255}, color.RGBA{70, 62, 54, 255}, 0.12},
	// Finished work: light tiles, clean grout.
	"after":   {color.RGBA{236, 240, 242, 255}, color.RGBA{150, 176, 190, 255}, color.RGBA{206, 208, 206, 255}, 0},
	"problem": {color.RGBA{170, 120, 100, 255}, color.RGBA{90, 60, 52, 255}, color.RGBA{50, 44, 40, 255}, 0.3},
	"other":   {color.RGBA{200, 200, 196, 255}, color.RGBA{120, 124, 128, 255}, color.RGBA{90, 90, 90, 255}, 0.05},
}

// Photo draws one sample photo of the given kind (before, after, problem,
// other) as JPEG. The same rng state draws the same picture.
func Photo(rng *rand.Rand, kind string) ([]byte, error) {
	p, ok := palettes[kind]
	if !ok {
		return nil, fmt.Errorf("demo photo: unknown kind %q", kind)
	}
	img := image.NewRGBA(image.Rect(0, 0, tilesX*tilePx, tilesY*tilePx))
	for ty := range tilesY {
		for tx := range tilesX {
			shade := rng.Float64()
			c := mix(p.from, p.to, shade)
			if rng.Float64() < p.chipped {
				c = mix(c, color.RGBA{40, 36, 32, 255}, 0.55)
			}
			tile(img, tx*tilePx, ty*tilePx, c, p.grout, rng)
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: 82}); err != nil {
		return nil, fmt.Errorf("demo photo: %w", err)
	}
	return buf.Bytes(), nil
}

// tile paints one tile with grout around it, a light edge on top and left
// and a little grain, so the wall does not look like a spreadsheet.
func tile(img *image.RGBA, x0, y0 int, c, grout color.RGBA, rng *rand.Rand) {
	for y := range tilePx {
		for x := range tilePx {
			px := c
			switch {
			case x < groutPx || y < groutPx:
				px = grout
			case x < groutPx+3 || y < groutPx+3:
				px = mix(c, color.RGBA{255, 255, 255, 255}, 0.25)
			case x >= tilePx-3 || y >= tilePx-3:
				px = mix(c, color.RGBA{0, 0, 0, 255}, 0.18)
			default:
				px = grain(c, rng.IntN(9)-4)
			}
			img.SetRGBA(x0+x, y0+y, px)
		}
	}
}

func mix(a, b color.RGBA, t float64) color.RGBA {
	f := func(x, y uint8) uint8 { return uint8(float64(x) + (float64(y)-float64(x))*t) }
	return color.RGBA{f(a.R, b.R), f(a.G, b.G), f(a.B, b.B), 255}
}

func grain(c color.RGBA, d int) color.RGBA {
	f := func(x uint8) uint8 { return uint8(min(max(int(x)+d, 0), 255)) }
	return color.RGBA{f(c.R), f(c.G), f(c.B), 255}
}
