-- +goose Up
-- Jobs (zakázky) and customer contacts (increment 1.4b, plan 21.1, C4).

CREATE TABLE projects (
  id         uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id     uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  site_id    uuid NOT NULL REFERENCES sites(id),
  title      text NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  -- Direct flow and complexity classes come in phase 5; unused in phase 1.
  origin     text NOT NULL DEFAULT 'workspace' CHECK (origin IN ('workspace', 'direct')),
  complexity text CHECK (complexity IN ('A', 'B', 'C')),
  status     text NOT NULL DEFAULT 'planned' CHECK (status IN ('planned', 'active', 'done', 'cancelled')),
  starts_on  date,
  ends_on    date,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
);
CREATE INDEX projects_org ON projects (org_id, created_at DESC);
CREATE INDEX projects_site ON projects (site_id);
CREATE TRIGGER projects_updated_at BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Customer contacts of a job: manager approves and pays, resident is on
-- site, trusted co-approves changes. notify holds the per-role defaults of
-- which events reach the contact.
CREATE TABLE project_contacts (
  project_id uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id    uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role       text NOT NULL CHECK (role IN ('manager', 'resident', 'trusted')),
  notify     jsonb NOT NULL DEFAULT '{}'::jsonb,
  added_at   timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (project_id, user_id)
);
CREATE INDEX project_contacts_user ON project_contacts (user_id);

-- Customer invites point at a job and a contact role.
ALTER TABLE invites
  ADD CONSTRAINT invites_project_fk FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
  ADD CONSTRAINT invites_contact_role CHECK (contact_role IN ('manager', 'resident', 'trusted')),
  ADD CONSTRAINT invites_customer CHECK ((kind = 'customer') = (project_id IS NOT NULL AND contact_role IS NOT NULL));

-- Jobs the current user is a contact of. SECURITY DEFINER so policies can
-- use it without recursion.
-- +goose StatementBegin
CREATE FUNCTION app_user_project_ids() RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT project_id FROM project_contacts WHERE user_id = app_current_user()
$$;
-- +goose StatementEnd

-- Workspace members manage jobs; contacts only read their own (B1, C4).
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
CREATE POLICY projects_member ON projects
  USING (org_id IN (SELECT app_user_org_ids()));
CREATE POLICY projects_contact ON projects FOR SELECT
  USING (id IN (SELECT app_user_project_ids()));

ALTER TABLE project_contacts ENABLE ROW LEVEL SECURITY;
CREATE POLICY project_contacts_member ON project_contacts
  USING (project_id IN (SELECT id FROM projects WHERE org_id IN (SELECT app_user_org_ids())));
CREATE POLICY project_contacts_contact ON project_contacts FOR SELECT
  USING (project_id IN (SELECT app_user_project_ids()));

-- A contact reads the address of its job, not other sites of the workspace.
CREATE POLICY sites_contact ON sites FOR SELECT
  USING (id IN (SELECT site_id FROM projects WHERE id IN (SELECT app_user_project_ids())));

-- Coordinators also read their customers' names and numbers.
DROP POLICY users_visible ON users;
CREATE POLICY users_visible ON users
  USING (id = app_current_user()
      OR id IN (SELECT user_id FROM memberships)
      OR id IN (SELECT user_id FROM provider_members)
      OR id IN (SELECT user_id FROM project_contacts));

-- +goose Down
DROP POLICY IF EXISTS users_visible ON users;
CREATE POLICY users_visible ON users
  USING (id = app_current_user()
      OR id IN (SELECT user_id FROM memberships)
      OR id IN (SELECT user_id FROM provider_members));
DROP POLICY IF EXISTS sites_contact ON sites;
ALTER TABLE invites DROP CONSTRAINT IF EXISTS invites_customer,
  DROP CONSTRAINT IF EXISTS invites_contact_role, DROP CONSTRAINT IF EXISTS invites_project_fk;
DROP TABLE IF EXISTS project_contacts, projects;
DROP FUNCTION IF EXISTS app_user_project_ids();
