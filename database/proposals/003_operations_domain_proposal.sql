-- CHM-SFD V11.2 / Proposal 003 — Operations domain
-- PROPOSAL ONLY. Not applied to Neon. No operational data included.
-- Source: 26-Nov-2026 workbook headers. Types/options not evidenced by source rows remain provisional.
BEGIN;

CREATE TABLE IF NOT EXISTS public.chm_operations (
 operation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 operation_number TEXT NOT NULL UNIQUE,
 operation_type TEXT, created_by_name TEXT, added_at TIMESTAMPTZ, due_at DATE,
 operation_status TEXT, intake_channel TEXT, phone_primary TEXT, submitter_name TEXT,
 submitter_gender TEXT, submitter_capacity TEXT, phone_secondary TEXT, fax_or_other_number TEXT,
 submitter_email TEXT, branch_name TEXT REFERENCES public.chm_branches(branch_name),
 governorate TEXT, district TEXT, subdistrict TEXT, village_or_neighborhood TEXT,
 respondent_or_accused TEXT, subject TEXT, operation_summary TEXT, additional_details TEXT,
 source_attachments_text TEXT, sensitivity_level TEXT, main_category TEXT, sub_category TEXT,
 sub_category_2 TEXT, minute_number TEXT,
 priority TEXT CHECK (priority IS NULL OR priority IN ('عادية','عاجلة')),
 project_number TEXT REFERENCES public.chm_projects(project_number),
 project_name_snapshot TEXT, project_officer_snapshot TEXT, main_sector_snapshot TEXT,
 sub_sector_snapshot TEXT, unit_snapshot TEXT, funder_snapshot TEXT, project_type_snapshot TEXT,
 agreement_number_snapshot TEXT, agreement_name_snapshot TEXT, contract_number_snapshot TEXT,
 implementing_partner_snapshot TEXT, project_address_snapshot TEXT, community_type_snapshot TEXT,
 project_start_date_snapshot DATE, project_end_date_snapshot DATE, project_stage_snapshot TEXT,
 referral_required_summary TEXT, responder_name_current TEXT, responder_reply_current TEXT,
 responder_reply_attachments_text TEXT, responder_reply_status TEXT, responder_decision TEXT,
 responder_reply_justification TEXT, last_referral_by TEXT, last_referral_at DATE,
 last_referral_date_snapshot DATE, internal_reply_at DATE, response_due_at DATE,
 response_due_days INTEGER CHECK (response_due_days IS NULL OR response_due_days >= 0),
 response_time_status TEXT,
 referral_review_count INTEGER CHECK (referral_review_count IS NULL OR referral_review_count >= 0),
 final_reply_text TEXT, complainant_reply_channels TEXT, reply_message_text TEXT,
 final_reply_at DATE, final_reply_by TEXT, final_reply_status TEXT, closure_attachments_text TEXT,
 final_evaluation TEXT, development_required TEXT, closed_at DATE, closed_by TEXT,
 input_type TEXT, import_source TEXT, source_record_id TEXT, imported_at TIMESTAMPTZ,
 source_notes TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 CHECK (project_end_date_snapshot IS NULL OR project_start_date_snapshot IS NULL
        OR project_end_date_snapshot >= project_start_date_snapshot)
);
CREATE INDEX IF NOT EXISTS chm_operations_project_idx ON public.chm_operations(project_number, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_branch_status_idx ON public.chm_operations(branch_name, operation_status, due_at);
CREATE INDEX IF NOT EXISTS chm_operations_due_idx ON public.chm_operations(due_at) WHERE closed_at IS NULL;
CREATE INDEX IF NOT EXISTS chm_operations_subject_search_idx ON public.chm_operations USING btree (lower(subject));

CREATE TABLE IF NOT EXISTS public.chm_operation_responders (
 responder_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
 source_record_number TEXT, responder_name TEXT NOT NULL, responder_email TEXT,
 branch_name TEXT REFERENCES public.chm_branches(branch_name),
 referral_number TEXT, responded_at DATE,
 project_number TEXT REFERENCES public.chm_projects(project_number),
 project_name_snapshot TEXT, project_officer_snapshot TEXT, main_sector_snapshot TEXT,
 sub_sector_snapshot TEXT, unit_snapshot TEXT, funder_snapshot TEXT, referral_at DATE,
 last_referral_date_col_16 DATE, last_referral_date_col_17 DATE,
 referral_count INTEGER CHECK (referral_count IS NULL OR referral_count >= 0),
 active_source_value TEXT, source_notes TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_operation_responders_operation_idx
 ON public.chm_operation_responders(operation_id, responder_name);

CREATE TABLE IF NOT EXISTS public.chm_operation_referrals (
 referral_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
 referral_number TEXT NOT NULL, source_referral_id TEXT, referred_at DATE, referred_by TEXT,
 branch_name TEXT REFERENCES public.chm_branches(branch_name), recipient_entity TEXT,
 responder_id BIGINT REFERENCES public.chm_operation_responders(responder_id) ON DELETE RESTRICT,
 referral_reason TEXT, response_due_at DATE, referral_status TEXT, responded_at DATE,
 response_text TEXT,
 response_attachment_id UUID REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
 delay_days INTEGER CHECK (delay_days IS NULL OR delay_days >= 0), source_notes TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 UNIQUE (operation_id, referral_number)
);
CREATE INDEX IF NOT EXISTS chm_operation_referrals_due_idx
 ON public.chm_operation_referrals(response_due_at, referral_status);
CREATE INDEX IF NOT EXISTS chm_operation_referrals_operation_idx
 ON public.chm_operation_referrals(operation_id, referred_at DESC);

CREATE TABLE IF NOT EXISTS public.chm_operation_history (
 history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
 source_record_number TEXT, action_name TEXT, actor_name TEXT, occurred_at TIMESTAMPTZ,
 branch_name TEXT REFERENCES public.chm_branches(branch_name),
 project_number TEXT REFERENCES public.chm_projects(project_number),
 project_name_snapshot TEXT, project_officer_snapshot TEXT, main_sector_snapshot TEXT,
 sub_sector_snapshot TEXT, unit_snapshot TEXT, funder_snapshot TEXT, details TEXT,
 source_notes TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_operation_history_timeline_idx
 ON public.chm_operation_history(operation_id, occurred_at DESC);

CREATE TABLE IF NOT EXISTS public.chm_operation_analysis (
 analysis_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
 source_analysis_number TEXT, branch_name TEXT REFERENCES public.chm_branches(branch_name),
 subject_snapshot TEXT, needs_analysis_source_value TEXT, root_cause TEXT,
 contributing_causes TEXT, impact TEXT, source_notes_col_16 TEXT,
 created_at_source TIMESTAMPTZ, created_by_source TEXT,
 project_number TEXT REFERENCES public.chm_projects(project_number),
 project_name_snapshot TEXT, project_officer_snapshot TEXT, main_sector_snapshot TEXT,
 sub_sector_snapshot TEXT, unit_snapshot TEXT, funder_snapshot TEXT,
 agreement_number_snapshot TEXT, agreement_name_snapshot TEXT, contract_number_snapshot TEXT,
 implementing_partner_snapshot TEXT, project_address_snapshot TEXT, community_type_snapshot TEXT,
 project_start_date_snapshot DATE, project_end_date_snapshot DATE, source_notes_col_34 TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_operation_analysis_operation_idx
 ON public.chm_operation_analysis(operation_id, created_at DESC);

CREATE TABLE IF NOT EXISTS public.chm_corrective_actions (
 corrective_action_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 analysis_id BIGINT NOT NULL REFERENCES public.chm_operation_analysis(analysis_id) ON DELETE RESTRICT,
 action_description TEXT NOT NULL, responsible_name TEXT, due_at DATE, action_status TEXT,
 implementation_evidence TEXT, implemented_at DATE, verification TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_corrective_actions_due_idx
 ON public.chm_corrective_actions(due_at, action_status);

CREATE TABLE IF NOT EXISTS public.chm_operation_attachments (
 operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
 attachment_id UUID NOT NULL REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
 attachment_role TEXT NOT NULL CHECK (attachment_role IN
  ('operation','responder_reply','referral_reply','closure','corrective_action')),
 corrective_action_id BIGINT REFERENCES public.chm_corrective_actions(corrective_action_id) ON DELETE RESTRICT,
 linked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY (operation_id, attachment_id, attachment_role),
 CHECK ((attachment_role = 'corrective_action') = (corrective_action_id IS NOT NULL))
);

COMMIT;