-- Diary export to PDF (increment 1.11, A11). System code; the caller's
-- right to the job is checked first (workspace member or customer contact).

-- name: ExportProject :one
SELECT p.org_id, p.title, s.address_text FROM projects p JOIN sites s ON s.id = p.site_id WHERE p.id = @id;

-- name: ExportShifts :many
-- Every shift of the job that has an arrival, a diary entry, a photo or a
-- voice note, by day and time.
SELECT s.id, s.planned_date, to_char(s.window_start, 'HH24:MI')::text AS window_start,
       to_char(s.window_end, 'HH24:MI')::text AS window_end,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name, n.title AS node_title, s.status,
       s.check_in_at, s.check_in_verified, s.check_out_at,
       d.percent_done, coalesce(d.note, '')::text AS note, coalesce(d.material, '')::text AS material,
       coalesce(d.tasks_done, '[]')::jsonb AS tasks_done, d.closed_at
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN project_nodes n ON n.id = s.node_id
LEFT JOIN diary_entries d ON d.shift_id = s.id
WHERE s.project_id = @project_id
  AND (s.check_in_at IS NOT NULL OR d.shift_id IS NOT NULL OR EXISTS (SELECT 1 FROM media m WHERE m.shift_id = s.id)
       OR EXISTS (SELECT 1 FROM voice_notes v WHERE v.shift_id = s.id))
ORDER BY s.planned_date, s.window_start, s.id;

-- name: ExportPhotos :many
SELECT id, shift_id, kind, captured_at, storage_key FROM media
WHERE shift_id = ANY(@shift_ids::uuid[]) ORDER BY captured_at, id;
