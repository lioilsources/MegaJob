-- Jobs and customer contacts (increment 1.4b). All run under app.RLS.AsUser.

-- name: SiteInOrg :one
SELECT id FROM sites WHERE org_id = @org_id AND id = @id;

-- name: InsertProject :one
INSERT INTO projects (org_id, site_id, title, starts_on, ends_on)
VALUES (@org_id, @site_id, @title, sqlc.narg(starts_on), sqlc.narg(ends_on))
RETURNING id;

-- name: GetProject :one
SELECT p.id, p.org_id, p.site_id, s.address_text, p.title, p.status, p.starts_on, p.ends_on, p.created_at,
       (SELECT count(*) FROM project_contacts c WHERE c.project_id = p.id)::int AS contacts
FROM projects p JOIN sites s ON s.id = p.site_id
WHERE p.org_id = @org_id AND p.id = @id;

-- name: ListProjects :many
SELECT p.id, p.org_id, p.site_id, s.address_text, p.title, p.status, p.starts_on, p.ends_on, p.created_at,
       (SELECT count(*) FROM project_contacts c WHERE c.project_id = p.id)::int AS contacts
FROM projects p JOIN sites s ON s.id = p.site_id
WHERE p.org_id = @org_id
ORDER BY (p.status IN ('done', 'cancelled')), p.starts_on NULLS LAST, p.created_at DESC, p.id;

-- name: LockProject :one
SELECT id, site_id, title, status, starts_on, ends_on FROM projects
WHERE org_id = @org_id AND id = @id FOR UPDATE;

-- name: UpdateProject :exec
UPDATE projects SET site_id = @site_id, title = @title, status = @status, starts_on = sqlc.narg(starts_on),
  ends_on = sqlc.narg(ends_on)
WHERE org_id = @org_id AND id = @id;

-- name: ListContacts :many
SELECT c.user_id, u.name, coalesce(u.phone, '')::text AS phone, coalesce(u.email, '')::text AS email, c.role, c.notify, c.added_at
FROM project_contacts c JOIN users u ON u.id = c.user_id
WHERE c.project_id = @project_id
ORDER BY CASE c.role WHEN 'manager' THEN 0 WHEN 'trusted' THEN 1 ELSE 2 END, c.added_at, c.user_id;

-- name: DeleteContact :one
DELETE FROM project_contacts WHERE project_id = @project_id AND user_id = @user_id RETURNING role;

-- name: UpsertContact :exec
INSERT INTO project_contacts (project_id, user_id, role, notify) VALUES (@project_id, @user_id, @role, @notify)
ON CONFLICT (project_id, user_id) DO UPDATE SET role = excluded.role, notify = excluded.notify;

-- name: ContactRecipients :many
-- Contacts whose notify settings let the event through.
SELECT user_id FROM project_contacts
WHERE project_id = @project_id AND coalesce((notify ->> @event::text)::bool, false)
ORDER BY user_id;

-- name: MyProjects :many
-- Jobs the caller is a customer contact of.
SELECT p.id, p.title, p.status, p.starts_on, p.ends_on, s.address_text, c.role
FROM project_contacts c
JOIN projects p ON p.id = c.project_id
JOIN sites s ON s.id = p.site_id
WHERE c.user_id = app_current_user()
ORDER BY (p.status IN ('done', 'cancelled')), p.starts_on NULLS LAST, p.created_at DESC, p.id;
