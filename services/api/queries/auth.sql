-- name: XactLock :exec
SELECT pg_advisory_xact_lock(hashtextextended(@name::text, 0));

-- name: CountLoginCodesSince :one
SELECT count(*)::int FROM login_codes WHERE address = @address AND created_at > @since;

-- name: LastLoginCodeAt :one
SELECT created_at FROM login_codes WHERE address = @address ORDER BY created_at DESC LIMIT 1;

-- name: ExpireOpenLoginCodes :exec
UPDATE login_codes SET expires_at = @now
WHERE address = @address AND used_at IS NULL AND expires_at > @now;

-- name: InsertLoginCode :exec
INSERT INTO login_codes (address, code_hash, created_at, expires_at)
VALUES (@address, @code_hash, @created_at, @expires_at);

-- name: OpenLoginCode :one
SELECT id, code_hash, attempts FROM login_codes
WHERE address = @address AND used_at IS NULL AND expires_at > @now
ORDER BY created_at DESC LIMIT 1
FOR UPDATE;

-- name: BumpLoginCodeAttempts :exec
UPDATE login_codes SET attempts = attempts + 1 WHERE id = @id;

-- name: UseLoginCode :exec
UPDATE login_codes SET used_at = @now::timestamptz WHERE id = @id;

-- name: EnsureUser :exec
INSERT INTO users (phone, locale) VALUES (@phone::text, @locale) ON CONFLICT (phone) DO NOTHING;

-- name: EnsureUserByEmail :exec
INSERT INTO users (email, locale) VALUES (@email::text, @locale) ON CONFLICT (email) DO NOTHING;

-- name: UserByPhone :one
SELECT id, coalesce(phone, '')::text AS phone, coalesce(email, '')::text AS email, name, locale
FROM users WHERE phone = @phone::text;

-- name: UserByEmail :one
SELECT id, coalesce(phone, '')::text AS phone, coalesce(email, '')::text AS email, name, locale
FROM users WHERE email = @email::text;

-- name: EmailKnown :one
-- May a sign-in code go to this address? Only to a user's own, or to one
-- an open invitation waits for.
SELECT (EXISTS (SELECT 1 FROM users WHERE email = @email::text)
     OR EXISTS (SELECT 1 FROM invites i WHERE i.email = @email::text AND i.accepted_at IS NULL
                AND i.expires_at > @now::timestamptz))::bool AS known;

-- name: UserByID :one
SELECT id, coalesce(phone, '')::text AS phone, coalesce(email, '')::text AS email, name, locale
FROM users WHERE id = @id;

-- name: SetUserName :exec
-- System code only: megajob_app cannot change users.
UPDATE users SET name = @name WHERE id = @id;

-- name: RenameCrewMember :execrows
-- The person's entry in their crews follows their name, unless the crew
-- calls them otherwise.
UPDATE provider_members SET display_name = @name
WHERE user_id = @user_id AND (display_name = '' OR display_name = @old::text);

-- name: RenameCrew :execrows
-- A crew led by the person and named after them (or not at all) follows too;
-- a firm with its own name keeps it.
UPDATE providers p SET legal_name = @name
WHERE (p.legal_name = '' OR p.legal_name = @old::text)
  AND p.id IN (SELECT pm.provider_id FROM provider_members pm WHERE pm.user_id = @user_id AND pm.is_lead);

-- name: UserRoles :many
SELECT role FROM user_roles WHERE user_id = @user_id ORDER BY role;

-- name: InsertSession :one
INSERT INTO sessions (user_id, token_hash, client, created_at, last_seen_at, expires_at)
VALUES (@user_id, @token_hash, @client, @now, @now, @expires_at)
RETURNING id;

-- name: RotateSessionToken :one
UPDATE sessions SET token_hash = @token_hash, last_seen_at = @now, expires_at = @expires_at
WHERE id = @id AND revoked_at IS NULL AND expires_at > @now
RETURNING user_id, expires_at;

-- name: ActiveSession :one
SELECT id, user_id, client, created_at, last_seen_at, expires_at FROM sessions
WHERE token_hash = @token_hash AND revoked_at IS NULL AND expires_at > @now;

-- name: TouchSession :exec
UPDATE sessions SET last_seen_at = @now, expires_at = @expires_at WHERE id = @id;

-- name: RevokeSession :execrows
-- Signing out: the session stops authenticating at once.
UPDATE sessions SET revoked_at = @now WHERE id = @id AND user_id = @user_id AND revoked_at IS NULL;

-- name: GetIdempotency :one
SELECT request_hash, status, response FROM idempotency_keys WHERE scope = @scope AND key = @key;

-- name: PutIdempotency :exec
INSERT INTO idempotency_keys (scope, key, request_hash, status, response, created_at)
VALUES (@scope, @key, @request_hash, @status, @response, @created_at);

-- name: MyWorkspaces :many
-- Runs under app.RLS.AsUser.
SELECT o.id, o.name, m.role FROM memberships m
JOIN organizations o ON o.id = m.org_id
WHERE m.user_id = app_current_user() AND o.deleted_at IS NULL
ORDER BY o.name, o.id;
