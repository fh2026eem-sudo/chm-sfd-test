-- 11S84 — General Management branch for the isolated V11 test branch.
-- Additive and idempotent. Apply only to Neon test branch br-patient-pine-av0668yp.
INSERT INTO public.chm_branches (branch_name, is_active)
SELECT 'الإدارة العامة', true
WHERE NOT EXISTS (
  SELECT 1 FROM public.chm_branches WHERE branch_name = 'الإدارة العامة'
);
