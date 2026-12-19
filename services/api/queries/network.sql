-- name: ListTradeTags :many
-- Runs under app.RLS.AsUser: global tags and the user's workspaces' own.
SELECT slug, label_cs, synonyms, created_by_org_id FROM trade_tags
WHERE merged_into IS NULL ORDER BY label_cs, slug;

-- name: InsertTradeTag :one
INSERT INTO trade_tags (slug, label_cs, created_by_org_id) VALUES (@slug, @label_cs, @org_id)
RETURNING slug, label_cs, synonyms, created_by_org_id;

-- name: VisibleTradeTagsIn :many
SELECT slug FROM trade_tags WHERE slug = ANY(@slugs::text[]) AND merged_into IS NULL
  AND (created_by_org_id IS NULL OR created_by_org_id = @org_id);

-- name: ListNetwork :many
-- Runs under app.RLS.AsUser.
SELECT wp.provider_id, p.legal_name, p.ico, p.kind, wp.status, wp.private_note, wp.private_rating,
       wp.trade_tags, wp.added_at,
       coalesce(lead.display_name, '')::text AS lead_name, coalesce(lead.phone, '')::text AS lead_phone,
       coalesce(lead.email, '')::text AS lead_email
FROM workspace_providers wp
JOIN providers p ON p.id = wp.provider_id
LEFT JOIN LATERAL (
  SELECT coalesce(nullif(pm.display_name, ''), u.name) AS display_name, coalesce(u.phone, '') AS phone,
         coalesce(u.email, '') AS email
  FROM provider_members pm JOIN users u ON u.id = pm.user_id
  WHERE pm.provider_id = wp.provider_id ORDER BY pm.is_lead DESC, pm.created_at LIMIT 1
) lead ON true
WHERE wp.org_id = @org_id
ORDER BY wp.status, coalesce(nullif(lead.display_name, ''), p.legal_name), wp.provider_id;

-- name: UpdateNetworkEntry :one
UPDATE workspace_providers SET
  status = coalesce(sqlc.narg(status), status),
  private_note = coalesce(sqlc.narg(private_note), private_note),
  private_rating = CASE WHEN @clear_rating::bool THEN NULL ELSE coalesce(sqlc.narg(private_rating), private_rating) END,
  trade_tags = coalesce(sqlc.narg(trade_tags)::text[], trade_tags)
WHERE org_id = @org_id AND provider_id = @provider_id
RETURNING provider_id;

-- name: InsertSite :one
INSERT INTO sites (org_id, address_text, ruian_id, geog, geofence_radius_m, access_note, building_note)
VALUES (@org_id, @address_text, sqlc.narg(ruian_id),
        ST_SetSRID(ST_MakePoint(@lon::float8, @lat::float8), 4326)::geography,
        @geofence_radius_m, @access_note, @building_note)
RETURNING id;

-- name: ListSites :many
SELECT id, address_text, ruian_id, ST_Y(geog::geometry)::float8 AS lat, ST_X(geog::geometry)::float8 AS lon,
       geofence_radius_m, access_note, building_note, updated_at
FROM sites WHERE org_id = @org_id ORDER BY address_text, id;

-- name: GetSite :one
SELECT id, address_text, ruian_id, ST_Y(geog::geometry)::float8 AS lat, ST_X(geog::geometry)::float8 AS lon,
       geofence_radius_m, access_note, building_note, updated_at
FROM sites WHERE org_id = @org_id AND id = @id;

-- name: UpdateSite :one
UPDATE sites SET
  geofence_radius_m = coalesce(sqlc.narg(geofence_radius_m), geofence_radius_m),
  access_note = coalesce(sqlc.narg(access_note), access_note),
  building_note = coalesce(sqlc.narg(building_note), building_note)
WHERE org_id = @org_id AND id = @id
RETURNING id;
