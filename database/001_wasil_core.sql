-- Wasil hybrid architecture: PostgreSQL schema proposal
-- DESIGN ARTIFACT ONLY. Not applied to any Neon project or CHM-SFD database.
BEGIN;

CREATE SCHEMA IF NOT EXISTS wasil;

CREATE TABLE IF NOT EXISTS wasil.reference_sync_runs (
  sync_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_system text NOT NULL CHECK (source_system IN ('CHM_SFD_MIS','CHM_SFD')),
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  status text NOT NULL CHECK (status IN ('running','succeeded','failed','partial')),
  cursor_value text,
  records_seen integer NOT NULL DEFAULT 0 CHECK (records_seen >= 0),
  error_summary text
);

CREATE TABLE IF NOT EXISTS wasil.locations (
  location_id text PRIMARY KEY,
  parent_location_id text REFERENCES wasil.locations(location_id),
  location_type text NOT NULL CHECK (location_type IN ('governorate','district','subdistrict','village','neighborhood')),
  name_ar text NOT NULL,
  source_updated_at timestamptz,
  synced_at timestamptz NOT NULL DEFAULT now(),
  is_active boolean NOT NULL DEFAULT true,
  UNIQUE(parent_location_id, location_type, name_ar)
);

CREATE TABLE IF NOT EXISTS wasil.projects (
  project_id text PRIMARY KEY,
  project_number text,
  project_name text NOT NULL,
  status text NOT NULL,
  district_id text REFERENCES wasil.locations(location_id),
  subdistrict_id text REFERENCES wasil.locations(location_id),
  village_id text REFERENCES wasil.locations(location_id),
  completion_percent numeric(5,2) CHECK (completion_percent BETWEEN 0 AND 100),
  disbursement_percent numeric(5,2) CHECK (disbursement_percent BETWEEN 0 AND 100),
  project_officer text,
  source_updated_at timestamptz,
  synced_at timestamptz NOT NULL DEFAULT now(),
  is_active boolean NOT NULL DEFAULT true
);
CREATE INDEX IF NOT EXISTS projects_geo_active_idx
  ON wasil.projects(district_id, subdistrict_id, village_id)
  WHERE is_active AND status <> 'مُنجز';

CREATE TABLE IF NOT EXISTS wasil.intake_operations (
  intake_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  receipt_number text NOT NULL UNIQUE,
  channel text NOT NULL CHECK (channel IN ('wasil_mobile','google_form','website','field_team')),
  operation_type text NOT NULL CHECK (operation_type IN ('complaint','report','request','inquiry','suggestion','compliment')),
  anonymous boolean NOT NULL DEFAULT false,
  submitter_name text,
  gender_id text,
  phone text,
  secondary_phone text,
  email text,
  complainant_role text,
  accused_party text,
  location_snapshot jsonb NOT NULL,
  project_id text REFERENCES wasil.projects(project_id),
  project_name_submitted text NOT NULL,
  subject text NOT NULL,
  summary text NOT NULL,
  additional_data text,
  status text NOT NULL DEFAULT 'received' CHECK (status IN ('received','under_review','returned_for_completion','rejected','approved_for_transfer','transferred')),
  submitted_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (NOT anonymous OR operation_type = 'report'),
  CHECK (anonymous OR submitter_name IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS intake_status_date_idx ON wasil.intake_operations(status, submitted_at DESC);

CREATE TABLE IF NOT EXISTS wasil.attachments (
  attachment_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  intake_id uuid NOT NULL REFERENCES wasil.intake_operations(intake_id),
  object_key text NOT NULL UNIQUE,
  original_filename text NOT NULL,
  media_type text NOT NULL,
  size_bytes bigint NOT NULL CHECK (size_bytes > 0),
  sha256 text,
  scan_status text NOT NULL DEFAULT 'pending' CHECK (scan_status IN ('pending','clean','quarantined','rejected')),
  uploaded_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS wasil.review_events (
  event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  intake_id uuid NOT NULL REFERENCES wasil.intake_operations(intake_id),
  actor_id text NOT NULL,
  action text NOT NULL CHECK (action IN ('assigned','edited','returned','rejected','approved','transferred')),
  previous_status text,
  new_status text NOT NULL,
  reason text,
  changed_fields jsonb,
  occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS review_events_intake_date_idx ON wasil.review_events(intake_id, occurred_at);

CREATE TABLE IF NOT EXISTS wasil.idempotency_keys (
  channel text NOT NULL,
  idempotency_key text NOT NULL,
  payload_sha256 text NOT NULL,
  intake_id uuid NOT NULL REFERENCES wasil.intake_operations(intake_id),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY(channel, idempotency_key)
);

CREATE TABLE IF NOT EXISTS wasil.team_access_grants (
  grant_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id text NOT NULL REFERENCES wasil.projects(project_id),
  user_id text NOT NULL,
  role_code text NOT NULL CHECK (role_code IN ('project_team','data_entry','branch_complaints_officer','system_admin')),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz,
  revoked_at timestamptz,
  created_by text NOT NULL,
  CHECK (valid_until IS NULL OR valid_until > valid_from)
);

CREATE TABLE IF NOT EXISTS wasil.external_transfer_log (
  transfer_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  intake_id uuid NOT NULL REFERENCES wasil.intake_operations(intake_id),
  target_system text NOT NULL CHECK (target_system IN ('CHM_SFD')),
  external_record_id text,
  status text NOT NULL CHECK (status IN ('pending','succeeded','failed')),
  request_hash text,
  response_summary text,
  attempted_at timestamptz NOT NULL DEFAULT now()
);

COMMIT;
