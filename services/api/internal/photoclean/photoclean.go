// Package photoclean takes out of a JPEG photo everything a phone's camera
// writes into the file besides the picture: EXIF with the GPS position, the
// phone's make and model, maker notes, XMP, IPTC, comments, thumbnails and
// whatever follows the end of the image (a second picture, a video).
//
// The picture itself is not re-encoded: its coded data is copied byte for
// byte, so the quality stays and the same input always gives the same
// output. Only what a decoder needs is kept, from a short list; anything
// unknown is dropped. The orientation is the one thing taken over from
// EXIF, written back as a segment of its own with nothing else in it, so
// the photo still shows the right way up.
package photoclean

import (
	"bytes"
	"encoding/binary"
	"errors"
	"fmt"
)

// ErrNotJPEG is returned for bytes that are not a whole, well-formed JPEG.
var ErrNotJPEG = errors.New("photoclean: not a jpeg photo")

// maxSegments bounds the work on a hostile file; a camera's photo has a few
// dozen segments.
const maxSegments = 4096

const (
	mSOF0 = 0xC0 // baseline
	mSOF1 = 0xC1 // extended sequential
	mSOF2 = 0xC2 // progressive
	mDHT  = 0xC4
	mSOI  = 0xD8
	mEOI  = 0xD9
	mSOS  = 0xDA
	mDQT  = 0xDB
	mDRI  = 0xDD
	mAPP0 = 0xE0
	mAPP1 = 0xE1
	mAPP2 = 0xE2
	mAPPE = 0xEE
	mCOM  = 0xFE
)

var (
	idJFIF  = []byte("JFIF\x00")
	idExif  = []byte("Exif\x00\x00")
	idICC   = []byte("ICC_PROFILE\x00")
	idAdobe = []byte("Adobe")
	idXMP   = []byte("http://ns.adobe.com/")
)

// jfifHeader is the length of a JFIF header without a thumbnail.
const jfifHeader = 14

type segment struct {
	marker byte
	data   []byte // the payload, without the two length bytes
	scan   []byte // the coded picture data that follows a scan header
}

// layout is a parsed JPEG: its segments, the bytes found between them that
// belong to none, and the bytes after the end of the image.
type layout struct {
	segs            []segment
	stray, trailing int
}

// Clean returns the photo without metadata, or an error when the bytes are
// not a JPEG it fully understands. It never returns its input on failure:
// a caller that cannot clean a photo must not keep it.
func Clean(b []byte) ([]byte, error) {
	l, err := parse(b)
	if err != nil {
		return nil, err
	}
	out := build(l.segs)
	// The result is checked the way a stranger's file would be: it must
	// parse, end at the image's end and hold nothing outside the short list.
	again, err := parse(out)
	if err != nil {
		return nil, fmt.Errorf("photoclean: cleaned photo does not parse: %w", err)
	}
	if left := extras(again); len(left) > 0 {
		return nil, fmt.Errorf("photoclean: metadata left after cleaning: %v", left)
	}
	return out, nil
}

// Extras names what Clean would take out of the photo, such as "exif",
// "xmp", "comment" or "trailing data"; an empty list means the photo is
// already clean. The orientation-only EXIF that Clean writes is not an extra.
func Extras(b []byte) ([]string, error) {
	l, err := parse(b)
	if err != nil {
		return nil, err
	}
	return extras(l), nil
}

// Orientation is the EXIF orientation of the photo, 1 to 8; 1 (upright)
// when the photo says nothing or is not a JPEG.
func Orientation(b []byte) int {
	l, err := parse(b)
	if err != nil {
		return 1
	}
	return orientation(l.segs)
}

// parse splits a JPEG into its segments. Like the common decoders it steps
// over bytes between segments that belong to none; they are counted and
// never written back.
func parse(b []byte) (layout, error) {
	if len(b) < 4 || b[0] != 0xFF || b[1] != mSOI {
		return layout{}, ErrNotJPEG
	}
	var l layout
	i := 2
	for {
		for i < len(b) && b[i] != 0xFF {
			i++
			l.stray++
		}
		for i < len(b) && b[i] == 0xFF { // fill bytes may precede a marker
			i++
		}
		if i >= len(b) {
			return layout{}, fmt.Errorf("%w: the image has no end", ErrNotJPEG)
		}
		m := b[i]
		i++
		if m == mEOI {
			l.trailing = len(b) - i
			return l, nil
		}
		// Markers without a length (restarts, a second start of image) and
		// reserved codes cannot stand between segments.
		if m < 0xC0 || m == mSOI || (m >= 0xD0 && m <= 0xD7) {
			return layout{}, fmt.Errorf("%w: unexpected marker %#x", ErrNotJPEG, m)
		}
		if i+2 > len(b) {
			return layout{}, fmt.Errorf("%w: ends inside a segment", ErrNotJPEG)
		}
		n := int(binary.BigEndian.Uint16(b[i:]))
		if n < 2 || i+n > len(b) {
			return layout{}, fmt.Errorf("%w: segment %#x runs past the end", ErrNotJPEG, m)
		}
		s := segment{marker: m, data: b[i+2 : i+n]}
		i += n
		if m == mSOS {
			end, err := scanEnd(b, i)
			if err != nil {
				return layout{}, err
			}
			s.scan = b[i:end]
			i = end
		}
		if len(l.segs) == maxSegments {
			return layout{}, fmt.Errorf("%w: too many segments", ErrNotJPEG)
		}
		l.segs = append(l.segs, s)
	}
}

// scanEnd finds where the coded data that starts at i ends: at the next
// marker that is neither a stuffed 0xFF00 nor a restart.
func scanEnd(b []byte, i int) (int, error) {
	for {
		k := bytes.IndexByte(b[i:], 0xFF)
		if k < 0 || i+k+1 >= len(b) {
			return 0, fmt.Errorf("%w: picture data has no end", ErrNotJPEG)
		}
		i += k
		switch c := b[i+1]; {
		case c == 0x00 || (c >= 0xD0 && c <= 0xD7):
			i += 2
		case c == 0xFF:
			i++
		default:
			return i, nil
		}
	}
}

// kept says whether a decoder needs the segment and returns the payload to
// write: the frame header of the three kinds of JPEG that phones and
// browsers use, the tables, the restart interval, the scans, the JFIF
// header (without its thumbnail), the colour profile and Adobe's colour
// transform. Everything else goes, known or not.
func kept(s segment) ([]byte, bool) {
	switch m := s.marker; {
	case m == mSOF0, m == mSOF1, m == mSOF2, m == mDHT, m == mDQT, m == mDRI, m == mSOS:
		return s.data, true
	case m == mAPP0 && bytes.HasPrefix(s.data, idJFIF) && len(s.data) >= jfifHeader:
		head := append([]byte{}, s.data[:jfifHeader]...)
		head[12], head[13] = 0, 0 // no thumbnail
		return head, true
	case m == mAPP2 && bytes.HasPrefix(s.data, idICC):
		return s.data, true
	case m == mAPPE && bytes.HasPrefix(s.data, idAdobe):
		return s.data, true
	}
	return nil, false
}

// orientation reads the EXIF orientation, 1 when there is none.
func orientation(segs []segment) int {
	for _, s := range segs {
		if s.marker == mAPP1 && bytes.HasPrefix(s.data, idExif) {
			if o := tiffOrientation(s.data[len(idExif):]); o != 0 {
				return o
			}
		}
	}
	return 1
}

// tiffOrientation finds tag 0x0112 in the first directory of an EXIF block;
// 0 when it is missing or the block is malformed.
func tiffOrientation(t []byte) int {
	if len(t) < 8 {
		return 0
	}
	var bo binary.ByteOrder
	switch string(t[:2]) {
	case "II":
		bo = binary.LittleEndian
	case "MM":
		bo = binary.BigEndian
	default:
		return 0
	}
	if bo.Uint16(t[2:]) != 42 {
		return 0
	}
	off := int64(bo.Uint32(t[4:]))
	if off+2 > int64(len(t)) {
		return 0
	}
	n := int64(bo.Uint16(t[off:]))
	for k := range n {
		e := off + 2 + 12*k
		if e+12 > int64(len(t)) {
			return 0
		}
		if bo.Uint16(t[e:]) != 0x0112 {
			continue
		}
		var v uint32
		switch typ := bo.Uint16(t[e+2:]); typ {
		case 3: // SHORT, what the standard asks for
			v = uint32(bo.Uint16(t[e+8:]))
		case 4: // LONG, written by some software
			v = bo.Uint32(t[e+8:])
		}
		if bo.Uint32(t[e+4:]) == 1 && v >= 1 && v <= 8 {
			return int(v)
		}
		return 0
	}
	return 0
}

// exifOrientation is an EXIF block that holds the orientation and nothing
// else.
func exifOrientation(o int) []byte {
	return append(append([]byte{}, idExif...),
		'M', 'M', 0, 42, // big-endian TIFF
		0, 0, 0, 8, // the first directory follows the header
		0, 1, // one entry
		0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, byte(o), 0, 0, // Orientation, SHORT, one value
		0, 0, 0, 0) // no further directory
}

// build writes the cleaned photo: the kept segments in their order, with
// the orientation (when the photo is not upright) in front, behind a JFIF
// header if the photo starts with one.
func build(segs []segment) []byte {
	var keep []segment
	size := 4
	for _, s := range segs {
		if data, ok := kept(s); ok {
			keep = append(keep, segment{marker: s.marker, data: data, scan: s.scan})
			size += 4 + len(data) + len(s.scan)
		}
	}
	out := make([]byte, 0, size+40)
	out = append(out, 0xFF, mSOI)
	put := func(s segment) {
		out = append(out, 0xFF, s.marker, byte((len(s.data)+2)>>8), byte(len(s.data)+2))
		out = append(out, s.data...)
		out = append(out, s.scan...)
	}
	if len(keep) > 0 && keep[0].marker == mAPP0 {
		put(keep[0])
		keep = keep[1:]
	}
	if o := orientation(segs); o != 1 {
		put(segment{marker: mAPP1, data: exifOrientation(o)})
	}
	for _, s := range keep {
		put(s)
	}
	return append(out, 0xFF, mEOI)
}

// extras names what Clean drops or shortens.
func extras(l layout) []string {
	seen := map[string]bool{}
	var out []string
	add := func(name string) {
		if !seen[name] {
			seen[name] = true
			out = append(out, name)
		}
	}
	for _, s := range l.segs {
		data, ok := kept(s)
		switch {
		case ok && len(data) == len(s.data):
		case ok:
			add("jfif thumbnail")
		case s.marker == mAPP1 && bytes.HasPrefix(s.data, idExif):
			// Clean's own segment is not an extra: the orientation alone,
			// and only for a photo that is not upright.
			if o := tiffOrientation(s.data[len(idExif):]); o <= 1 || !bytes.Equal(s.data, exifOrientation(o)) {
				add("exif")
			}
		case s.marker == mAPP1 && bytes.HasPrefix(s.data, idXMP):
			add("xmp")
		case s.marker == mCOM:
			add("comment")
		case s.marker >= mAPP0 && s.marker <= 0xEF:
			add(fmt.Sprintf("app%d", s.marker-mAPP0))
		default:
			add(fmt.Sprintf("segment %#x", s.marker))
		}
	}
	if l.stray > 0 {
		add("stray bytes")
	}
	if l.trailing > 0 {
		add("trailing data")
	}
	return out
}
