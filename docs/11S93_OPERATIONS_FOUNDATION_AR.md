# CHM-SFD V11.2 — 11S93 Operations Foundation

Date: 2026-12-20
Repository branch: `11S58-operations-foundation`
Target: isolated Vercel preview + Neon TEST branch `br-patient-pine-av0668yp`

## Implemented in this phase

- Added the additive SQL migration `db/migrations/11S93_operations_foundation.sql`.
- Created `chm_operations` and `chm_operation_events` on the Neon TEST branch only.
- Retained the original workbook fields in `source_payload` JSONB. The approved source sheet contains 78 columns; this phase does not claim that the initial UI exposes all 78.
- Added a branch-aware GET/POST API at `/api/operations`.
- Added a first operations workspace for creating and listing records.
- Added a dedicated Postgres role `chm_sfd_operations_app`; verified it can SELECT/INSERT only on the operations and event tables, can SELECT required reference/profile tables, and cannot INSERT into complaint-box tables or DELETE operation records.
- Added branch-specific Preview environment settings for the isolated test deployment. No Production environment variable was changed.

## Safety and current limits

- No operation records were seeded; both new tables remain empty.
- The initial UI only collects type, priority, project number, intake channel, complainant name/phone, subject, and summary.
- Review, return, approval, referral, internal response, final response, closure, attachments, and full 78-field editing are not implemented in this phase.
- Branch isolation is enforced in the API query and insert path; permission and cross-branch tests remain required.
- No production deployment, production database change, or Google Sheets/Drive change was made.

## Required verification before accepting this phase

1. Vercel Preview build and TypeScript checks.
2. Authenticated smoke tests for list and create.
3. Cross-branch denial tests for a non-global user.
4. Required-field and invalid-enum tests.
5. Verify that one create writes exactly one operation row and one immutable event row.
6. Verify that the source payload preserves all submitted Arabic keys and values.
