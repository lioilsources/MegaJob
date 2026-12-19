-- +goose Up
-- Sign-in by e-mail next to the phone (pilot, decision of 19 Dec 2026: no
-- SMS gateway; codes and invitations go by e-mail). A user is known by a
-- phone number, an e-mail address, or both; each is unique. E-mail
-- addresses are stored trimmed and in lower case.
ALTER TABLE users ALTER COLUMN phone DROP NOT NULL;
ALTER TABLE users ADD COLUMN email text UNIQUE
  CHECK (email = lower(email) AND length(email) <= 254 AND email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$');
ALTER TABLE users ADD CONSTRAINT users_identity CHECK (phone IS NOT NULL OR email IS NOT NULL);
-- Coordinators read the address of the people they see, like the number.
GRANT SELECT (email) ON users TO megajob_app;

-- A code belongs to the address it was sent to: a phone or an e-mail.
ALTER TABLE login_codes RENAME COLUMN phone TO address;
ALTER TABLE login_codes DROP CONSTRAINT login_codes_phone_check;
ALTER TABLE login_codes ADD CONSTRAINT login_codes_address_check CHECK (length(address) BETWEEN 3 AND 254);
ALTER INDEX login_codes_phone RENAME TO login_codes_address;

-- +goose Down
ALTER INDEX login_codes_address RENAME TO login_codes_phone;
DELETE FROM login_codes WHERE address !~ '^\+[1-9][0-9]{7,14}$';
ALTER TABLE login_codes DROP CONSTRAINT login_codes_address_check;
ALTER TABLE login_codes RENAME COLUMN address TO phone;
ALTER TABLE login_codes ADD CONSTRAINT login_codes_phone_check CHECK (phone ~ '^\+[1-9][0-9]{7,14}$');
REVOKE SELECT (email) ON users FROM megajob_app;
ALTER TABLE users DROP CONSTRAINT users_identity;
ALTER TABLE users DROP COLUMN email;
DELETE FROM users WHERE phone IS NULL;
ALTER TABLE users ALTER COLUMN phone SET NOT NULL;
