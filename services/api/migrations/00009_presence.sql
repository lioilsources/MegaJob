-- +goose Up
-- Presence on site (increment 1.6, plan 12 and "Ověření přítomnosti"):
-- capture, then verify. The server checks the site's radius and keeps only
-- the outcome and the accuracy. There are NO coordinate columns here, by
-- design (hard rule 1, A4).

CREATE TABLE presence_events (
  id              uuid PRIMARY KEY DEFAULT uuid_v7(),
  org_id          uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  shift_id        uuid NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
  member_id       uuid NOT NULL REFERENCES provider_members(id),
  user_id         uuid NOT NULL REFERENCES users(id),
  kind            text NOT NULL CHECK (kind IN ('en_route', 'check_in', 'check_out', 'ping')),
  captured_at     timestamptz NOT NULL,
  received_at     timestamptz NOT NULL,
  within_geofence bool,
  accuracy_m      int CHECK (accuracy_m >= 0),
  distance_bucket text CHECK (distance_bucket IN ('in', 'near', 'far')),
  mock_location   bool NOT NULL DEFAULT false,
  attestation_ok  bool,
  late_sync       bool NOT NULL,
  idempotency_key text NOT NULL,
  UNIQUE (user_id, idempotency_key),
  -- An event with a position has its outcome; en_route needs none.
  CHECK ((within_geofence IS NULL) = (distance_bucket IS NULL))
);
CREATE INDEX presence_events_shift ON presence_events (shift_id, captured_at);

ALTER TABLE presence_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY presence_events_member ON presence_events FOR SELECT
  USING (org_id IN (SELECT app_user_org_ids()));

-- What the coordinator and the customer see of a shift: times, not places.
ALTER TABLE shifts
  ADD COLUMN check_in_at       timestamptz,
  ADD COLUMN check_in_verified bool,
  ADD COLUMN check_out_at      timestamptz;

-- +goose Down
ALTER TABLE shifts DROP COLUMN IF EXISTS check_out_at, DROP COLUMN IF EXISTS check_in_verified,
  DROP COLUMN IF EXISTS check_in_at;
DROP TABLE IF EXISTS presence_events;
