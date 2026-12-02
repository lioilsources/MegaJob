-- +goose Up
-- Media of a shift (increment 1.7, A5–A6): photos from the app's camera only,
-- bound to the shift and its day. Each has a sha256 of the stored bytes and a
-- 64-bit perceptual hash; a photo matching one of another shift points to it.

CREATE TABLE media (
  id              uuid PRIMARY KEY,
  org_id          uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  project_id      uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  shift_id        uuid NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
  member_id       uuid NOT NULL REFERENCES provider_members(id),
  user_id         uuid NOT NULL REFERENCES users(id),
  kind            text NOT NULL CHECK (kind IN ('before', 'after', 'problem', 'other')),
  content_type    text NOT NULL,
  bytes           int NOT NULL CHECK (bytes > 0),
  width           int NOT NULL CHECK (width > 0),
  height          int NOT NULL CHECK (height > 0),
  sha256          text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  phash           bigint NOT NULL,
  storage_key     text NOT NULL UNIQUE,
  captured_at     timestamptz NOT NULL,
  received_at     timestamptz NOT NULL,
  late_sync       bool NOT NULL,
  match_media_id  uuid REFERENCES media(id) ON DELETE SET NULL,
  match_kind      text CHECK (match_kind IN ('exact', 'similar')),
  idempotency_key text NOT NULL,
  UNIQUE (user_id, idempotency_key),
  CHECK ((match_media_id IS NULL) = (match_kind IS NULL))
);
CREATE INDEX media_shift ON media (shift_id, captured_at);
CREATE INDEX media_project ON media (project_id, captured_at);
CREATE INDEX media_sha256 ON media (sha256);

ALTER TABLE media ENABLE ROW LEVEL SECURITY;
CREATE POLICY media_member ON media FOR SELECT
  USING (org_id IN (SELECT app_user_org_ids()));

-- +goose Down
DROP TABLE IF EXISTS media;
