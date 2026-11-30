-- Shifts (increment 1.4d). All run under app.RLS.AsUser.

-- name: InsertShift :one
INSERT INTO shifts (org_id, project_id, node_id, provider_id, member_id, planned_date, window_start, window_end,
                    kind, task_summary, tasks)
VALUES (@org_id, @project_id, sqlc.narg(node_id), @provider_id, @member_id, @planned_date,
        (@window_start::text)::time, (@window_end::text)::time, @kind, @task_summary, @tasks)
RETURNING id;

-- name: GetShift :one
SELECT s.id, s.project_id, s.node_id, coalesce(n.title, '')::text AS node_title, s.provider_id, s.member_id,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name, s.planned_date,
       to_char(s.window_start, 'HH24:MI')::text AS window_start, to_char(s.window_end, 'HH24:MI')::text AS window_end,
       s.kind, s.task_summary, s.tasks, s.status, s.firm_at, s.release_reason, s.check_in_at, s.check_in_verified,
       s.check_out_at, s.created_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN project_nodes n ON n.id = s.node_id
WHERE s.org_id = @org_id AND s.project_id = @project_id AND s.id = @id;

-- name: ListShifts :many
SELECT s.id, s.project_id, s.node_id, coalesce(n.title, '')::text AS node_title, s.provider_id, s.member_id,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name, s.planned_date,
       to_char(s.window_start, 'HH24:MI')::text AS window_start, to_char(s.window_end, 'HH24:MI')::text AS window_end,
       s.kind, s.task_summary, s.tasks, s.status, s.firm_at, s.release_reason, s.check_in_at, s.check_in_verified,
       s.check_out_at, s.created_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN project_nodes n ON n.id = s.node_id
WHERE s.org_id = @org_id AND s.project_id = @project_id
ORDER BY s.planned_date, s.window_start, s.id;

-- name: LockShift :one
SELECT id, node_id, provider_id, member_id, planned_date, to_char(window_start, 'HH24:MI')::text AS window_start,
       to_char(window_end, 'HH24:MI')::text AS window_end, kind, task_summary, tasks, status, release_reason
FROM shifts WHERE org_id = @org_id AND project_id = @project_id AND id = @id FOR UPDATE;

-- name: UpdateShift :exec
UPDATE shifts SET node_id = sqlc.narg(node_id), provider_id = @provider_id, member_id = @member_id,
  planned_date = @planned_date, window_start = (@window_start::text)::time, window_end = (@window_end::text)::time,
  kind = @kind, task_summary = @task_summary, tasks = @tasks, status = @status,
  release_reason = sqlc.narg(release_reason)
WHERE org_id = @org_id AND id = @id;

-- name: CrewMember :one
-- A member of a provider in the workspace's active network; without
-- member_id the crew's lead.
SELECT pm.id FROM provider_members pm
JOIN workspace_providers wp ON wp.provider_id = pm.provider_id AND wp.org_id = @org_id AND wp.status = 'active'
WHERE pm.provider_id = @provider_id AND (sqlc.narg(member_id)::uuid IS NULL OR pm.id = sqlc.narg(member_id)::uuid)
ORDER BY pm.is_lead DESC, pm.created_at, pm.id LIMIT 1;

-- name: NodeInProject :one
SELECT EXISTS (SELECT 1 FROM project_nodes WHERE project_id = @project_id AND id = @id)::bool;

-- name: LiveShiftsUnder :one
-- Shifts that still matter under a node's subtree; deleting it would lose them.
SELECT node_live_shifts(@id::uuid)::int;
