-- +goose Up
-- Phone sign-in (increment 1.2). Only hashes of codes and session tokens
-- are stored. Timestamps come from the API clock, not now(), so behaviour
-- is testable. These tables are system data: the RLS role has no access.

CREATE TABLE login_codes (
  id         uuid PRIMARY KEY DEFAULT uuid_v7(),
  phone      text NOT NULL CHECK (phone ~ '^\+[1-9][0-9]{7,14}$'),
  code_hash  bytea NOT NULL,
  attempts   int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL,
  expires_at timestamptz NOT NULL,
  used_at    timestamptz
);
CREATE INDEX login_codes_phone ON login_codes (phone, created_at DESC);

CREATE TABLE sessions (
  id           uuid PRIMARY KEY DEFAULT uuid_v7(),
  user_id      uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash   bytea NOT NULL UNIQUE,
  client       text NOT NULL CHECK (client IN ('web', 'mobile')),
  created_at   timestamptz NOT NULL,
  last_seen_at timestamptz NOT NULL,
  expires_at   timestamptz NOT NULL,
  revoked_at   timestamptz
);
CREATE INDEX sessions_user ON sessions (user_id) WHERE revoked_at IS NULL;

-- Idempotency-Key ledger (CLAUDE.md rule 4). scope names the operation and
-- the caller; response never holds secrets (tokens are re-issued instead).
CREATE TABLE idempotency_keys (
  scope        text NOT NULL,
  key          text NOT NULL,
  request_hash bytea NOT NULL,
  status       int NOT NULL,
  response     jsonb NOT NULL,
  created_at   timestamptz NOT NULL,
  PRIMARY KEY (scope, key)
);
CREATE INDEX idempotency_keys_created ON idempotency_keys (created_at);

REVOKE ALL ON login_codes, sessions, idempotency_keys FROM megajob_app;

-- +goose Down
DROP TABLE IF EXISTS idempotency_keys, sessions, login_codes;
