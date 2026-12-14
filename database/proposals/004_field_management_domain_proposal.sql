-- CHM-SFD V11.2 / 11S58 - Field management domain proposal
-- PROPOSAL ONLY. Not executed on Neon. Review field semantics and constraints before migration.
-- Source workbook contains headers only for these 12 sheets; no operational rows were inspected.
BEGIN;

CREATE TABLE IF NOT EXISTS chm_field_activity_participants (
    participant_row_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL CHECK (source_sheet IN ('أعضاء_اللجنة_الحاضرون','أعضاء_اللجنة_الغائبون','فريق_المشروع_الحاضرون','فريق_المشروع_الغائبون')),
    participant_group text NOT NULL CHECK (participant_group IN ('community_committee','project_team')),
    attendance_status text NOT NULL CHECK (attendance_status IN ('present','absent')),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_participants_record ON chm_field_activity_participants(record_no);

CREATE TABLE IF NOT EXISTS chm_field_activity_days (
    chm_field_activity_days_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تفاصيل_أيام_التوعية' CHECK (source_sheet = 'تفاصيل_أيام_التوعية'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    src_q text, src_r text, src_s text, src_t text, src_u text, src_v text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_activity_days_record ON chm_field_activity_days(record_no);

CREATE TABLE IF NOT EXISTS chm_field_awareness_events (
    chm_field_awareness_events_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'توعية_المستفيدين' CHECK (source_sheet = 'توعية_المستفيدين'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    src_q text, src_r text, src_s text, src_t text, src_u text, src_v text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_awareness_events_record ON chm_field_awareness_events(record_no);

CREATE TABLE IF NOT EXISTS chm_field_poster_events (
    chm_field_poster_events_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تعليق_الملصقات' CHECK (source_sheet = 'تعليق_الملصقات'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    src_q text, src_r text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_poster_events_record ON chm_field_poster_events(record_no);

CREATE TABLE IF NOT EXISTS chm_field_brochure_events (
    chm_field_brochure_events_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تسليم_البرشورات' CHECK (source_sheet = 'تسليم_البرشورات'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    src_q text, src_r text, src_s text, src_t text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_brochure_events_record ON chm_field_brochure_events(record_no);

CREATE TABLE IF NOT EXISTS chm_field_minutes_handover (
    chm_field_minutes_handover_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تسليم_دفتر_المحاضر' CHECK (source_sheet = 'تسليم_دفتر_المحاضر'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_minutes_handover_record ON chm_field_minutes_handover(record_no);

CREATE TABLE IF NOT EXISTS chm_field_box_installations (
    chm_field_box_installations_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تعليق_صندوق_الشكاوى' CHECK (source_sheet = 'تعليق_صندوق_الشكاوى'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text, src_n text, src_o text, src_p text,
    src_q text, src_r text, src_s text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_box_installations_record ON chm_field_box_installations(record_no);

CREATE TABLE IF NOT EXISTS chm_field_board_installations (
    chm_field_board_installations_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_no bigint NOT NULL REFERENCES chm_field_activities(record_no) ON DELETE RESTRICT,
    source_sheet text NOT NULL DEFAULT 'تعليق_لوحات_الشكاوى' CHECK (source_sheet = 'تعليق_لوحات_الشكاوى'),
    src_a text, src_b text, src_c text, src_d text, src_e text, src_f text, src_g text, src_h text,
    src_i text, src_j text, src_k text, src_l text, src_m text,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_chm_field_board_installations_record ON chm_field_board_installations(record_no);

-- The 66-column 'الإدارة_الميدانية' sheet is treated as the parent activity header.
-- Existing chm_field_activities has activity_no PK, record_no UNIQUE, project_number FK,
-- but only a small subset of explicit fields plus source_sheet and payload JSONB.
-- Do not use payload as the permanent substitute for reportable, constrained fields.
-- src_* columns are a compatibility staging layer, not the final semantic SQL dictionary.
-- Replace them with approved typed names/types after reviewing actual source values.
COMMIT;