-- Craftsman side of shifts (increment 1.5a). A craftsman is not a member of
-- the workspaces that offer them work, so these run as system code and
-- always filter by the caller (provider_members.user_id).

-- name: CraftShifts :many
SELECT s.id, s.org_id, o.name AS workspace_name, p.title AS project_title, coalesce(n.title, '')::text AS node_title,
       si.address_text, si.access_note, s.planned_date,
       to_char(s.window_start, 'HH24:MI')::text AS window_start, to_char(s.window_end, 'HH24:MI')::text AS window_end,
       s.kind, s.task_summary, s.tasks, s.status, s.firm_at,
       (((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') - make_interval(hours => o.shift_freeze_hours))::timestamptz AS freeze_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id AND pm.user_id = @user_id
JOIN organizations o ON o.id = s.org_id
JOIN projects p ON p.id = s.project_id
JOIN sites si ON si.id = p.site_id
LEFT JOIN project_nodes n ON n.id = s.node_id
WHERE s.planned_date BETWEEN @from_date::date AND @to_date::date AND s.status <> 'cancelled'
ORDER BY s.planned_date, s.window_start, s.id;

-- name: CraftShift :one
-- One shift for its member or the crew's lead.
SELECT s.id, s.org_id, o.name AS workspace_name, p.title AS project_title, coalesce(n.title, '')::text AS node_title,
       si.address_text, si.access_note, s.planned_date,
       to_char(s.window_start, 'HH24:MI')::text AS window_start, to_char(s.window_end, 'HH24:MI')::text AS window_end,
       s.kind, s.task_summary, s.tasks, s.status, s.firm_at,
       (((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') - make_interval(hours => o.shift_freeze_hours))::timestamptz AS freeze_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
JOIN organizations o ON o.id = s.org_id
JOIN projects p ON p.id = s.project_id
JOIN sites si ON si.id = p.site_id
LEFT JOIN project_nodes n ON n.id = s.node_id
WHERE s.id = @id AND (pm.user_id = @user_id OR EXISTS (
  SELECT 1 FROM provider_members lead WHERE lead.provider_id = s.provider_id AND lead.user_id = @user_id AND lead.is_lead));

-- name: LockCraftShift :one
SELECT s.id, s.org_id, s.project_id, s.status, s.planned_date, pm.display_name, pm.id AS member_id,
       pm.user_id AS member_user_id,
       (((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') - make_interval(hours => o.shift_freeze_hours))::timestamptz AS freeze_at,
       ((s.planned_date + s.window_end) AT TIME ZONE 'Europe/Prague')::timestamptz AS ends_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
JOIN organizations o ON o.id = s.org_id
WHERE s.id = @id AND (pm.user_id = @user_id OR EXISTS (
  SELECT 1 FROM provider_members lead WHERE lead.provider_id = s.provider_id AND lead.user_id = @user_id AND lead.is_lead))
FOR UPDATE OF s;

-- name: SetShiftStatus :exec
UPDATE shifts SET status = @status, firm_at = coalesce(sqlc.narg(firm_at), firm_at),
  release_reason = coalesce(sqlc.narg(release_reason), release_reason)
WHERE id = @id;

-- name: FreezeDue :many
-- Held shifts whose freeze time has come become firm (plan: Závazek šichty).
UPDATE shifts s SET status = 'firm', firm_at = @now::timestamptz
FROM organizations o
WHERE o.id = s.org_id AND s.status = 'held'
  AND (((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') - make_interval(hours => o.shift_freeze_hours)) <= @now::timestamptz
RETURNING s.id, s.org_id;

-- name: Managers :many
SELECT user_id FROM memberships WHERE org_id = @org_id AND role IN ('owner', 'coordinator') ORDER BY user_id;

-- name: InsertNotification :exec
INSERT INTO notifications (user_id, org_id, type, payload, created_at) VALUES (@user_id, @org_id, @type, @payload, @created_at);

-- name: MyPrivacy :one
SELECT coalesce(bool_and(busy_visible_to_my_coordinators), true)::bool AS busy_visible,
       coalesce(bool_or(share_availability_network), false)::bool AS share_network
FROM provider_members WHERE user_id = @user_id;

-- name: SetPrivacy :exec
UPDATE provider_members SET
  busy_visible_to_my_coordinators = coalesce(sqlc.narg(busy_visible)::bool, busy_visible_to_my_coordinators),
  share_availability_network = coalesce(sqlc.narg(share_network)::bool, share_availability_network)
WHERE user_id = @user_id;

-- name: BusyElsewhere :many
-- B2: a coordinator sees a craftsman's shifts of other workspaces only as
-- busy time, and only when the craftsman leaves that visible.
SELECT s.planned_date, to_char(s.window_start, 'HH24:MI')::text AS window_start,
       to_char(s.window_end, 'HH24:MI')::text AS window_end
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id AND pm.busy_visible_to_my_coordinators
WHERE s.provider_id = @provider_id AND s.org_id <> @org_id
  AND s.status IN ('held', 'firm', 'en_route', 'checked_in', 'checked_out')
  AND s.planned_date BETWEEN @from_date::date AND @to_date::date
ORDER BY s.planned_date, s.window_start;

-- name: InNetwork :one
SELECT EXISTS (SELECT 1 FROM workspace_providers WHERE org_id = @org_id AND provider_id = @provider_id)::bool;
