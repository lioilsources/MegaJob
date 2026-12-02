-- Media of a shift (increment 1.7). Uploads run as system code filtered by
-- the caller (like queries/craft.sql); listings run under RLS.

-- name: MediaByKey :one
SELECT id, shift_id, kind, captured_at, received_at, sha256, phash, width, height, bytes, late_sync
FROM media WHERE user_id = @user_id AND idempotency_key = @idempotency_key;

-- name: MediaMatch :one
-- The earliest photo of another shift with the same bytes, or else with a
-- perceptual hash at most max_distance bits away (A6). Across workspaces:
-- what the caller may see of the match is decided when listing, under RLS.
SELECT id, (sha256 = @sha256::text)::bool AS exact
FROM media
WHERE shift_id <> @shift_id
  AND (sha256 = @sha256::text OR bit_count((phash # @phash::bigint)::bit(64)) <= @max_distance::int)
ORDER BY (sha256 = @sha256::text) DESC, captured_at, id
LIMIT 1;

-- name: InsertMedia :exec
INSERT INTO media (id, org_id, project_id, shift_id, member_id, user_id, kind, content_type, bytes, width, height,
                   sha256, phash, storage_key, captured_at, received_at, late_sync, match_media_id, match_kind,
                   idempotency_key)
VALUES (@id, @org_id, @project_id, @shift_id, @member_id, @user_id, @kind, @content_type, @bytes, @width, @height,
        @sha256, @phash, @storage_key, @captured_at, @received_at, @late_sync, sqlc.narg(match_media_id),
        sqlc.narg(match_kind), @idempotency_key);

-- name: ListProjectMedia :many
-- Under RLS: a match in another workspace stays invisible (m2 is NULL), so
-- only its kind is shown.
SELECT m.id, m.shift_id, m.kind, m.captured_at, m.received_at, m.sha256, m.phash, m.late_sync, m.match_kind,
       coalesce(nullif(pm.display_name, ''), u.name, '')::text AS member_name,
       m2.project_id AS match_project_id, p2.title AS match_project_title, m2.captured_at AS match_captured_at
FROM media m
JOIN provider_members pm ON pm.id = m.member_id
LEFT JOIN users u ON u.id = pm.user_id
LEFT JOIN media m2 ON m2.id = m.match_media_id
LEFT JOIN projects p2 ON p2.id = m2.project_id
WHERE m.org_id = @org_id AND m.project_id = @project_id
ORDER BY m.captured_at, m.id;

-- name: GetMediaObject :one
SELECT storage_key, content_type FROM media WHERE org_id = @org_id AND id = @id;
