-- 11S83 additive foundation — test branch only.
-- Applied to Neon project nameless-bonus-09841409 / branch br-patient-pine-av0668yp.
ALTER TABLE public.chm_projects ADD COLUMN IF NOT EXISTS source_payload jsonb;

CREATE TABLE IF NOT EXISTS public.chm_user_profiles (
  profile_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_user_id uuid NOT NULL UNIQUE REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  email text NOT NULL UNIQUE,
  display_name text,
  branch_id bigint NULL REFERENCES public.chm_branches(branch_id) ON DELETE RESTRICT,
  role_key text NULL CHECK (role_key IS NULL OR role_key IN (
    'system_admin','general_management','branch_complaints_officer','data_entry',
    'field_officer','monitoring_officer','inventory_officer','viewer'
  )),
  account_status text NOT NULL DEFAULT 'pending_assignment'
    CHECK (account_status IN ('pending_assignment','active','suspended')),
  permissions jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (account_status <> 'active' OR (branch_id IS NOT NULL AND role_key IS NOT NULL))
);

CREATE INDEX IF NOT EXISTS chm_user_profiles_branch_role_idx
  ON public.chm_user_profiles(branch_id, role_key)
  WHERE account_status='active';

INSERT INTO public.chm_user_profiles(auth_user_id,email,display_name,account_status,permissions)
SELECT id,email,name,'pending_assignment','{}'::jsonb
FROM neon_auth."user"
WHERE lower(email)=lower('fh2026eem@gmail.com')
ON CONFLICT (auth_user_id) DO UPDATE
SET email=EXCLUDED.email, display_name=EXCLUDED.display_name, updated_at=now();

CREATE OR REPLACE VIEW public.v_chm_reference_readiness AS
SELECT
  (SELECT count(*) FROM public.chm_projects)::int AS project_count,
  (SELECT count(*) FROM public.chm_reference_locations)::int AS location_count,
  (SELECT count(*) FROM public.chm_reference_categories)::int AS category_count,
  (SELECT count(*) FROM public.chm_branches WHERE is_active)::int AS active_branch_count,
  (SELECT count(*) FROM public.chm_user_profiles)::int AS user_profile_count,
  (SELECT count(*) FROM public.chm_user_profiles WHERE account_status='active')::int AS active_user_count;
