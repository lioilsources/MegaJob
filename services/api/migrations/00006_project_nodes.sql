-- +goose Up
-- Outline of a job (increment 1.4c, plan 21.1 project_nodes; B3, B6).
-- An ordered tree: job → layer → package → (subtask). Behaviour of the kinds
-- comes in phase 2; in phase 1 the outline is titles, kinds, tags, dates,
-- status and delegation to a crew.
CREATE TABLE project_nodes (
  id                    uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id                uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  project_id            uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  parent_id             uuid REFERENCES project_nodes(id) ON DELETE CASCADE,
  kind                  text NOT NULL CHECK (kind IN ('layer', 'package', 'inspection', 'delivery',
                                                      'service', 'approval', 'gate', 'wait')),
  title                 text NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  trade_tags            text[] NOT NULL DEFAULT '{}',
  position              int NOT NULL CHECK (position >= 0),
  status                text NOT NULL DEFAULT 'planned' CHECK (status IN ('planned', 'ready', 'in_progress', 'done', 'cancelled')),
  planned_start         date,
  planned_end           date,
  delegated_provider_id uuid REFERENCES providers(id),
  data                  jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at            timestamptz NOT NULL DEFAULT now(),
  updated_at            timestamptz NOT NULL DEFAULT now(),
  CHECK (parent_id IS DISTINCT FROM id),
  CHECK (planned_end IS NULL OR planned_start IS NULL OR planned_end >= planned_start)
);
CREATE INDEX project_nodes_tree ON project_nodes (project_id, parent_id, position);
CREATE INDEX project_nodes_parent ON project_nodes (parent_id);
CREATE INDEX project_nodes_delegated ON project_nodes (delegated_provider_id) WHERE delegated_provider_id IS NOT NULL;
CREATE TRIGGER project_nodes_updated_at BEFORE UPDATE ON project_nodes
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- A child belongs to its parent's job.
-- +goose StatementBegin
CREATE FUNCTION project_nodes_same_job() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.parent_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_nodes p WHERE p.id = NEW.parent_id AND p.project_id = NEW.project_id AND p.org_id = NEW.org_id
  ) THEN
    RAISE EXCEPTION 'parent of node % is not in job %', NEW.id, NEW.project_id USING ERRCODE = '23503';
  END IF;
  RETURN NEW;
END;
$$;
-- +goose StatementEnd
CREATE TRIGGER project_nodes_same_job BEFORE INSERT OR UPDATE OF parent_id, project_id, org_id ON project_nodes
  FOR EACH ROW EXECUTE FUNCTION project_nodes_same_job();

-- Dependencies between nodes; used from phase 2 on.
CREATE TABLE node_dependencies (
  node_id            uuid NOT NULL REFERENCES project_nodes(id) ON DELETE CASCADE,
  depends_on_node_id uuid NOT NULL REFERENCES project_nodes(id) ON DELETE CASCADE,
  PRIMARY KEY (node_id, depends_on_node_id),
  CHECK (node_id <> depends_on_node_id)
);

-- Nodes delegated to a crew the current user leads, with everything below
-- them. SECURITY DEFINER so policies can use it without recursion.
-- +goose StatementBegin
CREATE FUNCTION app_user_delegated_node_ids() RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH RECURSIVE sub AS (
    SELECT n.id FROM project_nodes n
    WHERE n.delegated_provider_id IN (
      SELECT provider_id FROM provider_members WHERE user_id = app_current_user() AND is_lead)
    UNION
    SELECT c.id FROM project_nodes c JOIN sub ON c.parent_id = sub.id
  )
  SELECT id FROM sub
$$;
-- +goose StatementEnd

ALTER TABLE project_nodes ENABLE ROW LEVEL SECURITY;
CREATE POLICY project_nodes_member ON project_nodes
  USING (org_id IN (SELECT app_user_org_ids()));
-- Customer contacts read the outline of their jobs (C4).
CREATE POLICY project_nodes_contact ON project_nodes FOR SELECT
  USING (project_id IN (SELECT app_user_project_ids()));
-- A crew lead reads the delegated node and its subtree, and writes only
-- below the delegated node (B6).
CREATE POLICY project_nodes_lead_read ON project_nodes FOR SELECT
  USING (id IN (SELECT app_user_delegated_node_ids()));
CREATE POLICY project_nodes_lead_insert ON project_nodes FOR INSERT
  WITH CHECK (parent_id IN (SELECT app_user_delegated_node_ids()));
CREATE POLICY project_nodes_lead_update ON project_nodes FOR UPDATE
  USING (parent_id IN (SELECT app_user_delegated_node_ids()))
  WITH CHECK (parent_id IN (SELECT app_user_delegated_node_ids()));
CREATE POLICY project_nodes_lead_delete ON project_nodes FOR DELETE
  USING (parent_id IN (SELECT app_user_delegated_node_ids()));

ALTER TABLE node_dependencies ENABLE ROW LEVEL SECURITY;
CREATE POLICY node_dependencies_member ON node_dependencies
  USING (node_id IN (SELECT id FROM project_nodes WHERE org_id IN (SELECT app_user_org_ids())));

-- +goose Down
DROP TABLE IF EXISTS node_dependencies, project_nodes;
DROP FUNCTION IF EXISTS app_user_delegated_node_ids(), project_nodes_same_job();
