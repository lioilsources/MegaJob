-- Diary of a shift (increment 1.8). Writes run as system code filtered by
-- the caller (like queries/craft.sql); listings run under RLS.

-- name: VoiceByKey :one
SELECT id, shift_id, captured_at, received_at, duration_ms, bytes, late_sync, transcript_status, transcript
FROM voice_notes WHERE user_id = @user_id AND idempotency_key = @idempotency_key;

-- name: InsertVoice :exec
INSERT INTO voice_notes (id, org_id, project_id, shift_id, member_id, user_id, content_type, bytes, duration_ms,
                         sha256, storage_key, captured_at, received_at, late_sync, idempotency_key)
VALUES (@id, @org_id, @project_id, @shift_id, @member_id, @user_id, @content_type, @bytes, sqlc.narg(duration_ms),
        @sha256, @storage_key, @captured_at, @received_at, @late_sync, @idempotency_key);

-- name: DiaryForUpdate :one
SELECT shift_id, percent_done, note, material, tasks_done, captured_at, closed_at, idempotency_key
FROM diary_entries WHERE shift_id = @shift_id FOR UPDATE;

-- name: UpsertDiary :exec
INSERT INTO diary_entries (shift_id, org_id, project_id, member_id, user_id, percent_done, note, material,
                           tasks_done, captured_at, received_at, closed_at, idempotency_key)
VALUES (@shift_id, @org_id, @project_id, @member_id, @user_id, sqlc.narg(percent_done), @note, @material,
        @tasks_done, @captured_at, @received_at, sqlc.narg(closed_at), @idempotency_key)
ON CONFLICT (shift_id) DO UPDATE SET
  percent_done = excluded.percent_done, note = excluded.note, material = excluded.material,
  tasks_done = excluded.tasks_done, captured_at = excluded.captured_at, received_at = excluded.received_at,
  closed_at = excluded.closed_at, idempotency_key = excluded.idempotency_key, user_id = excluded.user_id;

-- name: ShiftPhotoCounts :one
SELECT count(*) FILTER (WHERE kind = 'before')::int AS before, count(*) FILTER (WHERE kind = 'after')::int AS after
FROM media WHERE shift_id = @shift_id;

-- name: ShiftVoiceNotes :many
SELECT id, shift_id, captured_at, received_at, duration_ms, bytes, late_sync, transcript_status, transcript
FROM voice_notes WHERE shift_id = ANY(@shift_ids::uuid[]) ORDER BY captured_at, id;

-- name: ListDiary :many
-- Under RLS. Every shift with an entry, a photo or a voice note.
SELECT s.id AS shift_id, s.planned_date, coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name,
       d.percent_done, coalesce(d.note, '')::text AS note, coalesce(d.material, '')::text AS material,
       coalesce(d.tasks_done, '[]')::jsonb AS tasks_done, d.captured_at, d.closed_at,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'before')::int AS photos_before,
       (SELECT count(*) FROM media m WHERE m.shift_id = s.id AND m.kind = 'after')::int AS photos_after
FROM shifts s
JOIN provider_members pm ON pm.id = s.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN diary_entries d ON d.shift_id = s.id
WHERE s.org_id = @org_id AND s.project_id = @project_id
  AND (d.shift_id IS NOT NULL OR EXISTS (SELECT 1 FROM media m WHERE m.shift_id = s.id)
       OR EXISTS (SELECT 1 FROM voice_notes v WHERE v.shift_id = s.id))
ORDER BY s.planned_date, s.window_start, s.id;

-- name: GetVoiceObject :one
SELECT storage_key, content_type FROM voice_notes WHERE org_id = @org_id AND id = @id;

-- name: ClaimVoiceNotes :many
-- The worker's sweep: pending notes, oldest first, one worker each.
SELECT id, storage_key, content_type, transcript_attempts FROM voice_notes
WHERE transcript_status = 'pending'
ORDER BY received_at, id
LIMIT @lim FOR UPDATE SKIP LOCKED;

-- name: SetTranscript :exec
UPDATE voice_notes SET transcript = sqlc.narg(transcript), transcript_status = @transcript_status,
  transcript_attempts = transcript_attempts + 1, transcribed_at = sqlc.narg(transcribed_at)
WHERE id = @id;
