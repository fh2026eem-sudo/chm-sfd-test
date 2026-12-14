-- CHM-SFD V11.2 | 11S62 System, identity, audit and integrations
-- PROPOSAL ONLY. Do not apply before review and explicit approval.
-- Target only: CHM-SFD-TEST / chm-sfd-test-dev.
-- Never import the workbook's 'كلمة المرور المشفرة' field.
-- Use neon_auth."user" for identity and authentication.

CREATE TABLE IF NOT EXISTS public.chm_user_branch_roles (
 assignment_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 auth_user_id uuid NOT NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 branch_name text NOT NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
 app_role text NOT NULL,
 is_active boolean NOT NULL DEFAULT true,
 must_change_password boolean NOT NULL DEFAULT false,
 assigned_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 assigned_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NULL,
 notes text NULL,
 CHECK (expires_at IS NULL OR expires_at > assigned_at)
);
CREATE UNIQUE INDEX IF NOT EXISTS chm_user_branch_roles_active_uk ON public.chm_user_branch_roles(auth_user_id, branch_name) WHERE is_active;
CREATE INDEX IF NOT EXISTS chm_user_branch_roles_branch_role_idx ON public.chm_user_branch_roles(branch_name, app_role) WHERE is_active;

-- Non-secret settings only. Store secret references, never secret values.
CREATE TABLE IF NOT EXISTS public.chm_system_settings (
 setting_key text PRIMARY KEY,
 setting_value jsonb NOT NULL,
 description text NULL,
 updated_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 updated_at timestamptz NOT NULL DEFAULT now(),
 notes text NULL
);

-- Reuse existing chm_audit_events; do not create a duplicate audit table.
CREATE INDEX IF NOT EXISTS chm_audit_events_entity_time_idx ON public.chm_audit_events(entity_type, entity_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS chm_audit_events_branch_time_idx ON public.chm_audit_events(branch_name, occurred_at DESC);
-- Enforce append-only using DB privileges/triggers before operational use.

CREATE TABLE IF NOT EXISTS public.chm_attachment_links (
 attachment_link_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 attachment_id uuid NOT NULL REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
 relation_type text NOT NULL CHECK (relation_type IN ('operation','field_activity','action','monitoring_visit','box','opening_minute','inventory_request','import_batch')),
 relation_id text NOT NULL,
 branch_name text NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
 linked_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 linked_at timestamptz NOT NULL DEFAULT now(),
 description text NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS chm_attachment_links_uk ON public.chm_attachment_links(attachment_id, relation_type, relation_id);
CREATE INDEX IF NOT EXISTS chm_attachment_links_entity_idx ON public.chm_attachment_links(relation_type, relation_id);

CREATE TABLE IF NOT EXISTS public.chm_sms_messages (
 message_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 operation_number text NULL,
 phone_e164 text NOT NULL,
 message_type text NULL,
 template_key text NULL,
 body_redacted text NULL,
 requested_at timestamptz NOT NULL DEFAULT now(),
 provider_name text NULL,
 provider_message_id text NULL,
 send_status text NOT NULL DEFAULT 'queued' CHECK (send_status IN ('queued','sending','sent','delivered','failed','cancelled')),
 sent_at timestamptz NULL,
 delivered_at timestamptz NULL,
 delivery_status text NULL,
 error_code text NULL,
 error_message_redacted text NULL,
 idempotency_key text NOT NULL UNIQUE,
 requested_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 branch_name text NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
 notes text NULL
);
CREATE INDEX IF NOT EXISTS chm_sms_messages_operation_idx ON public.chm_sms_messages(operation_number, requested_at DESC);
CREATE INDEX IF NOT EXISTS chm_sms_messages_status_idx ON public.chm_sms_messages(send_status, requested_at DESC);

CREATE TABLE IF NOT EXISTS public.chm_import_batches (
 batch_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 original_file_name text NOT NULL,
 data_type text NOT NULL,
 imported_at timestamptz NOT NULL DEFAULT now(),
 imported_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 records_read integer NOT NULL DEFAULT 0,
 records_accepted integer NOT NULL DEFAULT 0,
 records_rejected integer NOT NULL DEFAULT 0,
 error_attachment_id uuid NULL REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
 batch_status text NOT NULL DEFAULT 'pending' CHECK (batch_status IN ('pending','validating','completed','completed_with_errors','failed','cancelled')),
 notes text NULL,
 CHECK (records_read >= 0 AND records_accepted >= 0 AND records_rejected >= 0 AND records_accepted + records_rejected <= records_read)
);
CREATE INDEX IF NOT EXISTS chm_import_batches_time_idx ON public.chm_import_batches(imported_at DESC);

CREATE TABLE IF NOT EXISTS public.chm_import_errors (
 import_error_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 batch_id uuid NOT NULL REFERENCES public.chm_import_batches(batch_id) ON DELETE RESTRICT,
 source_row_number integer NOT NULL CHECK (source_row_number > 0),
 field_name text NULL,
 error_code text NOT NULL,
 error_message text NOT NULL,
 rejected_record_reference text NULL,
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_import_errors_batch_idx ON public.chm_import_errors(batch_id, source_row_number);

CREATE TABLE IF NOT EXISTS public.chm_mis_sync_runs (
 sync_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 source_name text NOT NULL,
 data_type text NOT NULL,
 started_at timestamptz NOT NULL DEFAULT now(),
 finished_at timestamptz NULL,
 records_processed integer NOT NULL DEFAULT 0 CHECK (records_processed >= 0),
 result text NOT NULL DEFAULT 'running' CHECK (result IN ('running','success','partial_success','failed','cancelled')),
 error_message_redacted text NULL,
 cursor_reference text NULL,
 initiated_by uuid NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
 idempotency_key text NOT NULL UNIQUE,
 notes text NULL,
 CHECK (finished_at IS NULL OR finished_at >= started_at)
);
CREATE INDEX IF NOT EXISTS chm_mis_sync_runs_source_time_idx ON public.chm_mis_sync_runs(source_name, started_at DESC);

-- Before operational use: branch-scoped authorization, input validation, rate limits,
-- webhook signature verification, retries/backoff, secret rotation, redaction/retention,
-- and immutable audit recording are mandatory.
