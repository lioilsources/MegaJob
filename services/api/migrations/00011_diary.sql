-- +goose Up
-- Diary of a shift (increment 1.8, A7): one entry per shift with the
-- percent done, a note, material and the tasks done; voice notes are kept
-- as sound at once and transcribed later by the worker. A closed entry
-- needed two photos before, two after and the percent done.

CREATE TABLE voice_notes (
  id                  uuid PRIMARY KEY,
  org_id              uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  project_id          uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  shift_id            uuid NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
  member_id           uuid NOT NULL REFERENCES provider_members(id),
  user_id             uuid NOT NULL REFERENCES users(id),
  content_type        text NOT NULL,
  bytes               int NOT NULL CHECK (bytes > 0),
  duration_ms         int CHECK (duration_ms >= 0),
  sha256              text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  storage_key         text NOT NULL UNIQUE,
  captured_at         timestamptz NOT NULL,
  received_at         timestamptz NOT NULL,
  late_sync           bool NOT NULL,
  transcript          text,
  transcript_status   text NOT NULL DEFAULT 'pending' CHECK (transcript_status IN ('pending', 'done', 'failed')),
  transcript_attempts int NOT NULL DEFAULT 0,
  transcribed_at      timestamptz,
  idempotency_key     text NOT NULL,
  UNIQUE (user_id, idempotency_key)
);
CREATE INDEX voice_notes_shift ON voice_notes (shift_id, captured_at);
CREATE INDEX voice_notes_pending ON voice_notes (received_at) WHERE transcript_status = 'pending';

ALTER TABLE voice_notes ENABLE ROW LEVEL SECURITY;
CREATE POLICY voice_notes_member ON voice_notes FOR SELECT
  USING (org_id IN (SELECT app_user_org_ids()));

CREATE TABLE diary_entries (
  shift_id        uuid PRIMARY KEY REFERENCES shifts(id) ON DELETE CASCADE,
  org_id          uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  project_id      uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  member_id       uuid NOT NULL REFERENCES provider_members(id),
  user_id         uuid NOT NULL REFERENCES users(id),
  percent_done    int CHECK (percent_done BETWEEN 0 AND 100),
  note            text NOT NULL DEFAULT '' CHECK (length(note) <= 4000),
  material        text NOT NULL DEFAULT '' CHECK (length(material) <= 2000),
  tasks_done      jsonb NOT NULL DEFAULT '[]',
  captured_at     timestamptz NOT NULL,
  received_at     timestamptz NOT NULL,
  closed_at       timestamptz,
  idempotency_key text NOT NULL
);
CREATE INDEX diary_entries_project ON diary_entries (project_id);

ALTER TABLE diary_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY diary_entries_member ON diary_entries FOR SELECT
  USING (org_id IN (SELECT app_user_org_ids()));

-- +goose Down
DROP TABLE IF EXISTS diary_entries;
DROP TABLE IF EXISTS voice_notes;
