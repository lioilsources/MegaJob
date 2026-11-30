-- Presence on site (increment 1.6). System code filtered by the caller,
-- like the rest of the craftsman's side (queries/craft.sql).

-- name: PresenceByKey :one
SELECT pe.id, pe.shift_id, pe.kind, pe.captured_at, pe.received_at, pe.within_geofence, pe.distance_bucket,
       pe.accuracy_m, pe.late_sync, pe.mock_location, pe.attestation_ok, s.status AS shift_status
FROM presence_events pe JOIN shifts s ON s.id = pe.shift_id
WHERE pe.user_id = @user_id AND pe.idempotency_key = @idempotency_key;

-- name: SiteDistance :one
-- Metres from the given point to the shift's site. The point lives only in
-- this statement's parameters; nothing stores it.
SELECT ST_Distance(si.geog, ST_SetSRID(ST_MakePoint(@lon::float8, @lat::float8), 4326)::geography)::float8 AS metres,
       si.geofence_radius_m
FROM shifts s
JOIN projects p ON p.id = s.project_id
JOIN sites si ON si.id = p.site_id
WHERE s.id = @shift_id;

-- name: InsertPresence :one
INSERT INTO presence_events (org_id, shift_id, member_id, user_id, kind, captured_at, received_at, within_geofence,
                             accuracy_m, distance_bucket, mock_location, attestation_ok, late_sync, idempotency_key)
VALUES (@org_id, @shift_id, @member_id, @user_id, @kind, @captured_at, @received_at, sqlc.narg(within_geofence),
        sqlc.narg(accuracy_m), sqlc.narg(distance_bucket), @mock_location, sqlc.narg(attestation_ok), @late_sync,
        @idempotency_key)
RETURNING id;

-- name: SetShiftPresence :exec
-- The status moves forward only; the first check-in and the last check-out
-- are what the coordinator and the customer see.
UPDATE shifts SET status = @status,
  check_in_at = CASE WHEN @kind::text = 'check_in' AND check_in_at IS NULL THEN @captured_at::timestamptz ELSE check_in_at END,
  check_in_verified = CASE WHEN @kind::text = 'check_in' AND check_in_at IS NULL THEN sqlc.narg(within)::bool ELSE check_in_verified END,
  check_out_at = CASE WHEN @kind::text = 'check_out' THEN greatest(check_out_at, @captured_at::timestamptz) ELSE check_out_at END
WHERE id = @id;
