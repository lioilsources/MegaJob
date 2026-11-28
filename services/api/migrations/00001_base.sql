-- +goose Up
-- Base of MegaJob: extensions, helpers, the RLS role and the identity tables
-- that ol1n_platform_kit requires (users, organizations, uuid_v7(),
-- app_current_user(), app_user_org_ids(); kit ADR 0001). A workspace
-- (pracovní prostor) is stored as an organization (ADR 0002).
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- +goose StatementBegin
-- UUID v7 (RFC 9562): time-ordered, index-friendly primary keys.
CREATE OR REPLACE FUNCTION uuid_v7() RETURNS uuid
LANGUAGE plpgsql VOLATILE AS $$
DECLARE
  ts_ms bigint := floor(extract(epoch FROM clock_timestamp()) * 1000);
  b bytea := gen_random_bytes(16);
BEGIN
  b := set_byte(b, 0, ((ts_ms >> 40) & 255)::int);
  b := set_byte(b, 1, ((ts_ms >> 32) & 255)::int);
  b := set_byte(b, 2, ((ts_ms >> 24) & 255)::int);
  b := set_byte(b, 3, ((ts_ms >> 16) & 255)::int);
  b := set_byte(b, 4, ((ts_ms >> 8) & 255)::int);
  b := set_byte(b, 5, (ts_ms & 255)::int);
  b := set_byte(b, 6, (get_byte(b, 6) & 15) | 112);  -- version 7
  b := set_byte(b, 8, (get_byte(b, 8) & 63) | 128);  -- variant 10
  RETURN encode(b, 'hex')::uuid;
END;
$$;
-- +goose StatementEnd

-- +goose StatementBegin
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;
-- +goose StatementEnd

-- Users sign in with a phone number and a one-time code (increment 1.2).
CREATE TABLE users (
  id         uuid PRIMARY KEY DEFAULT uuid_v7(),
  phone      text NOT NULL UNIQUE CHECK (phone ~ '^\+[1-9][0-9]{7,14}$'), -- E.164
  name       text NOT NULL DEFAULT '' CHECK (length(name) <= 120),
  locale     text NOT NULL DEFAULT 'cs' CHECK (locale IN ('cs', 'uk', 'en')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TRIGGER users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Global roles only (plan 21.1 user_roles).
CREATE TABLE user_roles (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role    text NOT NULL CHECK (role IN ('admin')),
  PRIMARY KEY (user_id, role)
);

-- Workspaces (plan 21.1 workspaces): the kit's "organization".
CREATE TABLE organizations (
  id                 uuid PRIMARY KEY DEFAULT uuid_v7(),
  name               text NOT NULL CHECK (length(name) BETWEEN 1 AND 200),
  kind               text NOT NULL DEFAULT 'architect' CHECK (kind IN ('architect', 'firm', 'platform')),
  owner_user_id      uuid NOT NULL REFERENCES users(id),
  shift_freeze_hours int NOT NULL DEFAULT 48 CHECK (shift_freeze_hours BETWEEN 0 AND 336),
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  deleted_at         timestamptz
);
CREATE TRIGGER organizations_updated_at BEFORE UPDATE ON organizations
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Workspace members (plan 21.1 workspace_members).
CREATE TABLE memberships (
  org_id     uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id    uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role       text NOT NULL CHECK (role IN ('owner', 'coordinator', 'viewer')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (org_id, user_id)
);
CREATE INDEX memberships_user ON memberships (user_id);

-- ---------------------------------------------------------------------------
-- Row-level security. Request handlers run workspace data access inside a
-- transaction that switches to megajob_app and sets app.current_user
-- (kit tenancy.AsUser); policies limit rows to the user's workspaces.
-- System work (auth, jobs) runs as the login role and is authorized in code.
-- +goose StatementBegin
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'megajob_app') THEN
    CREATE ROLE megajob_app NOLOGIN;
  END IF;
  EXECUTE format('GRANT megajob_app TO %I', current_user);
END
$$;
-- +goose StatementEnd
GRANT USAGE ON SCHEMA public TO megajob_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO megajob_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO megajob_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO megajob_app;
-- Workspace code may join users for names and locale, never change them.
REVOKE ALL ON users, user_roles FROM megajob_app;
GRANT SELECT (id, name, locale) ON users TO megajob_app;
-- The schema version is the migration owner's business.
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON goose_db_version FROM megajob_app;

CREATE FUNCTION app_current_user() RETURNS uuid
LANGUAGE sql STABLE AS $$
  SELECT nullif(current_setting('app.current_user', true), '')::uuid
$$;

-- SECURITY DEFINER so the policy on memberships can call it without recursion.
CREATE FUNCTION app_user_org_ids() RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT m.org_id FROM memberships m
  JOIN organizations o ON o.id = m.org_id AND o.deleted_at IS NULL
  WHERE m.user_id = app_current_user()
$$;

ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
CREATE POLICY organizations_member ON organizations
  USING (id IN (SELECT app_user_org_ids()));

ALTER TABLE memberships ENABLE ROW LEVEL SECURITY;
CREATE POLICY memberships_member ON memberships
  USING (org_id IN (SELECT app_user_org_ids()));

-- +goose Down
DROP TABLE IF EXISTS memberships, organizations, user_roles, users CASCADE;
DROP FUNCTION IF EXISTS app_user_org_ids(), app_current_user(), set_updated_at(), uuid_v7();
