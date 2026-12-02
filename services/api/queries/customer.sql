-- The customer's side of a job (increment 1.9): system code filtered by the
-- caller's contact role. Times, names and counts only; never a place (A8).

-- name: ContactOf :one
SELECT role FROM project_contacts WHERE project_id = @project_id AND user_id = @user_id;

-- name: CustomerShifts :many
SELECT s.id, s.planned_date, to_char(s.window_start, 'HH24:MI')::text AS window_start,
       to_char(s.window_end, 'HH24:MI')::text AS window_end,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name, n.title AS node_title, s.status,
       s.check_in_at, s.check_in_verified, s.check_out_at,
       d.percent_done, d.note, d.tasks_done, d.closed_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN project_nodes n ON n.id = s.node_id
LEFT JOIN diary_entries d ON d.shift_id = s.id
WHERE s.project_id = @project_id AND s.planned_date BETWEEN @from_day::date AND @to_day::date
  AND s.status <> 'cancelled'
ORDER BY s.planned_date, s.window_start, s.id;

-- name: CustomerPhotos :many
SELECT id, shift_id, kind, captured_at FROM media
WHERE shift_id = ANY(@shift_ids::uuid[]) ORDER BY captured_at, id;

-- name: CustomerTranscripts :many
SELECT shift_id, transcript::text AS transcript FROM voice_notes
WHERE shift_id = ANY(@shift_ids::uuid[]) AND transcript_status = 'done' AND transcript IS NOT NULL
ORDER BY captured_at, id;

-- name: CustomerPhotoObject :one
SELECT m.storage_key FROM media m
JOIN project_contacts c ON c.project_id = m.project_id AND c.user_id = @user_id
WHERE m.id = @id AND m.project_id = @project_id;

-- name: DaySummary :one
-- What the customer learns after a check-out (A9).
SELECT s.check_in_at, s.check_in_verified, s.check_out_at, d.percent_done, d.closed_at,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'before')::int AS photos_before,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'after')::int AS photos_after
FROM shifts s LEFT JOIN diary_entries d ON d.shift_id = s.id
WHERE s.id = @id;

-- name: MyNotifications :many
-- Under RLS: the caller's own.
SELECT id, type, payload, created_at, read_at FROM notifications
WHERE user_id = app_current_user()
ORDER BY created_at DESC, id DESC
LIMIT 100;

-- name: MarkNotificationsRead :exec
UPDATE notifications SET read_at = @now
WHERE user_id = app_current_user() AND read_at IS NULL AND created_at <= @up_to;
