package api

import (
	"context"
	"net/http"
	"strings"
	"testing"

	"github.com/google/uuid"
)

func (hs *harness) auditActions(entityID string) string {
	hs.t.Helper()
	var out *string
	if err := hs.pool.QueryRow(context.Background(), `SELECT string_agg(action, ',' ORDER BY occurred_at, id)
		FROM audit_events WHERE entity_id = $1`, entityID).Scan(&out); err != nil {
		hs.t.Fatal(err)
	}
	if out == nil {
		return ""
	}
	return *out
}

// Acceptance (1.4d, C1 and the rest of B3): a coordinator offers a shift on
// an outline node; it starts as offered. Inserting a layer keeps the shift
// on its node; a node with live shifts cannot be deleted. Changes and the
// cancel reason are audited (A12).
func TestShifts(t *testing.T) {
	hs, coordA, _, providerID, nodes := outlineFixture(t)
	job := strings.TrimSuffix(nodes, "/nodes")
	shiftsPath := job + "/shifts"
	hs.node(coordA, nodes, "sh-n1", map[string]any{"kind": "layer", "title": "Bourání"})
	inst := hs.node(coordA, nodes, "sh-n2", map[string]any{"kind": "layer", "title": "Instalace"})
	water := hs.node(coordA, nodes, "sh-n3", map[string]any{"kind": "package", "title": "Voda", "parent_id": inst})

	offer := map[string]any{"node_id": water, "provider_id": providerID, "planned_date": "2026-12-03",
		"window_start": "07:30", "window_end": "15:30", "kind": "day", "task_summary": "Rozvody vody",
		"tasks": []string{"Rozvody", " ", "Tlaková zkouška"}}
	st, sh := hs.do("POST", shiftsPath, "sh-1", coordA, offer)
	if st != http.StatusCreated || sh["status"] != "offered" || sh["node_title"] != "Voda" || sh["window_start"] != "07:30" ||
		sh["planned_date"] != "2026-12-03" || len(sh["tasks"].([]any)) != 2 || sh["member_id"] == nil {
		t.Fatalf("offer: %d %v", st, sh)
	}
	id := sh["id"].(string)
	if st, again := hs.do("POST", shiftsPath, "sh-1", coordA, offer); st != http.StatusCreated || again["id"] != id {
		t.Fatalf("offer replay: %d %v", st, again)
	}
	bad := []struct {
		name, code string
		change     map[string]any
	}{
		{"window backwards", "invalid_window", map[string]any{"window_start": "15:00", "window_end": "07:00"}},
		{"not a time", "invalid_window", map[string]any{"window_start": "25:00"}},
		{"stranger", "unknown_member", map[string]any{"provider_id": uuid.NewString()}},
		{"foreign node", "unknown_node", map[string]any{"node_id": uuid.NewString()}},
		{"kind", "bad_request", map[string]any{"kind": "week"}},
	}
	for i, b := range bad {
		body := map[string]any{}
		for k, v := range offer {
			body[k] = v
		}
		for k, v := range b.change {
			body[k] = v
		}
		if st, out := hs.do("POST", shiftsPath, "sh-bad-"+string(rune('a'+i)), coordA, body); st != http.StatusBadRequest || (b.code != "bad_request" && code(out) != b.code) {
			t.Fatalf("%s: %d %v", b.name, st, out)
		}
	}

	// B3: a new layer between two existing ones leaves the shift on its node.
	hs.node(coordA, nodes, "sh-n4", map[string]any{"kind": "layer", "title": "Elektro", "position": 1})
	if got := titles(t, hs.list(coordA, nodes), ""); got != "Bourání,Elektro,Instalace" {
		t.Fatalf("outline %s", got)
	}
	if list := hs.list(coordA, shiftsPath); len(list) != 1 || list[0].(map[string]any)["node_id"] != water {
		t.Fatalf("shifts after insert %v", list)
	}
	if st, body := hs.do("DELETE", nodes+"/"+inst, "sh-del-1", coordA, nil); st != http.StatusConflict || code(body) != "node_has_shifts" {
		t.Fatalf("delete node with shift: %d %v", st, body)
	}

	// Cancel needs a reason; afterwards the node can go.
	path := shiftsPath + "/" + id
	if st, body := hs.do("PATCH", path, "sh-c0", coordA, map[string]any{"cancel": true}); st != http.StatusBadRequest || code(body) != "reason_required" {
		t.Fatalf("cancel without reason: %d %v", st, body)
	}
	if got := patch(t, hs, coordA, path, "sh-c1", map[string]any{"cancel": true, "reason": "Zákazník posunul termín"}); got["status"] != "cancelled" {
		t.Fatalf("cancel: %v", got)
	}
	patch(t, hs, coordA, path, "sh-c2", map[string]any{"cancel": true, "reason": "znovu"})
	if st, _ := hs.do("DELETE", nodes+"/"+inst, "sh-del-2", coordA, nil); st != http.StatusNoContent {
		t.Fatalf("delete node after cancel: %d", st)
	}
	if list := hs.list(coordA, shiftsPath); len(list) != 1 || list[0].(map[string]any)["node_id"] != nil {
		t.Fatalf("cancelled shift after node delete %v", list)
	}
	if got := hs.auditActions(id); got != "shift.create,shift.cancel" {
		t.Fatalf("audit %s", got)
	}
	var reason string
	if err := hs.pool.QueryRow(context.Background(), `SELECT diff->>'reason' FROM audit_events WHERE entity_id = $1
		AND action = 'shift.cancel'`, id).Scan(&reason); err != nil || reason != "Zákazník posunul termín" {
		t.Fatalf("cancel reason %q: %v", reason, err)
	}

	// A declined shift that changes is offered again (C3); a held one keeps
	// its date and time.
	st, sh2 := hs.do("POST", shiftsPath, "sh-2", coordA, map[string]any{"provider_id": providerID, "planned_date": "2026-12-04",
		"window_start": "08:00", "window_end": "10:00", "kind": "micro"})
	if st != http.StatusCreated || sh2["node_id"] != nil {
		t.Fatalf("second offer: %d %v", st, sh2)
	}
	id2 := sh2["id"].(string)
	setStatus := func(status string) {
		if _, err := hs.pool.Exec(context.Background(), "UPDATE shifts SET status = $1 WHERE id = $2", status, id2); err != nil {
			t.Fatal(err)
		}
	}
	setStatus("declined")
	if got := patch(t, hs, coordA, shiftsPath+"/"+id2, "sh-r1", map[string]any{"planned_date": "2026-12-05"}); got["status"] != "offered" || got["planned_date"] != "2026-12-05" {
		t.Fatalf("re-offer: %v", got)
	}
	setStatus("held")
	if st, body := hs.do("PATCH", shiftsPath+"/"+id2, "sh-r2", coordA, map[string]any{"window_end": "11:00"}); st != http.StatusConflict || code(body) != "shift_held" {
		t.Fatalf("change held shift: %d %v", st, body)
	}
	if got := hs.auditActions(id2); got != "shift.create,shift.reoffer" {
		t.Fatalf("audit %s", got)
	}

	// Other workspaces see nothing (B1).
	coordB := hs.signIn("+420600000051")
	hs.createWorkspace(coordB, "Studio B")
	if st, _ := hs.do("GET", shiftsPath, "", coordB, nil); st != http.StatusNotFound {
		t.Fatalf("B lists A's shifts: %d", st)
	}
	if st, _ := hs.do("POST", shiftsPath, "sh-b", coordB, offer); st != http.StatusNotFound {
		t.Fatalf("B offers on A's job: %d", st)
	}
	var n int
	if err := hs.asUser("+420600000051", "SELECT count(*) FROM shifts", &n); err != nil || n != 0 {
		t.Fatalf("B sees %d shifts: %v", n, err)
	}
}
