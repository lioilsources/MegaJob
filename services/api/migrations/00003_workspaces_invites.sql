-- +goose Up
-- Workspaces and invitations (increment 1.3). A craftsman invited by two
-- coordinators keeps one account and one provider (B2); the workspace's own
-- relationship to the provider lives in workspace_providers (plan 21.1).

-- Craftsmen and firms. ico comes later; an invite never asks for it (B5).
CREATE TABLE providers (
  id          uuid PRIMARY KEY DEFAULT uuid_v7(),
  legal_name  text NOT NULL DEFAULT '' CHECK (length(legal_name) <= 200),
  ico         text CHECK (ico ~ '^[0-9]{8}$'),
  kind        text NOT NULL DEFAULT 'osvc' CHECK (kind IN ('osvc', 'firma')),
  verified_at timestamptz,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE provider_members (
  id                              uuid PRIMARY KEY DEFAULT uuid_v7(),
  provider_id                     uuid NOT NULL REFERENCES providers(id) ON DELETE CASCADE,
  user_id                         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  display_name                    text NOT NULL DEFAULT '' CHECK (length(display_name) <= 120),
  is_lead                         bool NOT NULL DEFAULT false,
  busy_visible_to_my_coordinators bool NOT NULL DEFAULT true,
  share_availability_network      bool NOT NULL DEFAULT false,
  created_at                      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider_id, user_id)
);
CREATE INDEX provider_members_user ON provider_members (user_id);

-- The workspace's private view of a provider (note, rating, rates).
CREATE TABLE workspace_providers (
  org_id         uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  provider_id    uuid NOT NULL REFERENCES providers(id) ON DELETE CASCADE,
  status         text NOT NULL DEFAULT 'active' CHECK (status IN ('invited', 'active', 'archived')),
  private_note   text NOT NULL DEFAULT '' CHECK (length(private_note) <= 4000),
  private_rating int CHECK (private_rating BETWEEN 1 AND 5),
  agreed_rates   jsonb NOT NULL DEFAULT '{}'::jsonb,
  added_at       timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (org_id, provider_id)
);
CREATE INDEX workspace_providers_provider ON workspace_providers (provider_id);

-- Invitations by SMS link. Only the token hash is stored. project_id and
-- contact_role serve customer invites (increment 1.4 adds the projects FK).
CREATE TABLE invites (
  id           uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id       uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  kind         text NOT NULL CHECK (kind IN ('provider', 'member', 'customer')),
  member_role  text CHECK (member_role IN ('coordinator', 'viewer')),
  phone        text NOT NULL CHECK (phone ~ '^\+[1-9][0-9]{7,14}$'),
  project_id   uuid,
  contact_role text,
  token_hash   bytea NOT NULL UNIQUE,
  invited_by   uuid NOT NULL REFERENCES users(id),
  created_at   timestamptz NOT NULL,
  expires_at   timestamptz NOT NULL,
  accepted_at  timestamptz,
  accepted_by  uuid REFERENCES users(id),
  CHECK ((kind = 'member') = (member_role IS NOT NULL))
);
CREATE INDEX invites_org ON invites (org_id, created_at DESC);

-- Providers the current user belongs to. SECURITY DEFINER so policies can
-- use it without recursion.
-- +goose StatementBegin
CREATE FUNCTION app_user_provider_ids() RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT provider_id FROM provider_members WHERE user_id = app_current_user()
$$;
-- +goose StatementEnd

ALTER TABLE invites ENABLE ROW LEVEL SECURITY;
CREATE POLICY invites_member ON invites
  USING (org_id IN (SELECT app_user_org_ids()));

-- Private notes stay inside the workspace (B1). A provider does not see them.
ALTER TABLE workspace_providers ENABLE ROW LEVEL SECURITY;
CREATE POLICY workspace_providers_member ON workspace_providers
  USING (org_id IN (SELECT app_user_org_ids()));

ALTER TABLE providers ENABLE ROW LEVEL SECURITY;
CREATE POLICY providers_visible ON providers
  USING (id IN (SELECT app_user_provider_ids())
      OR id IN (SELECT provider_id FROM workspace_providers WHERE org_id IN (SELECT app_user_org_ids())));

ALTER TABLE provider_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY provider_members_visible ON provider_members
  USING (provider_id IN (SELECT app_user_provider_ids())
      OR provider_id IN (SELECT provider_id FROM workspace_providers WHERE org_id IN (SELECT app_user_org_ids())));

-- Signed-in users record their own writes' Idempotency-Keys (scope
-- "u:<user id>:<operation>") inside their row-level security transaction.
GRANT SELECT, INSERT ON idempotency_keys TO megajob_app;
ALTER TABLE idempotency_keys ENABLE ROW LEVEL SECURITY;
CREATE POLICY idempotency_keys_own ON idempotency_keys
  USING (starts_with(scope, 'u:' || app_current_user()::text || ':'));

-- +goose Down
DROP POLICY IF EXISTS idempotency_keys_own ON idempotency_keys;
ALTER TABLE idempotency_keys DISABLE ROW LEVEL SECURITY;
REVOKE ALL ON idempotency_keys FROM megajob_app;
DROP TABLE IF EXISTS invites, workspace_providers, provider_members, providers;
DROP FUNCTION IF EXISTS app_user_provider_ids();
