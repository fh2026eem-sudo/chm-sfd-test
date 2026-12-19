-- 11S84 — auditable reference-data import ledger.
-- Applied only to Neon test branch br-patient-pine-av0668yp.
CREATE TABLE IF NOT EXISTS public.chm_reference_import_runs (
  import_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_file_name text NOT NULL,
  source_file_sha256 text NOT NULL,
  sheet_key text NOT NULL CHECK (sheet_key IN ('projects','locations','categories')),
  started_by uuid NOT NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  status text NOT NULL CHECK (status IN ('previewed','completed','failed','rolled_back')),
  rows_read integer NOT NULL DEFAULT 0 CHECK (rows_read >= 0),
  rows_inserted integer NOT NULL DEFAULT 0 CHECK (rows_inserted >= 0),
  rows_updated integer NOT NULL DEFAULT 0 CHECK (rows_updated >= 0),
  rows_skipped integer NOT NULL DEFAULT 0 CHECK (rows_skipped >= 0),
  error_count integer NOT NULL DEFAULT 0 CHECK (error_count >= 0),
  error_summary jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz NULL
);
CREATE INDEX IF NOT EXISTS chm_reference_import_runs_recent_idx
  ON public.chm_reference_import_runs(created_at DESC);
CREATE INDEX IF NOT EXISTS chm_reference_import_runs_sheet_status_idx
  ON public.chm_reference_import_runs(sheet_key,status,created_at DESC);
