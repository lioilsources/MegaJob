-- Demo data (cmd/demo, docs/demo.md). Nobody can enter a name in the product
-- yet; the demo writes the names of its people, and only where none is set.

-- name: NameUser :execrows
UPDATE users SET name = @name WHERE id = @id AND name = '';

-- name: NameCrewMember :execrows
UPDATE provider_members SET display_name = @name WHERE user_id = @user_id AND display_name = '';

-- name: NameCrew :execrows
UPDATE providers p SET legal_name = @name
WHERE p.legal_name = ''
  AND p.id IN (SELECT pm.provider_id FROM provider_members pm WHERE pm.user_id = @user_id AND pm.is_lead);
