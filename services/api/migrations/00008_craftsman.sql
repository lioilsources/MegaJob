-- +goose Up
-- Craftsman side of shifts (increment 1.5a): accept, decline, release, the
-- freeze to firm, notifications for coordinators (plan 21.1 notifications).

CREATE TABLE notifications (
  id         uuid PRIMARY KEY DEFAULT uuid_v7(),
  user_id    uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  org_id     uuid REFERENCES organizations(id) ON DELETE CASCADE,
  type       text NOT NULL CHECK (type ~ '^[a-z_]+$'),
  payload    jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  sent_at    timestamptz,
  read_at    timestamptz
);
CREATE INDEX notifications_user ON notifications (user_id, created_at DESC);
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY notifications_own ON notifications
  USING (user_id = app_current_user());

-- Due freezes are found by start time.
CREATE INDEX shifts_held ON shifts (planned_date) WHERE status = 'held';

-- +goose Down
DROP INDEX IF EXISTS shifts_held;
DROP TABLE IF EXISTS notifications;
