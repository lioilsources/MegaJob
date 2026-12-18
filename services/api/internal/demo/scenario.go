package demo

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"fmt"
	"regexp"
	"strings"
	"time"
)

// The demo job, in Czech: who is on it, the outline, the shifts and what
// the craftsmen wrote in the diary. Days are offsets from the day the demo
// is created, so the story always ends "today".
//
//go:embed koupelna.json
var koupelna []byte

// Craftsmen is how many craftsmen the demo job has.
const Craftsmen = 5

// People is how many phone numbers the demo needs: the coordinator, the
// craftsmen and the customer.
const People = Craftsmen + 2

type scenario struct {
	Workspace   string      `json:"workspace"` // %s is the day
	Site        siteSpec    `json:"site"`
	Project     projectSpec `json:"project"`
	Coordinator personSpec  `json:"coordinator"`
	Customer    personSpec  `json:"customer"`
	Craftsmen   []craftSpec `json:"craftsmen"`
	Outline     []nodeSpec  `json:"outline"`
	Shifts      []shiftSpec `json:"shifts"`
}

type siteSpec struct {
	Address      string  `json:"address"`
	Lat          float64 `json:"lat"`
	Lon          float64 `json:"lon"`
	RadiusM      int32   `json:"radius_m"`
	AccessNote   string  `json:"access_note"`
	BuildingNote string  `json:"building_note"`
}

type projectSpec struct {
	Title  string `json:"title"`
	Starts int    `json:"starts"`
	Ends   int    `json:"ends"`
}

type personSpec struct {
	Name   string `json:"name"`
	Locale string `json:"locale"`
	Role   string `json:"role"` // the customer's role on the job
}

type craftSpec struct {
	Key    string   `json:"key"`
	Name   string   `json:"name"`
	Locale string   `json:"locale"`
	Trades []string `json:"trades"`
	Rating int32    `json:"rating"`
	Note   string   `json:"note"`
}

type nodeSpec struct {
	Key      string     `json:"key"`
	Kind     string     `json:"kind"`
	Title    string     `json:"title"`
	Status   string     `json:"status"`
	Trades   []string   `json:"trades"`
	Start    int        `json:"start"`
	End      int        `json:"end"`
	Children []nodeSpec `json:"children"`
}

// Shift states of the scenario: how far the shift got.
const (
	stateOffered   = "offered"   // waits for the craftsman
	stateTaken     = "taken"     // accepted: held or firm, by the freeze time
	stateDeclined  = "declined"  // the craftsman said no
	stateReleased  = "released"  // taken and given back with a reason
	stateCancelled = "cancelled" // the coordinator cancelled it with a reason
	stateWorked    = "worked"    // arrival, photos, diary, departure
)

type shiftSpec struct {
	Key       string   `json:"key"`
	Node      string   `json:"node"`
	Craftsman string   `json:"craftsman"`
	Day       int      `json:"day"`
	From      string   `json:"from"`
	To        string   `json:"to"`
	Kind      string   `json:"kind"`
	Summary   string   `json:"summary"`
	Tasks     []string `json:"tasks"`
	State     string   `json:"state"`
	Reason    string   `json:"reason"`

	// A worked shift. What lies after the moment the demo is created is
	// left out, so today's shift stops where the day has got to.
	Arrive          string     `json:"arrive"`
	ArriveOffSite   bool       `json:"arrive_off_site"` // outside the radius (A2)
	Leave           string     `json:"leave"`
	LeaveSentAfter  int        `json:"leave_sent_after_min"` // waited in the app's queue (A3)
	Before          int        `json:"photos_before"`
	After           int        `json:"photos_after"`
	RepeatPhotoFrom string     `json:"repeat_photo_from"` // one photo of that shift again (A6)
	Diary           *diarySpec `json:"diary"`
}

type diarySpec struct {
	Percent   int      `json:"percent"`
	TasksDone []string `json:"tasks_done"`
	Note      string   `json:"note"`
	Material  string   `json:"material"`
}

var clockTime = regexp.MustCompile(`^([01][0-9]|2[0-3]):[0-5][0-9]$`)

// load reads the embedded scenario and checks that it hangs together, so a
// typo fails in a unit test and not half way through creating the demo.
func load() (scenario, error) {
	var sc scenario
	dec := json.NewDecoder(bytes.NewReader(koupelna))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&sc); err != nil {
		return sc, fmt.Errorf("demo scenario: %w", err)
	}
	if len(sc.Craftsmen) != Craftsmen {
		return sc, fmt.Errorf("demo scenario: %d craftsmen, want %d", len(sc.Craftsmen), Craftsmen)
	}
	crafts := map[string]bool{}
	for _, c := range sc.Craftsmen {
		if c.Key == "" || c.Name == "" || crafts[c.Key] {
			return sc, fmt.Errorf("demo scenario: craftsman %q", c.Key)
		}
		crafts[c.Key] = true
	}
	nodes := map[string]bool{}
	var walk func(ns []nodeSpec) error
	walk = func(ns []nodeSpec) error {
		for _, n := range ns {
			if n.Key == "" || n.Title == "" || nodes[n.Key] || n.End < n.Start {
				return fmt.Errorf("demo scenario: node %q", n.Key)
			}
			nodes[n.Key] = true
			if err := walk(n.Children); err != nil {
				return err
			}
		}
		return nil
	}
	if err := walk(sc.Outline); err != nil {
		return sc, err
	}
	shifts := map[string]shiftSpec{}
	for i, sh := range sc.Shifts {
		bad := func(what string) error { return fmt.Errorf("demo scenario: shift %q: %s", sh.Key, what) }
		switch {
		case sh.Key == "" || shifts[sh.Key].Key != "":
			return sc, bad("key")
		case !crafts[sh.Craftsman]:
			return sc, bad("craftsman")
		case !nodes[sh.Node]:
			return sc, bad("node")
		case !clockTime.MatchString(sh.From) || !clockTime.MatchString(sh.To) || sh.To <= sh.From:
			return sc, bad("window")
		case i > 0 && sh.Day < sc.Shifts[i-1].Day:
			return sc, bad("shifts go day by day")
		}
		switch sh.State {
		case stateOffered, stateDeclined:
		case stateTaken:
		case stateReleased, stateCancelled:
			if sh.Reason == "" {
				return sc, bad("reason")
			}
		case stateWorked:
			switch {
			case sh.Day > 0:
				return sc, bad("worked in the future")
			case !clockTime.MatchString(sh.Arrive) || !clockTime.MatchString(sh.Leave) || sh.Leave <= sh.Arrive:
				return sc, bad("arrive and leave")
			case sh.Before < 2 || sh.After < 2 || sh.Diary == nil:
				return sc, bad("a closed entry needs two photos before, two after and the diary")
			case sh.Diary.Percent < 0 || sh.Diary.Percent > 100:
				return sc, bad("percent")
			}
			if sh.RepeatPhotoFrom != "" {
				if from := shifts[sh.RepeatPhotoFrom]; from.State != stateWorked || from.Day >= sh.Day {
					return sc, bad("repeat_photo_from")
				}
			}
		default:
			return sc, bad("state")
		}
		// The rest is said and done on the day the demo is created.
		if sh.State != stateWorked && (sh.Day < 0 || sh.Day == 0 && sh.State != stateTaken) {
			return sc, bad("only worked shifts lie in the past")
		}
		shifts[sh.Key] = sh
	}
	return sc, nil
}

// at is the moment of a clock time on a day, in Prague, where the jobs are.
func at(day time.Time, clock string, prague *time.Location) time.Time {
	t, _ := time.Parse("15:04", clock)
	return time.Date(day.Year(), day.Month(), day.Day(), t.Hour(), t.Minute(), 0, 0, prague)
}

// FirstPhones returns the phone numbers of TEST_LOGINS ("phone:code,…") in
// the order they are written, at most People of them: the default cast of
// the demo. The codes are not read.
func FirstPhones(testLogins string) []string {
	var out []string
	for _, pair := range strings.Split(testLogins, ",") {
		phone, _, _ := strings.Cut(strings.TrimSpace(pair), ":")
		if phone = strings.TrimSpace(phone); phone != "" && len(out) < People {
			out = append(out, phone)
		}
	}
	return out
}
