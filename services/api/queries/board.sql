-- Board and alerts (increment 1.10, A10).

-- name: LateDue :many
-- Shifts still without a check-in 20 minutes after their window started;
-- each is marked so it warns only once. System code for the worker.
UPDATE shifts s SET late_alert_at = @now::timestamptz
FROM provider_members pm
WHERE pm.id = s.member_id AND s.status IN ('held', 'firm', 'en_route')
  AND s.check_in_at IS NULL AND s.late_alert_at IS NULL
  AND s.planned_date >= timezone('Europe/Prague', @now::timestamptz)::date - 1
  AND ((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') + interval '20 minutes' <= @now::timestamptz
RETURNING s.id, s.org_id, s.project_id, s.planned_date, to_char(s.window_start, 'HH24:MI')::text AS window_start,
          pm.display_name;

-- name: Board :many
-- Under RLS: a workspace's shifts of one day across its jobs.
SELECT s.id, s.project_id, p.title AS project_title, s.planned_date,
       to_char(s.window_start, 'HH24:MI')::text AS window_start, to_char(s.window_end, 'HH24:MI')::text AS window_end,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name, n.title AS node_title, s.status,
       s.check_in_at, s.check_in_verified, s.check_out_at,
       (s.check_in_at IS NULL AND s.status IN ('held', 'firm', 'en_route')
        AND ((s.planned_date + s.window_start) AT TIME ZONE 'Europe/Prague') + interval '20 minutes' <= @now)::bool AS late,
       d.percent_done, (d.closed_at IS NOT NULL)::bool AS diary_closed,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'before')::int AS photos_before,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'after')::int AS photos_after
FROM shifts s
JOIN projects p ON p.id = s.project_id
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN project_nodes n ON n.id = s.node_id
LEFT JOIN diary_entries d ON d.shift_id = s.id
WHERE s.org_id = @org_id AND s.planned_date = @day::date AND s.status NOT IN ('cancelled', 'declined')
ORDER BY s.window_start, p.title, s.id;

-- name: BoardAlerts :many
-- Under RLS: the caller's unread notifications from this workspace.
SELECT id, type, payload, created_at, read_at FROM notifications
WHERE user_id = app_current_user() AND org_id = @org_id AND read_at IS NULL
ORDER BY created_at DESC, id DESC
LIMIT 20;
