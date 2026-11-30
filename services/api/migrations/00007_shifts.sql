-- +goose Up
-- Shifts (šichty) offered to craftsmen (increment 1.4d, plan 21.1, C1).
-- A shift is one visit on site. The system offers work, it never assigns
-- it (CLAUDE.md rule 8): a new shift is 'offered'; acceptance, release and
-- the freeze to 'firm' come with the craftsman app (1.5).
CREATE TABLE shifts (
  id             uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id         uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  project_id     uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  node_id        uuid REFERENCES project_nodes(id) ON DELETE SET NULL, -- outline refuses deleting nodes with live shifts
  provider_id    uuid NOT NULL REFERENCES providers(id),
  member_id      uuid NOT NULL REFERENCES provider_members(id),
  planned_date   date NOT NULL,
  window_start   time NOT NULL,
  window_end     time NOT NULL,
  kind           text NOT NULL CHECK (kind IN ('micro', 'half', 'day', 'block_day')),
  task_summary   text NOT NULL DEFAULT '' CHECK (length(task_summary) <= 500),
  tasks          jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(tasks) = 'array'),
  status         text NOT NULL DEFAULT 'offered' CHECK (status IN ('offered', 'held', 'firm', 'en_route', 'checked_in',
                                                                   'checked_out', 'declined', 'released', 'no_show', 'cancelled')),
  firm_at        timestamptz,
  release_reason text CHECK (length(release_reason) <= 500),
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now(),
  CHECK (window_end > window_start)
);
CREATE INDEX shifts_project ON shifts (project_id, planned_date, window_start);
CREATE INDEX shifts_org_day ON shifts (org_id, planned_date);
CREATE INDEX shifts_member_day ON shifts (member_id, planned_date);
CREATE INDEX shifts_node ON shifts (node_id) WHERE node_id IS NOT NULL;
CREATE TRIGGER shifts_updated_at BEFORE UPDATE ON shifts
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- The member belongs to the provider; the node and the job agree.
-- +goose StatementBegin
CREATE FUNCTION shifts_consistent() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM provider_members WHERE id = NEW.member_id AND provider_id = NEW.provider_id) THEN
    RAISE EXCEPTION 'member % is not in provider %', NEW.member_id, NEW.provider_id USING ERRCODE = '23503';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM projects WHERE id = NEW.project_id AND org_id = NEW.org_id) THEN
    RAISE EXCEPTION 'job % is not in workspace %', NEW.project_id, NEW.org_id USING ERRCODE = '23503';
  END IF;
  IF NEW.node_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_nodes WHERE id = NEW.node_id AND project_id = NEW.project_id) THEN
    RAISE EXCEPTION 'node % is not in job %', NEW.node_id, NEW.project_id USING ERRCODE = '23503';
  END IF;
  RETURN NEW;
END;
$$;
-- +goose StatementEnd
CREATE TRIGGER shifts_consistent BEFORE INSERT OR UPDATE OF org_id, project_id, node_id, provider_id, member_id ON shifts
  FOR EACH ROW EXECUTE FUNCTION shifts_consistent();

-- Live shifts under a node's subtree, whoever asks (a crew lead does not
-- see shifts). Deleting such a node would lose them, so it is refused.
-- +goose StatementBegin
CREATE FUNCTION node_live_shifts(p_node uuid) RETURNS int
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH RECURSIVE sub AS (
    SELECT id FROM project_nodes WHERE id = p_node
    UNION
    SELECT c.id FROM project_nodes c JOIN sub ON c.parent_id = sub.id
  )
  SELECT count(*)::int FROM shifts WHERE node_id IN (SELECT id FROM sub)
    AND status NOT IN ('declined', 'released', 'cancelled')
$$;
-- +goose StatementEnd

-- +goose StatementBegin
CREATE FUNCTION project_nodes_keep_shifts() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM shifts WHERE node_id = OLD.id AND status NOT IN ('declined', 'released', 'cancelled')) THEN
    RAISE EXCEPTION 'node % has live shifts', OLD.id USING ERRCODE = '23503';
  END IF;
  RETURN OLD;
END;
$$;
-- +goose StatementEnd
CREATE TRIGGER project_nodes_keep_shifts BEFORE DELETE ON project_nodes
  FOR EACH ROW EXECUTE FUNCTION project_nodes_keep_shifts();

ALTER TABLE shifts ENABLE ROW LEVEL SECURITY;
CREATE POLICY shifts_member ON shifts
  USING (org_id IN (SELECT app_user_org_ids()));

-- +goose Down
DROP TRIGGER IF EXISTS project_nodes_keep_shifts ON project_nodes;
DROP TABLE IF EXISTS shifts;
DROP FUNCTION IF EXISTS shifts_consistent(), node_live_shifts(uuid), project_nodes_keep_shifts();
