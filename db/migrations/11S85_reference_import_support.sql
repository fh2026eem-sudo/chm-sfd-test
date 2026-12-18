-- 11S85 — auditable, idempotent reference-data import support.
CREATE TABLE IF NOT EXISTS public.chm_reference_import_batches (
  import_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind text NOT NULL CHECK (kind IN ('projects','locations','categories')),
  source_filename text NOT NULL,
  imported_count integer NOT NULL DEFAULT 0,
  skipped_count integer NOT NULL DEFAULT 0,
  error_count integer NOT NULL DEFAULT 0,
  initiated_by uuid NOT NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  summary jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX IF NOT EXISTS chm_reference_import_batches_created_idx
  ON public.chm_reference_import_batches(created_at DESC);
