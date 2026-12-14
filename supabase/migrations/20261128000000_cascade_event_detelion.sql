ALTER TABLE events
DROP CONSTRAINT events_schedule_id_fkey;

ALTER TABLE events
ADD CONSTRAINT events_schedule_id_fkey
FOREIGN KEY (schedule_id)
REFERENCES schedules(schedule_id)
ON DELETE CASCADE;