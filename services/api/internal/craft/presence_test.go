package craft

import "testing"

func TestVerdict(t *testing.T) {
	cases := []struct {
		metres           float64
		radius, accuracy int
		within           bool
		bucket           string
	}{
		{40, 150, 15, true, "in"},
		{150, 150, 0, true, "in"},
		{240, 150, 90, true, "in"},     // a poor fix widens the radius
		{300, 150, 500, false, "near"}, // but by 100 m at most
		{500, 150, 0, false, "near"},
		{2000, 150, 20, false, "far"},
		{160, 150, -5, false, "near"}, // a negative accuracy adds nothing
	}
	for _, c := range cases {
		w, b := Verdict(c.metres, c.radius, c.accuracy)
		if w != c.within || b != c.bucket {
			t.Errorf("Verdict(%v, %d, %d) = %v %s, want %v %s", c.metres, c.radius, c.accuracy, w, b, c.within, c.bucket)
		}
	}
}
