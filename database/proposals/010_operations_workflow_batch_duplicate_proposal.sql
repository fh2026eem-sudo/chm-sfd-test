-- CHM-SFD V11.2 / Proposal 010 — Operations workflow, duplicate linkage and batch intake
-- PROPOSAL ONLY. Depends on database/proposals/003_operations_domain_proposal.sql.
-- NOT a migration. Do not apply until workbook mapping, RBAC and policy decisions are approved.
-- No operational data is inserted by this proposal.

BEGIN;

-- A batch is a grouping envelope only. Each operation remains an independent record.
CREATE TABLE IF NOT EXISTS public.chm_operation_batches (
  batch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_number TEXT NOT NULL UNIQUE,
  branch_name TEXT NOT NULL REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
  created_by_auth_user_id UUID NOT NULL,
  batch_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (batch_status IN ('draft','submitted_for_review','partially_approved','approved','returned_for_correction','cancelled')),
  shared_data_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  operation_count INTEGER NOT NULL DEFAULT 0 CHECK (operation_count >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  submitted_at TIMESTAMPTZ,
  approved_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Additive fields to the proposed operations table (Proposal 003).
ALTER TABLE public.chm_operations
  ADD COLUMN IF NOT EXISTS operation_nature TEXT,
  ADD COLUMN IF NOT EXISTS parent_operation_id BIGINT,
  ADD COLUMN IF NOT EXISTS operation_batch_id UUID,
  ADD COLUMN IF NOT EXISTS workflow_state TEXT NOT NULL DEFAULT 'draft',
  ADD COLUMN IF NOT EXISTS submitted_by_auth_user_id UUID,
  ADD COLUMN IF NOT EXISTS submitted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS approved_by_auth_user_id UUID,
  ADD COLUMN IF NOT EXISTS approved_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS returned_by_auth_user_id UUID,
  ADD COLUMN IF NOT EXISTS returned_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS return_reason TEXT,
  ADD COLUMN IF NOT EXISTS source_branch_name TEXT;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_nature_ck') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_nature_ck
      CHECK (operation_nature IS NULL OR operation_nature IN ('جديدة','مكررة'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_parent_not_self_ck') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_parent_not_self_ck
      CHECK (parent_operation_id IS NULL OR parent_operation_id <> operation_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_duplicate_parent_ck') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_duplicate_parent_ck
      CHECK (
        (operation_nature = 'جديدة' AND parent_operation_id IS NULL)
        OR (operation_nature = 'مكررة' AND parent_operation_id IS NOT NULL)
        OR (operation_nature IS NULL AND parent_operation_id IS NULL)
      );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_workflow_state_ck') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_workflow_state_ck
      CHECK (workflow_state IN (
        'draft','submitted_for_review','returned_to_data_entry',
        'approved','returned_to_branch','in_progress','closed','cancelled'
      ));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_input_type_ck') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_input_type_ck
      CHECK (input_type IS NULL OR input_type IN ('فردي','جماعي'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_parent_fk') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_parent_fk
      FOREIGN KEY (parent_operation_id)
      REFERENCES public.chm_operations(operation_id)
      ON UPDATE RESTRICT ON DELETE RESTRICT;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chm_operations_batch_fk') THEN
    ALTER TABLE public.chm_operations
      ADD CONSTRAINT chm_operations_batch_fk
      FOREIGN KEY (operation_batch_id)
      REFERENCES public.chm_operation_batches(batch_id)
      ON UPDATE RESTRICT ON DELETE RESTRICT;
  END IF;
END $$;

-- Batch membership guarantees each operation belongs to at most one batch.
CREATE TABLE IF NOT EXISTS public.chm_operation_batch_items (
  batch_id UUID NOT NULL REFERENCES public.chm_operation_batches(batch_id) ON DELETE RESTRICT,
  operation_id BIGINT NOT NULL UNIQUE REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
  item_sequence INTEGER NOT NULL CHECK (item_sequence > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (batch_id, operation_id),
  UNIQUE (batch_id, item_sequence)
);

-- Explicit attachment-to-operation mapping inside a batch.
CREATE TABLE IF NOT EXISTS public.chm_operation_batch_attachments (
  batch_id UUID NOT NULL,
  operation_id BIGINT NOT NULL,
  attachment_id UUID NOT NULL REFERENCES public.chm_attachments(attachment_id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (batch_id, attachment_id),
  FOREIGN KEY (batch_id, operation_id)
    REFERENCES public.chm_operation_batch_items(batch_id, operation_id)
    ON DELETE RESTRICT
);

-- Append-only workflow timeline; application role must receive INSERT/SELECT only.
CREATE TABLE IF NOT EXISTS public.chm_operation_workflow_events (
  workflow_event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  operation_id BIGINT NOT NULL REFERENCES public.chm_operations(operation_id) ON DELETE RESTRICT,
  from_state TEXT,
  to_state TEXT NOT NULL,
  action_code TEXT NOT NULL CHECK (action_code IN (
    'created','submitted','returned_to_data_entry','resubmitted',
    'approved','returned_to_branch','started_processing','closed','cancelled'
  )),
  actor_auth_user_id UUID NOT NULL,
  actor_branch_name TEXT REFERENCES public.chm_branches(branch_name) ON UPDATE RESTRICT ON DELETE RESTRICT,
  reason TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  request_id TEXT
);
CREATE INDEX IF NOT EXISTS chm_operation_workflow_events_timeline_idx
  ON public.chm_operation_workflow_events(operation_id, occurred_at DESC);

-- Operational shortcuts. Indexes only; no permissions are implied.
CREATE INDEX IF NOT EXISTS chm_operations_workflow_branch_idx
  ON public.chm_operations(branch_name, workflow_state, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_final_reply_status_idx
  ON public.chm_operations(final_reply_status, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_funder_idx
  ON public.chm_operations(funder_snapshot, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_sector_idx
  ON public.chm_operations(main_sector_snapshot, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_created_by_idx
  ON public.chm_operations(created_by_name, added_at DESC);
CREATE INDEX IF NOT EXISTS chm_operations_duplicate_parent_idx
  ON public.chm_operations(parent_operation_id) WHERE parent_operation_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS chm_operations_batch_idx
  ON public.chm_operations(operation_batch_id) WHERE operation_batch_id IS NOT NULL;

COMMIT;

-- IMPORTANT LIMITATIONS TO RESOLVE BEFORE EXECUTION:
-- 1. Preventing multi-row duplicate-reference cycles needs a reviewed trigger/service rule.
-- 2. The 10-attachment batch cap must be enforced transactionally with a batch-row lock;
--    a simple CHECK constraint cannot safely enforce a cross-row count.
-- 3. APPROVED POLICY: repeated complaints/reports are advisory only. Do not enforce a numeric cap or reject inserts. Similarity design uses complainant identity (phone as a strong signal; name only with additional identifying evidence), topic (main/subcategory and complaint meaning, not exact text alone), and project/site as supporting signals. No fixed time window is approved; keep temporal matching configurable/deferred. The result is a potential-similarity warning, never an automatic duplicate verdict.
-- 4. created_by_auth_user_id and other UUID fields assume Neon Auth UUID identifiers;
--    verify exact identity type before applying.
-- 5. Workflow transitions must be checked server-side against the RBAC matrix.
