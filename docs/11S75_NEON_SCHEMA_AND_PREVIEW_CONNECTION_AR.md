# 11S75 — Neon schema initialization and Vercel preview connection

**Scope:** isolated test resources under the user's account. No Production changes.

## Neon project
- Project: `CHM-SFD-V11-TEST`
- Project ID: `nameless-bonus-09841409`
- Organization: `org-red-hall-37825425`
- Branch: `v11-test` / `br-patient-pine-av0668yp`
- Database: `chm_sfd`
- PostgreSQL: 17

## Applied migration
Applied `database/migrations/001_initial_schema.sql` as one transaction to the test branch. Source blob: `d7b1a750b9e24893f2b144edb2e81616afc7cf12`.

Verified database structure:
- 9 public base tables.
- 3 public views.
- 10 seeded branch rows.
- 0 project records and 0 field activity records.
- Neon Auth is in its separate schema with 9 tables.
- No Excel data, complaint records, dump archive, or credentials were imported.
- `002_request_ledger.sql`, RBAC proposals 007/008/009, and other proposed authorization migrations were not applied.

## Preview-only database role
Created PostgreSQL role `chm_sfd_preview_ro` with read-only access scoped to database `chm_sfd` and schema `public`.

Verified:
- CONNECT: true
- public schema USAGE: true
- SELECT on `public.chm_projects`: true
- INSERT on `public.chm_projects`: false
- `SELECT 1`: success

## Vercel and GitHub
- Vercel project: `chm-sfd-v11-test`
- Project ID: `prj_RBIAiPhEWssbEkmQxfmrpRTucYMJ`
- Team ID: `team_rXAo4kEqs2uszrSPxpgGCWaR`
- Linked GitHub repository: `fh2026eem-sudo/chm-sfd-test`
- Working branch: `v11.2-foundation-review`
- Latest deployment: `dpl_A9owzyotd9NQJVbMPQfXC5mCKX7w`
- Deployment state: **READY**
- Deployment target: **Preview**
- Commit: `b7ff94f8538951f857f4a3cde32018cbb8d2fb71`
- Preview alias: https://chm-sfd-v11-test-git-v112-foundation-review-fh2026eem-6781.vercel.app
- Unique deployment URL: https://chm-sfd-v11-test-49kbu5zux-fh2026eem-6781.vercel.app
- SSO deployment protection remains enabled. No public bypass link was created.

## Preview environment variables
The following variables are restricted to Preview and the branch `v11.2-foundation-review`:
- `CHM_DATABASE_URL` — sensitive secret, read-only PostgreSQL role.
- `NEON_AUTH_BASE_URL` — Neon Auth endpoint.
- `NEON_AUTH_COOKIE_SECRET` — sensitive session-cookie signing secret.

No secret values are stored in this repository. No Production or Development targets were added.

## Neon Auth
Neon Auth Better Auth is enabled on branch `v11-test`:
- email/password enabled
- public sign-up disabled
- email verification required using OTP
- shared Neon email provider configured
- trusted redirect domains now include the unique Preview URL and stable branch alias
- localhost remains allowed on the isolated test branch
- administrator account exists, but email verification and password setup are still pending
- no operational CHM-SFD application role has been assigned

The successful Vercel build confirms that the auth configuration is available at build time. It does not, by itself, prove that a user can sign in or that the live HTTP health endpoint has been exercised.

## Workbook baseline
The exact workbook `CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر.xlsx` was found in the user's Library and inspected locally:
- 33 worksheets.
- 773 non-empty header cells.
- 774 physical column positions, including one intentionally blank second column in `اقرأني`.
- The `المتابعة_والتقييم` sheet has `رقم المشروع` in column 4, `اسم المشروع` in column 5, and `نوع المشروع` in column 31. This is the actual 26-Nov workbook layout; do not apply a prior column-5 correction from a different workbook version to this file.
- The workbook remains a private source file and was not uploaded to GitHub or imported into Neon.

## Remaining work
1. Perform an authorized HTTP test of `/api/health` through the SSO-protected Preview and confirm the read-only DB response.
2. Complete field-by-field mapping of all 773 non-empty headers to PostgreSQL columns, relationships, types, validations, and API contracts.
3. Compare every source sheet with the current 9-table schema; design additive migrations only after the mapping review.
4. Finish authentication, email verification, and branch-scoped application RBAC before enabling operational access.
5. Review and separately approve the durable request ledger and RBAC proposals before applying them.
6. Import reference data only after source reconciliation, privacy review, and a tested rollback plan.

**Safety:** no Production environment variable, deployment, data import, or public sign-up was created or enabled.
