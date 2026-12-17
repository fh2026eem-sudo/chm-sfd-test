# 11S83 — Readiness baseline and account-scope foundation

## Target isolation
All changes in this record target only Neon project `nameless-bonus-09841409`, branch `br-patient-pine-av0668yp` (`v11-test`), and Git branch `11S57-request-status-preview`. No production/main changes.

## Actual starting state
- Existing tables: projects, reference locations/categories, branches, field activities, complaint boxes, opening minutes, attachments, audit events.
- Existing row counts before reference import: projects 0, locations 0, categories 0, field activities 0, complaint boxes 0, opening minutes 0, audit events 0.
- Branch registry: 10 active rows already exist. It includes Sana'a, Amran, Hajjah, Hodeidah, Ibb and Dhamar, as well as Taiz, Aden, Hadramout and Ma'rib. Do not delete the other four without an explicit decision.
- Existing constraints already enforce the complaint-box minute count invariants: total documents = accepted + rejected; accepted = sum of the six operation categories; attachment required; delay reasons required when delay days are positive.

## Workbook inspected
Library workbook `CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر.xlsx`, 33 worksheets:
- `مرجع_المشاريع`: 491 data rows, 111 columns.
- `مرجع_المواقع`: 17,014 data rows, 4 columns.
- `مرجع_التصنيفات`: 159 data rows, 3 columns.
- `العمليات`: 78 columns, header only.
- `الإدارة_الميدانية`: 66 columns, header only.
- `صناديق_الشكاوى_الميدانية`: 30 columns, header only.
- `محاضر_فتح_صناديق_الشكاوى`: 54 columns, 2 data rows (requires review before import).
- `المتابعة_والتقييم`: 37 columns, header only.
- `المخزون`, `طلبات_المخزون`: 15 columns each.
- `التحليل_والإجراءات`: 34 columns, 33 data rows.

## Database changes applied
1. Added nullable `source_payload jsonb` to `public.chm_projects` so all 111 source fields can be retained when reference projects are imported, without losing fields that are not yet first-class columns.
2. Added `public.chm_user_profiles` with a unique Neon Auth UUID, one optional branch foreign key, role key, account status, permissions JSON, and timestamps. An account can become active only when both a branch and role are assigned.
3. Added a branch/role lookup index.
4. Added `public.v_chm_reference_readiness` to report reference counts and account readiness.
5. Created a pending profile for `fh2026eem@gmail.com`; it has no branch, no role, empty permissions and `pending_assignment`. No operational privileges were granted.

## Application changes committed
- `app/api/readiness/route.ts`: authenticated, no-store readiness endpoint. Returns aggregate counts and only the signed-in user's own profile; unauthenticated calls receive 401.
- `app/page.tsx`: dashboard reads actual test database counts and displays whether the signed-in user's branch/role assignment is pending.
- `db/migrations/11S83_user_profiles_and_reference_readiness.sql`: additive migration matching the applied test-branch DDL.

## Deployment
Vercel project `chm-sfd-v11-test`, Git branch `11S57-request-status-preview`.
Latest dashboard commit: `106b5b3f0a794f318e343335d0feb2f69985dd8c`.
At the time of writing, the latest deployment is still BUILDING; do not describe the dashboard refresh as live until Vercel reports READY and the protected page is tested in the user's authenticated browser.

## Remaining blockers before operational enablement
1. Import the three reference sheets (projects, locations, categories) using a controlled, repeatable, idempotent importer with row counts and error report.
2. Reconcile the 33 worksheet headers against relational tables and preserve source fields, including the two opening-minute rows and the 33 analysis/action rows, after review.
3. Implement branch-scoped roles and permissions. User profile remains pending until the user confirms the account's operational branch and role.
4. Implement protected APIs and CRUD workflows for operations, field activities, boxes/minutes, monitoring/evaluation, inventory, corrective actions, attachments, reports and audit.
5. Run acceptance tests; do not lift the module readiness gate before all required tests pass.

## Safety
No real complaint/beneficiary data was imported. No passwords, auth secrets, or access tokens were read or changed. No production branch or production Vercel deployment was modified.
