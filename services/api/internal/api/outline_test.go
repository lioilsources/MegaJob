package api

import (
	"context"
	"net/http"
	"sort"
	"strings"
	"testing"
)

// outlineFixture: coordinator A, a running job and a craftsman (crew lead)
// in A's network.
func outlineFixture(t *testing.T) (hs *harness, coordA, wsA, providerID, nodes string) {
	hs, coordA, wsA, providerID = netFixture(t)
	ws := "/v1/w/" + wsA
	st, site := hs.do("POST", ws+"/sites", "ol-site", coordA, map[string]any{"address_text": "Dejvická 1, Praha", "lat": 50.1, "lon": 14.39})
	if st != http.StatusCreated {
		t.Fatalf("site: %d %v", st, site)
	}
	st, job := hs.do("POST", ws+"/projects", "ol-job", coordA, map[string]any{"site_id": site["id"], "title": "Byt Dejvická"})
	if st != http.StatusCreated {
		t.Fatalf("job: %d %v", st, job)
	}
	return hs, coordA, wsA, providerID, ws + "/projects/" + job["id"].(string) + "/nodes"
}

// titles returns the titles under parent ("" = top level) in order and
// fails unless positions are 0..n-1.
func titles(t *testing.T, list []any, parent string) string {
	t.Helper()
	type n struct {
		pos   int
		title string
	}
	var ns []n
	for _, x := range list {
		m := x.(map[string]any)
		p, _ := m["parent_id"].(string)
		if p == parent {
			ns = append(ns, n{int(m["position"].(float64)), m["title"].(string)})
		}
	}
	sort.Slice(ns, func(i, j int) bool { return ns[i].pos < ns[j].pos })
	out := make([]string, len(ns))
	for i, x := range ns {
		if x.pos != i {
			t.Fatalf("positions not dense under %q: %v", parent, ns)
		}
		out[i] = x.title
	}
	return strings.Join(out, ",")
}

func (hs *harness) node(token, path, key string, body map[string]any) string {
	hs.t.Helper()
	st, n := hs.do("POST", path, key, token, body)
	if st != http.StatusCreated {
		hs.t.Fatalf("create node %v: %d %v", body, st, n)
	}
	return n["id"].(string)
}

// Acceptance (1.4c, B3): a coordinator inserts a new layer between two
// existing ones in a running job, moves nodes, order stays right, every
// change is audited.
func TestOutlineInsertAndMove(t *testing.T) {
	hs, coordA, wsA, _, nodes := outlineFixture(t)
	job := strings.TrimSuffix(nodes, "/nodes")
	patch(t, hs, coordA, job, "ol-run", map[string]any{"status": "active"})

	hs.node(coordA, nodes, "ol-1", map[string]any{"kind": "layer", "title": "Bourání"})
	inst := hs.node(coordA, nodes, "ol-2", map[string]any{"kind": "layer", "title": "Instalace"})
	tiles := hs.node(coordA, nodes, "ol-3", map[string]any{"kind": "layer", "title": "Obklady", "trade_tags": []string{"obkladac"}})
	elec := hs.node(coordA, nodes, "ol-4", map[string]any{"kind": "layer", "title": "Elektro", "position": 1})
	if again := hs.node(coordA, nodes, "ol-4", map[string]any{"kind": "layer", "title": "Elektro", "position": 1}); again != elec {
		t.Fatal("create replay made a new node")
	}
	water := hs.node(coordA, nodes, "ol-5", map[string]any{"kind": "package", "title": "Voda", "parent_id": inst})
	drain := hs.node(coordA, nodes, "ol-6", map[string]any{"kind": "package", "title": "Odpady", "parent_id": inst,
		"planned_start": "2026-12-03", "planned_end": "2026-12-04"})
	list := hs.list(coordA, nodes)
	if got := titles(t, list, ""); got != "Bourání,Elektro,Instalace,Obklady" {
		t.Fatalf("top level %s", got)
	}
	if got := titles(t, list, inst); got != "Voda,Odpady" {
		t.Fatalf("under Instalace %s", got)
	}
	if st, body := hs.do("POST", nodes, "ol-bad", coordA, map[string]any{"kind": "layer", "title": "X", "trade_tags": []string{"nope"}}); st != http.StatusBadRequest || code(body) != "unknown_trade_tag" {
		t.Fatalf("unknown tag: %d %v", st, body)
	}

	move := func(key, id string, body map[string]any) (int, map[string]any) {
		return hs.do("POST", nodes+"/"+id+"/move", key, coordA, body)
	}
	if st, body := move("ol-m1", tiles, map[string]any{"position": 0}); st != http.StatusOK || body["position"] != 0.0 {
		t.Fatalf("move up: %d %v", st, body)
	}
	if st, body := move("ol-m2", drain, map[string]any{"parent_id": elec, "position": 5}); st != http.StatusOK || body["parent_id"] != elec || body["position"] != 0.0 {
		t.Fatalf("move across: %d %v", st, body)
	}
	if st, body := move("ol-m3", inst, map[string]any{"parent_id": water, "position": 0}); st != http.StatusBadRequest || code(body) != "invalid_move" {
		t.Fatalf("move into own subtree: %d %v", st, body)
	}
	list = hs.list(coordA, nodes)
	if got := titles(t, list, ""); got != "Obklady,Bourání,Elektro,Instalace" {
		t.Fatalf("after moves %s", got)
	}
	if titles(t, list, inst) != "Voda" || titles(t, list, elec) != "Odpady" {
		t.Fatalf("children after move: %v", list)
	}

	// Delete closes the gap and takes the subtree along.
	if st, _ := hs.do("DELETE", nodes+"/"+elec, "ol-d1", coordA, nil); st != http.StatusNoContent {
		t.Fatalf("delete: %d", st)
	}
	list = hs.list(coordA, nodes)
	if got := titles(t, list, ""); got != "Obklady,Bourání,Instalace" || len(list) != 4 {
		t.Fatalf("after delete %s (%d nodes)", got, len(list))
	}

	// Other workspaces see nothing (B1); viewers only read.
	coordB := hs.signIn("+420600000041")
	hs.createWorkspace(coordB, "Studio B")
	if st, _ := hs.do("GET", nodes, "", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("B lists A's outline: %d", st)
	}
	if st, _ := hs.do("POST", nodes, "ol-b", coordB, map[string]any{"kind": "layer", "title": "X"}); st != http.StatusNotFound {
		t.Fatalf("B writes A's outline: %d", st)
	}
	var n int
	if err := hs.asUser("+420600000041", "SELECT count(*) FROM project_nodes", &n); err != nil || n != 0 {
		t.Fatalf("B sees %d nodes: %v", n, err)
	}

	var actions string
	if err := hs.pool.QueryRow(context.Background(), `SELECT string_agg(action, ',' ORDER BY occurred_at, id) FROM audit_events
		WHERE entity = 'project_node' AND org_id = $1`, wsA).Scan(&actions); err != nil {
		t.Fatal(err)
	}
	if actions != "node.create,node.create,node.create,node.create,node.create,node.create,node.move,node.move,node.delete" {
		t.Fatalf("audit %s", actions)
	}
}

// Acceptance (1.4c, B6): a crew lead adds and changes nodes only below the
// node the coordinator delegated to the crew; customers read the outline.
func TestOutlineDelegation(t *testing.T) {
	hs, coordA, _, providerID, nodes := outlineFixture(t)
	demo := hs.node(coordA, nodes, "dl-1", map[string]any{"kind": "layer", "title": "Bourání"})
	inst := hs.node(coordA, nodes, "dl-2", map[string]any{"kind": "layer", "title": "Instalace"})
	water := hs.node(coordA, nodes, "dl-3", map[string]any{"kind": "package", "title": "Voda", "parent_id": inst})

	lead := hs.signIn("+420777200300")
	if st, _ := hs.do("GET", nodes, "", lead, nil); st != http.StatusNotFound {
		t.Fatalf("lead before delegation: %d", st)
	}
	if st, body := hs.do("PATCH", nodes+"/"+inst, "dl-del", coordA, map[string]any{"delegated_provider_id": providerID}); st != http.StatusOK || body["delegated_provider_id"] != providerID {
		t.Fatalf("delegate: %d %v", st, body)
	}

	list := hs.list(lead, nodes)
	if len(list) != 2 {
		t.Fatalf("lead sees %v", list)
	}
	for _, x := range list {
		m := x.(map[string]any)
		if want := m["id"] == water; m["editable"] != want {
			t.Fatalf("editable %v", m)
		}
	}
	tap := hs.node(lead, nodes, "dl-l1", map[string]any{"kind": "package", "title": "Baterie", "parent_id": inst})
	hs.node(lead, nodes, "dl-l2", map[string]any{"kind": "package", "title": "Ventil", "parent_id": water})
	if st, body := hs.do("PATCH", nodes+"/"+water, "dl-l3", lead, map[string]any{"status": "in_progress", "title": "Voda a topení"}); st != http.StatusOK || body["status"] != "in_progress" {
		t.Fatalf("lead patches below: %d %v", st, body)
	}
	if st, body := hs.do("POST", nodes+"/"+tap+"/move", "dl-l4", lead, map[string]any{"parent_id": inst, "position": 0}); st != http.StatusOK || body["position"] != 0.0 {
		t.Fatalf("lead moves below: %d %v", st, body)
	}

	denied := []struct {
		name, method, path string
		body               map[string]any
		status             int
	}{
		{"top level", "POST", nodes, map[string]any{"kind": "layer", "title": "X"}, http.StatusForbidden},
		{"under other layer", "POST", nodes, map[string]any{"kind": "package", "title": "X", "parent_id": demo}, http.StatusForbidden},
		{"delegated node itself", "PATCH", nodes + "/" + inst, map[string]any{"title": "X"}, http.StatusForbidden},
		{"other layer", "PATCH", nodes + "/" + demo, map[string]any{"title": "X"}, http.StatusNotFound},
		{"delegate", "PATCH", nodes + "/" + water, map[string]any{"delegated_provider_id": providerID}, http.StatusForbidden},
		{"move out", "POST", nodes + "/" + water + "/move", map[string]any{"position": 0}, http.StatusForbidden},
		{"move delegated node", "POST", nodes + "/" + inst + "/move", map[string]any{"position": 0}, http.StatusForbidden},
		{"delete delegated node", "DELETE", nodes + "/" + inst, nil, http.StatusForbidden},
	}
	for i, d := range denied {
		if st, body := hs.do(d.method, d.path, "dl-deny-"+string(rune('a'+i)), lead, d.body); st != d.status {
			t.Fatalf("%s: %d %v", d.name, st, body)
		}
	}
	// The database refuses the same, whatever the code does.
	var n int
	if err := hs.asUser("+420777200300", "WITH u AS (UPDATE project_nodes SET title = 'x' WHERE id = '"+demo+"' OR id = '"+inst+"' RETURNING 1) SELECT count(*) FROM u", &n); err != nil || n != 0 {
		t.Fatalf("lead updated %d nodes outside: %v", n, err)
	}

	list = hs.list(coordA, nodes)
	if got := titles(t, list, inst); got != "Baterie,Voda a topení" {
		t.Fatalf("under Instalace %s", got)
	}
	if got := titles(t, list, ""); got != "Bourání,Instalace" {
		t.Fatalf("top level %s", got)
	}

	// Customers read the outline, without crews.
	st, _ := hs.do("POST", strings.TrimSuffix(nodes, "/nodes")+"/contacts", "dl-c", coordA, map[string]any{"phone": "+420777300501", "role": "manager"})
	if st != http.StatusCreated {
		t.Fatalf("invite contact: %d", st)
	}
	tok := hs.lastInviteToken()
	cust := hs.signIn("+420777300501")
	if st, _ := hs.do("POST", "/v1/invites/"+tok+"/accept", "dl-c-acc", cust, nil); st != http.StatusOK {
		t.Fatalf("accept: %d", st)
	}
	pid := strings.Split(nodes, "/")[5]
	out := hs.list(cust, "/v1/projects/"+pid+"/outline")
	if len(out) != len(list) || titles(t, out, "") != "Bourání,Instalace" {
		t.Fatalf("customer outline %v", out)
	}
	for _, x := range out {
		if _, ok := x.(map[string]any)["delegated_provider_id"]; ok {
			t.Fatalf("customer sees crews: %v", x)
		}
	}
	if st, _ := hs.do("GET", nodes, "", cust, nil); st != http.StatusNotFound {
		t.Fatalf("customer reads the workspace outline: %d", st)
	}

	// Taking the delegation back ends the lead's access.
	patch(t, hs, coordA, nodes+"/"+inst, "dl-undel", map[string]any{"clear_delegation": true})
	if st, _ := hs.do("GET", nodes, "", lead, nil); st != http.StatusNotFound {
		t.Fatalf("lead after undelegation: %d", st)
	}
}
