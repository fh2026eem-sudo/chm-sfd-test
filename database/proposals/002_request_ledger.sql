-- PROPOSAL ONLY — NOT EXECUTED ON NEON.
-- PostgreSQL implementation of the durable request ledger used by CHM-SFD V11.2.
-- Apply only after schema review and an approved migration plan.

CREATE TABLE IF NOT EXISTS public.chm_request_ledger (
  request_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  actor_subject TEXT NOT NULL,
  request_type TEXT NOT NULL
    CHECK (request_type IN ('FIELD_ACTIVITY','BOX_MINUTES','ATTACHMENT_UPLOAD')),
  client_request_id TEXT NOT NULL
    CHECK (client_request_id ~ '^[A-Za-z0-9_-]{12,80}$'),
  payload_sha256 CHAR(64) NOT NULL
    CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
  request_status TEXT NOT NULL DEFAULT 'PENDING'
    CHECK (request_status IN ('PENDING','COMMITTED','NEEDS_REVIEW')),
  target_entity_type TEXT,
  target_entity_id TEXT,
  result_json JSONB,
  failure_code TEXT,
  failure_message TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  committed_at TIMESTAMPTZ,
  reviewed_at TIMESTAMPTZ,
  reviewed_by TEXT,
  UNIQUE (actor_subject, request_type, client_request_id),
  CHECK (
    (request_status = 'COMMITTED' AND committed_at IS NOT NULL AND result_json IS NOT NULL)
    OR request_status <> 'COMMITTED'
  ),
  CHECK (
    request_status <> 'NEEDS_REVIEW'
    OR NULLIF(btrim(failure_message), '') IS NOT NULL
  )
);

CREATE INDEX IF NOT EXISTS chm_request_ledger_status_created_idx
  ON public.chm_request_ledger (request_status, created_at);

CREATE INDEX IF NOT EXISTS chm_request_ledger_target_idx
  ON public.chm_request_ledger (target_entity_type, target_entity_id)
  WHERE target_entity_id IS NOT NULL;

COMMENT ON TABLE public.chm_request_ledger IS
  'Durable idempotency ledger. Proposal only; not yet applied to any Neon branch.';
