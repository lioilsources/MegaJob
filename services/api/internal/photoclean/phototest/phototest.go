// Package phototest makes photos the way a phone's camera writes them, for
// tests: a picture wrapped in EXIF with a GPS position, the phone's make and
// model, XMP, IPTC, a comment, a thumbnail and bytes after the image's end.
// It also reads the position back, with a reader of its own that shares no
// code with photoclean.
package phototest

import (
	"bytes"
	"encoding/binary"
)

// Lat and Lon are where the camera photo claims to have been taken (a
// public square in Prague), in degrees.
const (
	Lat = 50.0 + 5.0/60 + 14.51/3600
	Lon = 14.0 + 25.0/60 + 16.32/3600
)

// Leaks are texts of the camera's metadata. None may be found in a cleaned
// photo.
var Leaks = []string{"TESTCAM", "Phone X1", "2026:11:02 07:29", "GPSLatitude", "Test Owner", "Photoshop 3.0",
	"ns.adobe.com", "MPF-SECOND-IMAGE", "MOTION-PHOTO-VIDEO"}

// Camera wraps a plain JPEG in what a phone adds: a JFIF header with a
// thumbnail, EXIF (make, model, time, the given orientation, GPS), XMP with
// the position and the owner, a second-image index, IPTC, a comment, and a
// video behind the end of the image.
func Camera(pic []byte, orientation int) []byte {
	if len(pic) < 2 || pic[0] != 0xFF || pic[1] != 0xD8 {
		panic("phototest: not a jpeg")
	}
	out := []byte{0xFF, 0xD8}
	seg := func(marker byte, data []byte) {
		out = append(out, 0xFF, marker, byte((len(data)+2)>>8), byte(len(data)+2))
		out = append(out, data...)
	}
	seg(0xE0, []byte("JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x01\x01\xAA\xBB\xCC")) // a 1×1 thumbnail
	seg(0xE1, append([]byte("Exif\x00\x00"), tiff(orientation)...))
	seg(0xE1, []byte("http://ns.adobe.com/xap/1.0/\x00<x:xmpmeta xmlns:x=\"adobe:ns:meta/\"><rdf:Description "+
		"exif:GPSLatitude=\"50,5.2418N\" exif:GPSLongitude=\"14,25.2720E\" dc:creator=\"Test Owner\"/></x:xmpmeta>"))
	seg(0xE2, []byte("MPF\x00MM\x00\x2A MPF-SECOND-IMAGE"))
	seg(0xED, []byte("Photoshop 3.0\x008BIM\x04\x04\x00\x00\x00\x00\x00\x10By-line: Test Owner"))
	seg(0xFE, []byte("taken by Test Owner"))
	out = append(out, pic[2:]...)
	return append(out, "MOTION-PHOTO-VIDEO\x00\x01\x02\x03"...)
}

// tiff is a little-endian EXIF block: make, model, orientation, time and a
// GPS directory with latitude and longitude.
func tiff(orientation int) []byte {
	le := binary.LittleEndian
	maker, model, when := "TESTCAM\x00", "Phone X1\x00\x00", "2026:11:02 07:29:00\x00"
	const entries, gpsEntries = 5, 5
	makerAt := 8 + 2 + entries*12 + 4
	modelAt := makerAt + len(maker)
	whenAt := modelAt + len(model)
	gpsAt := whenAt + len(when)
	latAt := gpsAt + 2 + gpsEntries*12 + 4
	lonAt := latAt + 24
	t := make([]byte, lonAt+24)
	copy(t, "II")
	le.PutUint16(t[2:], 42)
	le.PutUint32(t[4:], 8)
	at := 8
	count := func(n int) {
		le.PutUint16(t[at:], uint16(n))
		at += 2
	}
	entry := func(tag, typ uint16, n uint32, value []byte) {
		le.PutUint16(t[at:], tag)
		le.PutUint16(t[at+2:], typ)
		le.PutUint32(t[at+4:], n)
		copy(t[at+8:at+12], value)
		at += 12
	}
	offset := func(v int) []byte { return le.AppendUint32(nil, uint32(v)) }
	const ascii, short, long, rational, byteT = 2, 3, 4, 5, 1

	count(entries)
	entry(0x010F, ascii, uint32(len(maker)), offset(makerAt))
	entry(0x0110, ascii, uint32(len(model)), offset(modelAt))
	entry(0x0112, short, 1, le.AppendUint16(nil, uint16(orientation)))
	entry(0x0132, ascii, uint32(len(when)), offset(whenAt))
	entry(0x8825, long, 1, offset(gpsAt))
	at += 4 // no further directory
	copy(t[makerAt:], maker)
	copy(t[modelAt:], model)
	copy(t[whenAt:], when)

	at = gpsAt
	count(gpsEntries)
	entry(0x0000, byteT, 4, []byte{2, 3, 0, 0})
	entry(0x0001, ascii, 2, []byte("N\x00"))
	entry(0x0002, rational, 3, offset(latAt))
	entry(0x0003, ascii, 2, []byte("E\x00"))
	entry(0x0004, rational, 3, offset(lonAt))
	dms := func(pos int, v ...uint32) {
		for i, x := range v {
			le.PutUint32(t[pos+4*i:], x)
		}
	}
	dms(latAt, 50, 1, 5, 1, 1451, 100)
	dms(lonAt, 14, 1, 25, 1, 1632, 100)
	return t
}

// GPS reads the position from a photo's EXIF, in degrees; ok is false when
// the photo carries none.
func GPS(b []byte) (lat, lon float64, ok bool) {
	i := bytes.Index(b, []byte("Exif\x00\x00"))
	if i < 0 {
		return 0, 0, false
	}
	t := b[i+6:]
	if len(t) < 8 {
		return 0, 0, false
	}
	var bo binary.ByteOrder = binary.LittleEndian
	if string(t[:2]) == "MM" {
		bo = binary.BigEndian
	}
	// find returns the value field of a tag in the directory at off.
	find := func(off uint32, tag uint16) ([]byte, bool) {
		if int(off)+2 > len(t) {
			return nil, false
		}
		n := int(bo.Uint16(t[off:]))
		for k := range n {
			e := int(off) + 2 + 12*k
			if e+12 > len(t) {
				return nil, false
			}
			if bo.Uint16(t[e:]) == tag {
				return t[e+8 : e+12], true
			}
		}
		return nil, false
	}
	gps, found := find(bo.Uint32(t[4:]), 0x8825)
	if !found {
		return 0, 0, false
	}
	dir := bo.Uint32(gps)
	degrees := func(tag, refTag uint16, negative byte) (float64, bool) {
		v, found := find(dir, tag)
		if !found || int(bo.Uint32(v))+24 > len(t) {
			return 0, false
		}
		r := t[bo.Uint32(v):]
		part := func(k int) float64 { return float64(bo.Uint32(r[8*k:])) / float64(bo.Uint32(r[8*k+4:])) }
		d := part(0) + part(1)/60 + part(2)/3600
		if ref, found := find(dir, refTag); found && ref[0] == negative {
			d = -d
		}
		return d, true
	}
	lat, okLat := degrees(0x0002, 0x0001, 'S')
	lon, okLon := degrees(0x0004, 0x0003, 'W')
	return lat, lon, okLat && okLon
}
