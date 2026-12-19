-- Demo data (cmd/demo, docs/demo.md). The demo writes the names of its
-- people itself, and only where none is set (in the product a name comes
-- from the invitation or from PATCH /v1/me).

-- name: NameUser :execrows
UPDATE users SET name = @name WHERE id = @id AND name = '';

-- name: NameCrewMember :execrows
UPDATE provider_members SET display_name = @name WHERE user_id = @user_id AND display_name = '';

-- name: NameCrew :execrows
UPDATE providers p SET legal_name = @name
WHERE p.legal_name = ''
  AND p.id IN (SELECT pm.provider_id FROM provider_members pm WHERE pm.user_id = @user_id AND pm.is_lead);
