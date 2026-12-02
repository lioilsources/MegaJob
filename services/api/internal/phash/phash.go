// Package phash fingerprints photos of shifts (increment 1.7): a sha256 of
// the bytes and a perceptual hash that survives re-encoding (A6).
package phash

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"image"
	"image/jpeg"
	"math/bits"
)

// MaxPixels guards decoding against decompression bombs.
const MaxPixels = 50_000_000

// ErrNotJPEG is returned for anything but a JPEG photo.
var ErrNotJPEG = errors.New("not a jpeg photo")

// Print is what the server knows of a photo besides its bytes.
type Print struct {
	SHA256        string
	PHash         uint64
	Width, Height int
}

// Fingerprint decodes a JPEG photo and computes its prints.
func Fingerprint(b []byte) (Print, error) {
	cfg, format, err := image.DecodeConfig(bytes.NewReader(b))
	if err != nil || format != "jpeg" {
		return Print{}, ErrNotJPEG
	}
	if cfg.Width <= 0 || cfg.Height <= 0 || cfg.Width*cfg.Height > MaxPixels {
		return Print{}, fmt.Errorf("%w: %dx%d", ErrNotJPEG, cfg.Width, cfg.Height)
	}
	img, err := jpeg.Decode(bytes.NewReader(b))
	if err != nil {
		return Print{}, ErrNotJPEG
	}
	sum := sha256.Sum256(b)
	return Print{SHA256: hex.EncodeToString(sum[:]), PHash: DHash(img), Width: cfg.Width, Height: cfg.Height}, nil
}

// DHash is a 64-bit difference hash: the image shrunk to 9×8 grey cells,
// one bit per horizontal neighbour pair (left brighter than right). It
// survives re-encoding, scaling and small edits, so a re-uploaded photo
// matches even when its bytes differ.
func DHash(img image.Image) uint64 {
	const w, h = 9, 8
	var sum [h][w]uint64
	var n [h][w]uint64
	r := img.Bounds()
	dx, dy := r.Dx(), r.Dy()
	if dx == 0 || dy == 0 {
		return 0
	}
	add := func(x, y int, lum uint64) {
		cx, cy := (x-r.Min.X)*w/dx, (y-r.Min.Y)*h/dy
		sum[cy][cx] += lum
		n[cy][cx]++
	}
	if yc, ok := img.(*image.YCbCr); ok {
		for y := r.Min.Y; y < r.Max.Y; y++ {
			row := yc.Y[yc.YOffset(r.Min.X, y):]
			for x := r.Min.X; x < r.Max.X; x++ {
				add(x, y, uint64(row[x-r.Min.X]))
			}
		}
	} else {
		for y := r.Min.Y; y < r.Max.Y; y++ {
			for x := r.Min.X; x < r.Max.X; x++ {
				cr, cg, cb, _ := img.At(x, y).RGBA()
				// ITU-R 601 luma on 16-bit channels, scaled to 8 bits.
				add(x, y, uint64((299*cr+587*cg+114*cb)/1000)>>8)
			}
		}
	}
	var avg [h][w]uint64
	for y := range h {
		for x := range w {
			if n[y][x] > 0 {
				avg[y][x] = sum[y][x] / n[y][x]
			}
		}
	}
	var out uint64
	for y := range h {
		for x := range w - 1 {
			out <<= 1
			if avg[y][x] > avg[y][x+1] {
				out |= 1
			}
		}
	}
	return out
}

// Distance is the number of differing bits of two hashes.
func Distance(a, b uint64) int { return bits.OnesCount64(a ^ b) }

// Similar is the largest distance still counted as the same photo.
const Similar = 6
