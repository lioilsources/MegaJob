-- +goose Up
-- Network of craftsmen, trades and sites (increment 1.4a).

-- Trades (plan 21.1 trade_tags). Global tags have no workspace; a workspace
-- may add its own and use it at once (B4).
CREATE TABLE trade_tags (
  slug                    text PRIMARY KEY CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  label_cs                text NOT NULL CHECK (length(label_cs) BETWEEN 1 AND 80),
  synonyms                text[] NOT NULL DEFAULT '{}',
  merged_into             text REFERENCES trade_tags(slug),
  created_by_org_id       uuid REFERENCES organizations(id) ON DELETE CASCADE,
  created_at              timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX trade_tags_org ON trade_tags (created_by_org_id);

INSERT INTO trade_tags (slug, label_cs, synonyms) VALUES
  ('bouraci-prace', 'Bourací práce', '{demolice,bourání}'),
  ('zednik', 'Zedník', '{zednické práce}'),
  ('sadrokarton', 'Sádrokartonář', '{sdk}'),
  ('elektrikar', 'Elektrikář', '{elektro,elektroinstalace}'),
  ('instalater', 'Instalatér', '{voda,topení,vodoinstalace}'),
  ('topenar', 'Topenář', '{topení}'),
  ('obkladac', 'Obkladač', '{obklady,dlažba}'),
  ('podlahar', 'Podlahář', '{podlahy,vinyl,parkety}'),
  ('malir', 'Malíř', '{malování,natěrač}'),
  ('truhlar', 'Truhlář', '{nábytek,kuchyně}'),
  ('omitkar', 'Omítkář', '{omítky,štuky}'),
  ('klempir', 'Klempíř', '{}'),
  ('pokryvac', 'Pokrývač', '{střechy}'),
  ('zamecnik', 'Zámečník', '{}'),
  ('uklid', 'Úklid', '{úklid po stavbě}'),
  ('odvoz-sute', 'Odvoz suti', '{kontejner}');

ALTER TABLE trade_tags ENABLE ROW LEVEL SECURITY;
CREATE POLICY trade_tags_visible ON trade_tags
  USING (created_by_org_id IS NULL OR created_by_org_id IN (SELECT app_user_org_ids()));

-- What a craftsman does, as the workspace sees it.
ALTER TABLE workspace_providers ADD COLUMN trade_tags text[] NOT NULL DEFAULT '{}';

-- Sites of the jobs. The site's own point is needed for the geofence;
-- craftsmen's coordinates are never stored (CLAUDE.md rule 1).
CREATE TABLE sites (
  id                uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id            uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  address_text      text NOT NULL CHECK (length(address_text) BETWEEN 1 AND 300),
  ruian_id          bigint,
  geog              geography(Point, 4326) NOT NULL,
  geofence_radius_m int NOT NULL DEFAULT 150 CHECK (geofence_radius_m BETWEEN 30 AND 2000),
  access_note       text NOT NULL DEFAULT '' CHECK (length(access_note) <= 2000),
  building_note     text NOT NULL DEFAULT '' CHECK (length(building_note) <= 2000),
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX sites_org ON sites (org_id);
CREATE TRIGGER sites_updated_at BEFORE UPDATE ON sites
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
ALTER TABLE sites ENABLE ROW LEVEL SECURITY;
CREATE POLICY sites_member ON sites
  USING (org_id IN (SELECT app_user_org_ids()));

-- Coordinators read the names and numbers of their colleagues and of the
-- craftsmen in their network, nobody else's.
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY users_visible ON users
  USING (id = app_current_user()
      OR id IN (SELECT user_id FROM memberships)
      OR id IN (SELECT user_id FROM provider_members));
GRANT SELECT (phone) ON users TO megajob_app;

-- Address search reads RÚIAN (kit table, readable by megajob_app through the
-- default privileges of 00001).

-- +goose Down
REVOKE SELECT (phone) ON users FROM megajob_app;
DROP POLICY IF EXISTS users_visible ON users;
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
DROP TABLE IF EXISTS sites, trade_tags;
ALTER TABLE workspace_providers DROP COLUMN IF EXISTS trade_tags;
