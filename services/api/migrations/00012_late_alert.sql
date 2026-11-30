-- +goose Up
-- Board and alerts (increment 1.10, A10): a shift without a check-in 20
-- minutes after its window starts warns the coordinators once.
ALTER TABLE shifts ADD COLUMN late_alert_at timestamptz;
CREATE INDEX shifts_waiting_arrival ON shifts (planned_date)
  WHERE check_in_at IS NULL AND late_alert_at IS NULL AND status IN ('held', 'firm', 'en_route');

-- +goose Down
DROP INDEX IF EXISTS shifts_waiting_arrival;
ALTER TABLE shifts DROP COLUMN IF EXISTS late_alert_at;
