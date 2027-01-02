-- Additive schema foundation for Wasil / CHM-SFD TEST only.
-- No staff, grants, rules, submissions, or production records are inserted.
ALTER TABLE wasil.intake_operations
  ADD COLUMN IF NOT EXISTS raw_submission jsonb;

CREATE TABLE IF NOT EXISTS wasil.team_access_requests (
  request_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL,
  project_id text NOT NULL REFERENCES wasil.projects(project_id),
  requested_role text NOT NULL CHECK (requested_role IN ('project_team','data_entry','branch_complaints_officer','system_admin')),
  reason text NOT NULL,
  requested_permissions text[] NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','returned_for_completion','rejected','cancelled')),
  decision_by text,
  decision_reason text,
  decided_at timestamptz,
  grant_id uuid REFERENCES wasil.team_access_grants(grant_id),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((status = 'pending' AND decided_at IS NULL) OR status <> 'pending')
);
CREATE INDEX IF NOT EXISTS team_access_requests_user_status_idx
  ON wasil.team_access_requests(user_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS team_access_requests_project_status_idx
  ON wasil.team_access_requests(project_id, status, created_at DESC);

CREATE TABLE IF NOT EXISTS wasil.team_submissions (
  submission_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  receipt_number text NOT NULL UNIQUE,
  project_id text NOT NULL REFERENCES wasil.projects(project_id),
  submitted_by text NOT NULL,
  form_type text NOT NULL CHECK (form_type IN ('field_activity','awareness_report','box_opening_minutes','followup_report','stock_request','other_team_report')),
  schema_version integer NOT NULL CHECK (schema_version > 0),
  form_data jsonb NOT NULL,
  status text NOT NULL DEFAULT 'received' CHECK (status IN ('received','under_review','returned_for_completion','accepted','rejected')),
  idempotency_key text NOT NULL,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (submitted_by, idempotency_key)
);
CREATE INDEX IF NOT EXISTS team_submissions_project_status_idx
  ON wasil.team_submissions(project_id, status, submitted_at DESC);
CREATE INDEX IF NOT EXISTS team_submissions_submitter_date_idx
  ON wasil.team_submissions(submitted_by, submitted_at DESC);

CREATE TABLE IF NOT EXISTS wasil.team_submission_attachments (
  attachment_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES wasil.team_submissions(submission_id),
  storage_key text NOT NULL UNIQUE,
  original_filename text NOT NULL,
  media_type text NOT NULL,
  size_bytes bigint NOT NULL CHECK (size_bytes > 0 AND size_bytes <= 10485760),
  sha256 text,
  scan_status text NOT NULL DEFAULT 'pending' CHECK (scan_status IN ('pending','clean','quarantined','rejected')),
  uploaded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS team_submission_attachments_submission_idx
  ON wasil.team_submission_attachments(submission_id);

CREATE TABLE IF NOT EXISTS wasil.notification_rules (
  rule_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  rule_code text NOT NULL UNIQUE,
  rule_name text NOT NULL,
  source_module text NOT NULL,
  record_type text NOT NULL,
  rule_definition jsonb NOT NULL,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','approved','paused','retired')),
  effective_from timestamptz,
  effective_until timestamptz,
  approved_by text,
  approved_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from),
  CHECK ((status <> 'approved') OR (approved_by IS NOT NULL AND approved_at IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS wasil.notifications (
  notification_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  rule_id uuid REFERENCES wasil.notification_rules(rule_id),
  source_module text NOT NULL,
  source_record_id text NOT NULL,
  project_id text REFERENCES wasil.projects(project_id),
  title text NOT NULL,
  details text,
  due_at timestamptz,
  priority text NOT NULL DEFAULT 'normal' CHECK (priority IN ('low','normal','high','urgent')),
  sensitivity text,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','acknowledged','escalated','closed','cancelled')),
  assigned_to text,
  first_notified_at timestamptz,
  last_notified_at timestamptz,
  notification_count integer NOT NULL DEFAULT 0 CHECK (notification_count >= 0),
  escalation_level integer NOT NULL DEFAULT 0 CHECK (escalation_level >= 0),
  dedupe_key text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz
);
CREATE INDEX IF NOT EXISTS notifications_project_status_due_idx
  ON wasil.notifications(project_id, status, due_at);

CREATE TABLE IF NOT EXISTS wasil.awareness_material_usage (
  usage_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id text NOT NULL REFERENCES wasil.projects(project_id),
  issue_reference text,
  activity_reference text,
  material_type text NOT NULL,
  quantity_issued numeric(14,3) NOT NULL CHECK (quantity_issued >= 0),
  quantity_used numeric(14,3) NOT NULL DEFAULT 0 CHECK (quantity_used >= 0),
  quantity_returned numeric(14,3) NOT NULL DEFAULT 0 CHECK (quantity_returned >= 0),
  quantity_remaining numeric(14,3) GENERATED ALWAYS AS (quantity_issued - quantity_used - quantity_returned) STORED,
  issued_at timestamptz,
  used_at timestamptz,
  used_by text,
  evidence_reference text,
  usage_status text NOT NULL DEFAULT 'recorded' CHECK (usage_status IN ('recorded','partially_used','fully_used','returned','cancelled')),
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (quantity_used + quantity_returned <= quantity_issued)
);
CREATE INDEX IF NOT EXISTS awareness_material_usage_project_date_idx
  ON wasil.awareness_material_usage(project_id, issued_at DESC);
