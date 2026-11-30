package contacts

import "testing"

func TestDefaultsFollowRole(t *testing.T) {
	cases := map[string]map[string]bool{
		Manager:  {Presence: false, DailySummary: true, Approvals: true},
		Resident: {Presence: true, DailySummary: true, Approvals: false},
		Trusted:  {Presence: false, DailySummary: true, Approvals: true},
	}
	for role, want := range cases {
		if !Valid(role) {
			t.Fatalf("%s not valid", role)
		}
		got := Defaults(role)
		for ev, w := range want {
			if got[ev] != w {
				t.Errorf("%s %s = %v, want %v", role, ev, got[ev], w)
			}
		}
	}
	if Valid("owner") || Valid("") {
		t.Fatal("unexpected valid role")
	}
}
