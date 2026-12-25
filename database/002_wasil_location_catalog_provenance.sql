-- Wasil geographic catalog provenance and safe refresh support.
-- Design migration for the isolated TEST database only; not applied automatically.
BEGIN;

ALTER TABLE wasil.locations
  ADD COLUMN IF NOT EXISTS source_key text NOT NULL DEFAULT 'manual',
  ADD COLUMN IF NOT EXISTS source_file_row integer;

CREATE INDEX IF NOT EXISTS locations_source_active_idx
  ON wasil.locations(source_key, is_active, location_type);

COMMIT;
