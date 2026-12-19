-- +goose Up
-- A person's name (pilot increment): the coordinator may name the invited
-- person. On accepting, the name becomes the person's own unless they have
-- one already; everybody can change their name later (PATCH /v1/me).
ALTER TABLE invites ADD COLUMN name text NOT NULL DEFAULT '' CHECK (char_length(name) <= 100);

-- +goose Down
ALTER TABLE invites DROP COLUMN IF EXISTS name;
