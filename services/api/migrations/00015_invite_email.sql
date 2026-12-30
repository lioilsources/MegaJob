-- +goose Up
-- Invitations by e-mail (pilot: no SMS gateway). An invitation is for a
-- phone number or for an e-mail address, never both; the invited person
-- accepts it signed in with that same address.
ALTER TABLE invites ALTER COLUMN phone DROP NOT NULL;
ALTER TABLE invites ADD COLUMN email text
  CHECK (email = lower(email) AND length(email) <= 254 AND email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$');
ALTER TABLE invites ADD CONSTRAINT invites_address CHECK ((phone IS NULL) <> (email IS NULL));
-- Sign-in asks whether an open invitation waits for an address.
CREATE INDEX invites_email_open ON invites (email) WHERE email IS NOT NULL AND accepted_at IS NULL;

-- +goose Down
DROP INDEX IF EXISTS invites_email_open;
ALTER TABLE invites DROP CONSTRAINT invites_address;
DELETE FROM invites WHERE phone IS NULL;
ALTER TABLE invites DROP COLUMN email;
ALTER TABLE invites ALTER COLUMN phone SET NOT NULL;
