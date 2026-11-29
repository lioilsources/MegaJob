package api

import (
	"context"
	"math"
	"net/http"
	"strings"
	"testing"

	"github.com/lioilsources/ol1n_platform_kit/ruian"
)

// netFixture: coordinator A with a workspace and one craftsman in its network.
func netFixture(t *testing.T) (hs *harness, coordA, wsA, craftsmanID string) {
	hs = newHarness(t)
	coordA = hs.signIn("+420600000021")
	wsA = hs.createWorkspace(coordA, "Studio A")
	if st, _ := hs.do("POST", "/v1/w/"+wsA+"/invites", "net-inv", coordA, map[string]any{"kind": "provider", "phone": "+420777200300"}); st != http.StatusCreated {
		t.Fatal(st)
	}
	link := hs.lastInviteToken()
	crafts := hs.signIn("+420777200300")
	if st, _ := hs.do("POST", "/v1/invites/"+link+"/accept", "net-acc", crafts, nil); st != http.StatusOK {
		t.Fatal(st)
	}
	net := hs.list(coordA, "/v1/w/"+wsA+"/providers")
	if len(net) != 1 {
		t.Fatalf("network %v", net)
	}
	e := net[0].(map[string]any)
	if e["phone"] != "+420777200300" || e["status"] != "active" {
		t.Fatalf("entry %v", e)
	}
	return hs, coordA, wsA, e["provider_id"].(string)
}

// Acceptance (1.4a, B4): a coordinator adds a trade that is not in the list
// and uses it at once; private notes stay in the workspace (B1).
func TestTradesAndNetwork(t *testing.T) {
	hs, coordA, wsA, pid := netFixture(t)

	has := func(token, slug string) bool {
		for _, x := range hs.list(token, "/v1/trade-tags") {
			if x.(map[string]any)["slug"] == slug {
				return true
			}
		}
		return false
	}
	if !has(coordA, "obkladac") {
		t.Fatal("global trade missing")
	}
	st, body := hs.do("POST", "/v1/trade-tags", "tag-1", coordA, map[string]any{"workspace_id": wsA, "label": "Spárování dlažby"})
	newSlug, _ := body["slug"].(string)
	if st != http.StatusCreated || !strings.HasPrefix(newSlug, "sparovani-dlazby-w") || body["workspace_id"] != wsA {
		t.Fatalf("new trade: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/trade-tags", "tag-2", coordA, map[string]any{"workspace_id": wsA, "label": "OBKLADY"}); body["slug"] != "obkladac" {
		t.Fatalf("synonym: %d %v", st, body)
	}
	if st, body = hs.do("POST", "/v1/trade-tags", "tag-3", coordA, map[string]any{"workspace_id": wsA, "label": "Плиточник"}); st != http.StatusCreated || !strings.HasPrefix(body["slug"].(string), "w") {
		t.Fatalf("cyrillic: %d %v", st, body)
	}
	// Use it at once.
	path := "/v1/w/" + wsA + "/providers/" + pid
	st, body = hs.do("PATCH", path, "patch-1", coordA, map[string]any{"trade_tags": []string{"obkladac", newSlug},
		"private_note": "spolehlivý, drahý", "private_rating": 4})
	if st != http.StatusOK || len(body["trade_tags"].([]any)) != 2 || body["private_rating"] != 4.0 || body["private_note"] != "spolehlivý, drahý" {
		t.Fatalf("patch: %d %v", st, body)
	}
	if st, body = hs.do("PATCH", path, "patch-2", coordA, map[string]any{"trade_tags": []string{"neexistuje"}}); st != http.StatusBadRequest || code(body) != "unknown_trade_tag" {
		t.Fatalf("unknown tag: %d %v", st, body)
	}
	if st, body = hs.do("PATCH", path, "patch-3", coordA, map[string]any{"private_rating": 0}); st != http.StatusOK || body["private_rating"] != nil {
		t.Fatalf("clear rating: %d %v", st, body)
	}

	// Coordinator B: no access to A's network, does not see A's own trade and
	// cannot use it.
	coordB := hs.signIn("+420600000022")
	wsB := hs.createWorkspace(coordB, "Studio B")
	if st, _ = hs.do("GET", "/v1/w/"+wsA+"/providers", "", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("B reads A's network: %d", st)
	}
	if st, _ = hs.do("PATCH", path, "patch-b", coordB, map[string]any{"private_note": "x"}); st != http.StatusNotFound {
		t.Fatalf("B patches A's network: %d", st)
	}
	if has(coordB, newSlug) {
		t.Fatal("B sees A's trade")
	}
	if st, body = hs.do("PATCH", "/v1/w/"+wsB+"/providers/"+pid, "patch-b2", coordB, map[string]any{"trade_tags": []string{newSlug}}); st != http.StatusBadRequest {
		t.Fatalf("B uses A's trade: %d %v", st, body)
	}
	// Phone numbers: B reads only itself, A reads itself and its craftsman.
	for phone, want := range map[string]int{"+420600000022": 1, "+420600000021": 2} {
		var n int
		if err := hs.asUser(phone, "SELECT count(*) FROM users", &n); err != nil || n != want {
			t.Fatalf("%s sees %d users, want %d: %v", phone, n, want, err)
		}
	}
}

// Sites from RÚIAN or a map point, geofence radius, isolation (B1).
func TestSites(t *testing.T) {
	hs, coordA, wsA, _ := netFixture(t)
	if _, err := ruian.SeedSample(context.Background(), hs.pool); err != nil {
		t.Fatal(err)
	}
	addrs := hs.list(coordA, "/v1/addresses?q=Dejvick%C3%A1%201")
	if len(addrs) == 0 {
		t.Fatal("no address found")
	}
	a := addrs[0].(map[string]any)
	if !strings.Contains(a["label"].(string), "Dejvická") || math.Abs(a["lat"].(float64)-50.1) > 0.1 {
		t.Fatalf("address %v", a)
	}
	sites := "/v1/w/" + wsA + "/sites"
	st, body := hs.do("POST", sites, "site-1", coordA, map[string]any{"ruian_id": a["ruian_id"], "access_note": "klíč u sousedky"})
	if st != http.StatusCreated || body["address_text"] != a["label"] || body["geofence_radius_m"] != 150.0 || body["lat"] != a["lat"] {
		t.Fatalf("site from RÚIAN: %d %v", st, body)
	}
	id := body["id"]
	if st, body = hs.do("POST", sites, "site-1", coordA, map[string]any{"ruian_id": a["ruian_id"], "access_note": "klíč u sousedky"}); body["id"] != id {
		t.Fatalf("site replay: %d %v", st, body)
	}
	if st, body = hs.do("POST", sites, "site-2", coordA, map[string]any{"address_text": "Chata u lesa", "lat": 49.5, "lon": 15.2, "geofence_radius_m": 300}); st != http.StatusCreated {
		t.Fatalf("site from point: %d %v", st, body)
	}
	if st, body = hs.do("POST", sites, "site-3", coordA, map[string]any{"address_text": "Bez polohy"}); st != http.StatusBadRequest || code(body) != "location_required" {
		t.Fatalf("no location: %d %v", st, body)
	}
	if st, body = hs.do("PATCH", sites+"/"+id.(string), "site-4", coordA, map[string]any{"geofence_radius_m": 200}); st != http.StatusOK || body["geofence_radius_m"] != 200.0 || body["access_note"] != "klíč u sousedky" {
		t.Fatalf("patch site: %d %v", st, body)
	}
	if got := hs.list(coordA, sites); len(got) != 2 {
		t.Fatalf("sites %v", got)
	}
	coordB := hs.signIn("+420600000023")
	hs.createWorkspace(coordB, "Studio B")
	if st, _ = hs.do("GET", sites, "", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("B lists A's sites: %d", st)
	}
	if st, _ = hs.do("PATCH", sites+"/"+id.(string), "site-b", coordB, map[string]any{"access_note": "x"}); st != http.StatusNotFound {
		t.Fatalf("B patches A's site: %d", st)
	}
	var n int
	if err := hs.asUser("+420600000023", "SELECT count(*) FROM sites", &n); err != nil || n != 0 {
		t.Fatalf("B sees %d sites: %v", n, err)
	}
}
