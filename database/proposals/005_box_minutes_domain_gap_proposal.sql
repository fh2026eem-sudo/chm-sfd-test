-- CHM-SFD V11.2 — 11S59 Box & Opening-Minutes gap proposal
-- TARGET: review only. NOT APPLIED to Neon.
-- Reviewed branch: CHM-SFD-TEST / chm-sfd-test-dev.
-- Source workbook: CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر.xlsx
-- Source fields: 30 (صناديق_الشكاوى_الميدانية), 54 (محاضر_فتح_صناديق_الشكاوى),
--                19 (تعليق_صندوق_الشكاوى).
-- No operational rows are included in this proposal.

/* CONFIRMED EXISTING MODEL (read-only inspection)
   public.chm_complaint_boxes: 25 columns; box_no PK; project_number FK;
     source_activity_no FK; box_count_in_project; installed_at; location fields;
     status; not_installed_reason; photos_attachment_group; notes; created_by.
   public.chm_box_opening_minutes: 33 columns; activity_no PK; minute_no UNIQUE;
     FK (box_no, project_number) -> chm_complaint_boxes; document counts;
     six operation categories; delay fields; primary_attachment_id FK.
   public.chm_attachments: 12 columns; attachment metadata + storage object key.
*/

/* GAP A — additive, nullable source identifiers and missing minute descriptors.
   These are proposals only. Review data type and semantics before applying.
*/
-- ALTER TABLE public.chm_complaint_boxes
--   ADD COLUMN source_record_no text;
-- ALTER TABLE public.chm_box_opening_minutes
--   ADD COLUMN source_record_no text,
--   ADD COLUMN installation_status text,
--   ADD COLUMN box_type text,
--   ADD COLUMN created_at timestamptz;

/* GAP B — one-to-many attachments for boxes and minutes.
   Existing primary_attachment_id remains for backward compatibility.
   Role examples must be finalized: box_installation_photo, minute_scan,
   opening_photo, contents_photo, supporting_document.
*/
-- CREATE TABLE public.chm_box_entity_attachments (
--   box_attachment_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
--   entity_type text NOT NULL CHECK (entity_type IN ('complaint_box','opening_minute')),
--   box_no bigint NULL REFERENCES public.chm_complaint_boxes(box_no) ON DELETE RESTRICT,
--   minute_no bigint NULL REFERENCES public.chm_box_opening_minutes(minute_no) ON DELETE RESTRICT,
--   attachment_id uuid NOT NULL REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
--   attachment_role text NOT NULL,
--   display_order integer NOT NULL DEFAULT 1 CHECK (display_order > 0),
--   created_at timestamptz NOT NULL DEFAULT now(),
--   CHECK (
--     (entity_type = 'complaint_box' AND box_no IS NOT NULL AND minute_no IS NULL)
--     OR
--     (entity_type = 'opening_minute' AND minute_no IS NOT NULL AND box_no IS NULL)
--   )
-- );
-- CREATE UNIQUE INDEX chm_box_entity_attachment_box_uk
--   ON public.chm_box_entity_attachments(box_no, attachment_id)
--   WHERE entity_type = 'complaint_box';
-- CREATE UNIQUE INDEX chm_box_entity_attachment_minute_uk
--   ON public.chm_box_entity_attachments(minute_no, attachment_id)
--   WHERE entity_type = 'opening_minute';
-- CREATE INDEX chm_box_entity_attachments_box_idx
--   ON public.chm_box_entity_attachments(box_no) WHERE box_no IS NOT NULL;
-- CREATE INDEX chm_box_entity_attachments_minute_idx
--   ON public.chm_box_entity_attachments(minute_no) WHERE minute_no IS NOT NULL;

/* GAP C — critical semantic review required before changing checks.
   Current database checks:
     total_documents = accepted_documents + rejected_documents
     accepted_documents = complaints_count + reports_count + requests_count
                          + suggestions_count + inquiries_count + appreciations_count
   The source workbook separately labels documents (total/accepted/rejected) and
   operation categories (complaints/reports/requests/suggestions/inquiries/appreciations).
   The user's specification says the sum of operation categories must equal the
   total operations count, but the 54-column sheet has no explicit field named
   'إجمالي العمليات'. Do NOT assume that total_documents or accepted_documents
   is that value. Resolve this semantic distinction before migration.
*/

/* GAP D — business rules to confirm before CHECK constraints:
   1. Does a box number have global uniqueness, or uniqueness per branch/project?
      Current schema has global PK on box_no.
   2. Confirm the allowed values for box_status and installation_status.
   3. Require not_installed_reason when installation_status says not installed.
   4. Require rejection_reason when rejected_documents > 0.
   5. Define delay_status vocabulary or calculate it from dates.
   6. Decide whether 'تاريخ آخر فتح للصندوق' means previous_opening_date or latest opening.
   7. Decide whether 'صور تعليق الصندوق' in minutes refers to box-installation
      photos or minute/opening photos; do not cross-link blindly.
   8. Define how to calculate delay days, inclusive/exclusive calendar days,
      timezone, and whether entered dates may be corrected.
   9. Verify activity_no and source_activity_no are numeric identifiers before
      retaining BIGINT; otherwise use TEXT and a migration mapping.
   10. Enforce branch authorization in API/RLS; do not trust a client-supplied branch.
*/

/* READ-ONLY VALIDATION QUERIES — safe to run after approval for diagnostics.
SELECT count(*) FROM public.chm_complaint_boxes;
SELECT count(*) FROM public.chm_box_opening_minutes;
SELECT count(*) FROM public.chm_attachments;
*/
