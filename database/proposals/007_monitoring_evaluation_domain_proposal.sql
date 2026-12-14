-- CHM-SFD V11.2 | 11S61 Monitoring & Evaluation
-- PROPOSAL ONLY. Not applied to Neon.
-- Target for later reviewed migration: CHM-SFD-TEST / chm-sfd-test-dev.
-- Keep monitoring visit reports separate from the operational follow-up event log.

CREATE TABLE IF NOT EXISTS public.chm_monitoring_visits (
    monitoring_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    activity_no bigint NULL REFERENCES public.chm_field_activities(activity_no) ON UPDATE RESTRICT ON DELETE RESTRICT,
    monitoring_number text NOT NULL,
    branch_name text NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
    project_number text NOT NULL REFERENCES public.chm_projects(project_number) ON UPDATE RESTRICT ON DELETE RESTRICT,
    project_name_snapshot text NULL,
    project_officer_snapshot text NULL,
    main_sector_snapshot text NULL,
    sub_sector_snapshot text NULL,
    unit_name_snapshot text NULL,
    funder_snapshot text NULL,
    agreement_number_snapshot text NULL,
    agreement_name_snapshot text NULL,
    contract_number_snapshot text NULL,
    implementing_partner_snapshot text NULL,
    address_snapshot text NULL,
    community_type_snapshot text NULL,
    project_start_date_snapshot date NULL,
    project_end_date_snapshot date NULL,
    monitoring_executor text NULL,
    monitoring_type text NULL,
    objective text NULL,
    visit_notes text NULL,
    result text NULL,
    recommendations text NULL,
    required_actions text NULL,
    followup_start_date date NULL,
    followup_completion_date date NULL,
    followup_status text NULL,
    next_followup_date date NULL,
    project_status_snapshot text NULL,
    project_type_snapshot text NULL,
    project_awareness_status text NULL,
    report_created_at timestamptz NULL,
    photos_text_reference text NULL,
    attachments_text_reference text NULL,
    created_by text NULL,
    notes text NULL,
    source_sheet text NOT NULL DEFAULT 'المتابعة_والتقييم',
    source_record_number text NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chm_monitoring_dates_ck CHECK (
      followup_completion_date IS NULL OR followup_start_date IS NULL
      OR followup_completion_date >= followup_start_date
    )
);
CREATE INDEX IF NOT EXISTS chm_monitoring_visits_project_date_idx ON public.chm_monitoring_visits (project_number, report_created_at DESC);
CREATE INDEX IF NOT EXISTS chm_monitoring_visits_branch_status_idx ON public.chm_monitoring_visits (branch_name, followup_status);
CREATE INDEX IF NOT EXISTS chm_monitoring_visits_next_date_idx ON public.chm_monitoring_visits (next_followup_date) WHERE next_followup_date IS NOT NULL;
CREATE INDEX IF NOT EXISTS chm_monitoring_visits_activity_idx ON public.chm_monitoring_visits (activity_no) WHERE activity_no IS NOT NULL;

-- Append-oriented operational follow-up history. No operation FK until the Operations domain is approved.
CREATE TABLE IF NOT EXISTS public.chm_followup_log (
    followup_log_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_number text NOT NULL,
    operation_number text NULL,
    action text NULL,
    actor_name text NULL,
    occurred_at timestamptz NULL,
    branch_name text NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
    project_number text NULL REFERENCES public.chm_projects(project_number) ON UPDATE RESTRICT ON DELETE RESTRICT,
    project_name_snapshot text NULL,
    project_officer_snapshot text NULL,
    main_sector_snapshot text NULL,
    sub_sector_snapshot text NULL,
    unit_name_snapshot text NULL,
    funder_snapshot text NULL,
    details text NULL,
    notes text NULL,
    source_sheet text NOT NULL DEFAULT 'سجل_المتابعة',
    source_record_number text NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chm_followup_log_project_time_idx ON public.chm_followup_log (project_number, occurred_at DESC);
CREATE INDEX IF NOT EXISTS chm_followup_log_operation_idx ON public.chm_followup_log (operation_number) WHERE operation_number IS NOT NULL;
CREATE INDEX IF NOT EXISTS chm_followup_log_branch_time_idx ON public.chm_followup_log (branch_name, occurred_at DESC);

-- Attachments use chm_attachments with entity_type='monitoring_visit' and entity_id=monitoring_id::text.
-- Application layer must enforce append-only history, branch authorization, identity attribution, and audit events.
