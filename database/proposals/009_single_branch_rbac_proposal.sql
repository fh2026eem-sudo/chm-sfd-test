-- CHM-SFD V11.2 / Proposal 009 — single-branch identity and RBAC foundation
-- PROPOSAL ONLY: DO NOT APPLY TO NEON without a separate explicit approval.
-- Target reviewed branch: CHM-SFD-TEST / chm-sfd-test-dev.
-- Auth identity FK was verified against neon_auth."user".id (UUID).
-- This file creates no users, assignments, role grants, or operational data.

BEGIN;

CREATE TABLE IF NOT EXISTS public.chm_roles (
  role_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  role_code TEXT NOT NULL UNIQUE,
  role_name_ar TEXT NOT NULL,
  description TEXT,
  is_system_role BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (role_code ~ '^[A-Z][A-Z0-9_]{1,63}$')
);

CREATE TABLE IF NOT EXISTS public.chm_permissions (
  permission_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  permission_key TEXT NOT NULL UNIQUE,
  domain_code TEXT NOT NULL,
  action_code TEXT NOT NULL,
  description TEXT,
  sensitivity_level TEXT NOT NULL DEFAULT 'standard'
    CHECK (sensitivity_level IN ('standard','sensitive','critical')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (permission_key ~ '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$'),
  CHECK (domain_code <> '' AND action_code <> '')
);

CREATE TABLE IF NOT EXISTS public.chm_role_permissions (
  role_id BIGINT NOT NULL REFERENCES public.chm_roles(role_id) ON DELETE RESTRICT,
  permission_id BIGINT NOT NULL REFERENCES public.chm_permissions(permission_id) ON DELETE RESTRICT,
  granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  granted_by_user_id UUID REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE IF NOT EXISTS public.chm_user_branch_roles (
  assignment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  branch_id BIGINT NOT NULL REFERENCES public.chm_branches(branch_id) ON DELETE RESTRICT,
  role_id BIGINT NOT NULL REFERENCES public.chm_roles(role_id) ON DELETE RESTRICT,
  assignment_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (assignment_status IN ('pending','active','suspended','revoked','expired')),
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  assigned_by_user_id UUID REFERENCES neon_auth."user"(id) ON DELETE RESTRICT,
  assignment_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (assignment_status <> 'active' OR starts_at IS NOT NULL),
  CHECK (assignment_status NOT IN ('revoked','expired') OR ends_at IS NOT NULL)
);

-- Model A: a user may have no active assignment or exactly one active branch assignment.
CREATE UNIQUE INDEX IF NOT EXISTS chm_user_branch_roles_one_active_user_idx
  ON public.chm_user_branch_roles(user_id)
  WHERE assignment_status = 'active' AND ends_at IS NULL;

CREATE INDEX IF NOT EXISTS chm_user_branch_roles_branch_status_idx
  ON public.chm_user_branch_roles(branch_id, assignment_status);

CREATE INDEX IF NOT EXISTS chm_user_branch_roles_user_history_idx
  ON public.chm_user_branch_roles(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS chm_role_permissions_permission_idx
  ON public.chm_role_permissions(permission_id);

COMMIT;

-- Implementation gates after approval:
-- 1) Review and approve role/permission catalog and assignment lifecycle.
-- 2) Add server-only session -> user UUID -> active assignment -> permission resolver.
-- 3) Add API authorization to every protected handler; never trust client user/branch/role.
-- 4) Add branch ownership constraints to domain tables and cross-branch tests.
-- 5) Design RLS and least-privilege DB roles separately; do not assume this proposal enables RLS.
-- 6) Add append-only audit controls for assignment/role changes.
-- 7) Only then consider applying this migration on the test branch.
