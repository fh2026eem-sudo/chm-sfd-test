# 11S75 — Neon schema initialization and Vercel preview connection

**Scope:** isolated test resources created under the current account. No production changes.

## Neon project
- Project: `CHM-SFD-V11-TEST`
- Project ID: `nameless-bonus-09841409`
- Organization: `org-red-hall-37825425`
- Branch: `v11-test` / `br-patient-pine-av0668yp`
- Database: `chm_sfd`
- PostgreSQL: 17

## Applied migration
Applied the existing repository file `database/migrations/001_initial_schema.sql` as one transaction to the new test branch. Source blob: `d7b1a750b9e24893f2b144edb2e81616afc7cf12`.

Verification after apply:
- 9 public base tables.
- 3 public views.
- 10 seeded branch rows.
- 0 project records.
- 0 field activity records.
- Neon Auth remains a separate schema with 9 tables.

No Excel data, dump archive, complaint records, or credentials were imported. Migrations `002_request_ledger.sql`, proposals `007`, `008`, and the proposed RBAC design were not applied.

## Preview-only DB role and Vercel secret
Created PostgreSQL role `chm_sfd_preview_ro` with Neon `read_only` access scoped to database `chm_sfd` and schema `public`.

Verified using that role:
- CONNECT: true
- public schema USAGE: true
- SELECT on `public.chm_projects`: true
- INSERT on `public.chm_projects`: false
- `SELECT 1`: success

Stored `CHM_DATABASE_URL` as a Vercel sensitive/secret environment variable for **Preview only** on project `chm-sfd-v11-test` (project ID `prj_RBIAiPhEWssbEkmQxfmrpRTucYMJ`). It is not configured for Production or Development. The secret value is not recorded here.

## Vercel and GitHub connection status
Vercel project `chm-sfd-v11-test` remains a standalone project under team `team_rXAo4kEqs2uszrSPxpgGCWaR`. It has no deployment and no domains yet.

Vercel GitHub namespace discovery returned an empty list for provider GitHub. Therefore the Vercel Git integration currently cannot see `fh2026eem-sudo/chm-sfd-test`; no repository link or deployment was created. The project must not be deployed from a scaffold or unrelated repository.

## Authentication
Neon Auth Better Auth remains enabled on the test branch:
- email/password enabled
- public sign-up disabled
- email verification required using OTP
- trusted origins still empty pending a verified preview hostname
- admin user `fh2026eem@gmail.com` exists but email is not verified and no password has been set
- no operational CHM-SFD role has been assigned

## Remaining work
1. Restore Vercel's GitHub App access to the `fh2026eem-sudo` namespace, then link the repository and explicitly configure the test branch as Preview.
2. Deploy only after confirming source and branch mapping.
3. Add the verified Preview hostname to Neon Auth trusted origins.
4. Finish field-by-field mapping of all 33 workbook sheets / 773 headers; the current SQL schema is only a foundation and does not cover the workbook completely.
5. Review and separately approve durable request ledger and RBAC proposals before applying them.
6. Import reference data only after the source workbook and dump archives are available and reconciled.

**Safety:** no Production environment variable, deployment, or data import was created.