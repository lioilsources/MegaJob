-- Outline of a job (increment 1.4c). All run under app.RLS.AsUser; a crew
-- lead sees and writes only what the project_nodes policies allow.

-- name: ListNodes :many
SELECT id, parent_id, kind, title, trade_tags, position, status, planned_start, planned_end, delegated_provider_id
FROM project_nodes WHERE project_id = @project_id
ORDER BY parent_id NULLS FIRST, position, id;

-- name: GetNode :one
SELECT id, parent_id, kind, title, trade_tags, position, status, planned_start, planned_end, delegated_provider_id
FROM project_nodes WHERE project_id = @project_id AND id = @id;

-- name: CountChildren :one
SELECT count(*)::int FROM project_nodes
WHERE project_id = @project_id AND parent_id IS NOT DISTINCT FROM sqlc.narg(parent_id)::uuid;

-- name: ShiftSiblings :exec
-- Opens (delta 1) or closes (delta -1) a gap at position from.
UPDATE project_nodes SET position = position + @delta::int
WHERE project_id = @project_id AND parent_id IS NOT DISTINCT FROM sqlc.narg(parent_id)::uuid
  AND position >= @from_position::int;

-- name: InsertNode :exec
-- No RETURNING: a crew lead's new row is not yet visible to its own policy.
INSERT INTO project_nodes (id, org_id, project_id, parent_id, kind, title, trade_tags, position, planned_start, planned_end)
VALUES (@id, @org_id, @project_id, sqlc.narg(parent_id), @kind, @title, @trade_tags, @position,
        sqlc.narg(planned_start), sqlc.narg(planned_end));

-- name: UpdateNode :exec
UPDATE project_nodes SET kind = @kind, title = @title, trade_tags = @trade_tags, status = @status,
  planned_start = sqlc.narg(planned_start), planned_end = sqlc.narg(planned_end),
  delegated_provider_id = sqlc.narg(delegated_provider_id)
WHERE project_id = @project_id AND id = @id;

-- name: MoveNode :exec
UPDATE project_nodes SET parent_id = sqlc.narg(parent_id), position = @position
WHERE project_id = @project_id AND id = @id;

-- name: DeleteNode :exec
DELETE FROM project_nodes WHERE project_id = @project_id AND id = @id;

-- name: SubtreeIDs :many
WITH RECURSIVE sub AS (
  SELECT n.id FROM project_nodes n WHERE n.project_id = @project_id AND n.id = @id
  UNION
  SELECT c.id FROM project_nodes c JOIN sub ON c.parent_id = sub.id
)
SELECT id FROM sub;

-- name: LeadsInProject :one
-- Whether the caller leads a crew that has a node of the job delegated.
SELECT EXISTS (SELECT 1 FROM project_nodes WHERE project_id = @project_id AND org_id = @org_id
               AND id IN (SELECT app_user_delegated_node_ids()))::bool;

-- name: WritableByLead :many
-- Nodes of the job strictly below a node delegated to the caller's crew.
SELECT n.id FROM project_nodes n
WHERE n.project_id = @project_id AND n.parent_id IN (SELECT app_user_delegated_node_ids());

-- name: ActiveInNetwork :one
SELECT EXISTS (SELECT 1 FROM workspace_providers WHERE org_id = @org_id AND provider_id = @provider_id
               AND status = 'active')::bool;
