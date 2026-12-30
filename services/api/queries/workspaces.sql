-- name: InsertWorkspace :one
INSERT INTO organizations (name, owner_user_id) VALUES (@name, @owner_user_id) RETURNING id, name;

-- name: InsertMembership :exec
INSERT INTO memberships (org_id, user_id, role) VALUES (@org_id, @user_id, @role)
ON CONFLICT (org_id, user_id) DO NOTHING;

-- name: WorkspaceByID :one
SELECT id, name FROM organizations WHERE id = @id AND deleted_at IS NULL;

-- name: MyRole :one
-- Runs under app.RLS.AsUser: no row means the workspace is not the user's.
SELECT m.role, o.name FROM memberships m JOIN organizations o ON o.id = m.org_id
WHERE m.org_id = @org_id AND m.user_id = app_current_user() AND o.deleted_at IS NULL;

-- name: MemberRole :one
SELECT role FROM memberships WHERE org_id = @org_id AND user_id = @user_id;

-- name: CountInvitesSince :one
SELECT count(*)::int FROM invites WHERE org_id = @org_id AND created_at > @since;

-- name: InsertInvite :one
INSERT INTO invites (org_id, kind, member_role, phone, email, name, project_id, contact_role, token_hash, invited_by, created_at, expires_at)
VALUES (@org_id, @kind, sqlc.narg(member_role), nullif(@phone::text, ''), nullif(@email::text, ''), @name, sqlc.narg(project_id),
        sqlc.narg(contact_role), @token_hash, @invited_by, @created_at, @expires_at)
RETURNING id, kind, member_role, coalesce(phone, '')::text AS phone, coalesce(email, '')::text AS email, name, project_id,
          contact_role, created_at, expires_at, accepted_at;

-- name: ListInvites :many
SELECT id, kind, member_role, coalesce(phone, '')::text AS phone, coalesce(email, '')::text AS email, name, project_id,
       contact_role, created_at, expires_at, accepted_at FROM invites
WHERE org_id = @org_id ORDER BY created_at DESC, id LIMIT 200;

-- name: InviteByToken :one
SELECT i.id, i.org_id, i.kind, i.member_role, coalesce(i.phone, '')::text AS phone, coalesce(i.email, '')::text AS email,
       i.name, i.project_id, i.contact_role, i.expires_at, i.accepted_at,
       i.accepted_by, o.name AS workspace_name, coalesce(p.title, '')::text AS project_title
FROM invites i JOIN organizations o ON o.id = i.org_id AND o.deleted_at IS NULL
LEFT JOIN projects p ON p.id = i.project_id
WHERE i.token_hash = @token_hash;

-- name: LockInvite :exec
SELECT id FROM invites WHERE id = @id FOR UPDATE;

-- name: InviteForLink :one
-- Under RLS: an invitation of the caller's workspace, locked for a new link.
SELECT id, kind, expires_at, accepted_at FROM invites WHERE org_id = @org_id AND id = @id FOR UPDATE;

-- name: SetInviteToken :exec
UPDATE invites SET token_hash = @token_hash WHERE id = @id;

-- name: MarkInviteAccepted :exec
UPDATE invites SET accepted_at = @now::timestamptz, accepted_by = @user_id::uuid WHERE id = @id;

-- name: LeadProviderOf :one
SELECT provider_id FROM provider_members WHERE user_id = @user_id ORDER BY is_lead DESC, created_at, id LIMIT 1;

-- name: InsertProvider :one
INSERT INTO providers (legal_name) VALUES (@legal_name) RETURNING id;

-- name: InsertProviderMember :exec
INSERT INTO provider_members (provider_id, user_id, display_name, is_lead) VALUES (@provider_id, @user_id, @display_name, true);

-- name: AddWorkspaceProvider :exec
INSERT INTO workspace_providers (org_id, provider_id, status) VALUES (@org_id, @provider_id, 'active')
ON CONFLICT (org_id, provider_id) DO NOTHING;

-- name: ProjectTitle :one
-- Runs under app.RLS.AsUser: no row means the job is not in the workspace.
SELECT title FROM projects WHERE org_id = @org_id AND id = @id;
