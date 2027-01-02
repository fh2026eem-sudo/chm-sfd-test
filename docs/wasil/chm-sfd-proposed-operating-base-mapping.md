# CHM-SFD proposed operating-base mapping — TEST only

Date: 2027-01-02  
Status: mapping specification / review artifact; **not an approved database migration**.

## 1. Source decision

The proposed workbook `CHM_SFD_قالب_قاعدة_التشغيل_مقترح.xlsx` has 41 worksheets: the 33 source worksheet names plus 8 proposed extensions. Its `اقرأني` sheet explicitly says it is a blank structural template and not a migration or approved database schema.

The prior operating workbook remains the data source of record for existing operational data. Its `مرجع_المشاريع` sheet contains 490 project records and 111 columns; `مرجع_المواقع` contains 17,014 rows; `مرجع_التصنيفات` contains 158 rows. Preserve these records and source fields. Do not replace them with the empty proposed workbook.

## 2. Project reference mapping

The proposed `مرجع_المشاريع` is reduced from 111 columns to 24. This is a **projection**, not a safe one-to-one replacement.

| Proposed field | Source field / decision | Mapping status |
|---|---|---|
| رقم المشروع | رقم المشروع | direct |
| اسم المشروع بالعربي | اسم المشروع | direct candidate; confirm meaning |
| الممول | الممول | direct |
| ضابط المشروع | ضابط المشروع | direct |
| القطاع الرئيسي | القطاع الرئيسي | direct |
| القطاع الفرعي | القطاع الفرعي | direct |
| الوحدة | الوحدة | direct |
| نوع المشروع | نوع المشروع | direct |
| المحافظة | المحافظة | direct |
| المديرية | المديرية | direct |
| الفرع | الفرع | direct |
| حالة المشروع | حالة المشروع | direct |
| نوع التدخل | no confirmed equivalent | new field; do not infer |
| الاتفاقية | الاتفاقية | direct |
| تاريخ الاتفاقية | no confirmed equivalent; old workbook has multiple agreement/approval dates | manual semantic review |
| تاريخ البدء | تاريخ البدء | direct |
| تاريخ الانتهاء | تاريخ الانتهاء | direct |
| نسبة الإنجاز | no exact source field established | derived/new; define calculation first |
| القطاع | possible overlap with القطاع الرئيسي | manual semantic review |
| تاريخ استلام الموقع | تاريخ استلام الموقع | direct |
| تاريخ التوقيع | تاريخ التوقيع | direct |
| الانجاز المالي | no exact source field established | new/derived; define source |
| الانجاز المادي | no exact source field established | new/derived; define source |

All other source project columns must remain available in the preserved source dataset until an approved field-retirement decision is documented. Never silently drop them.

## 3. Eight proposed sheets — target logical entities

The eight new worksheets are proposals and should be normalized into the following logical entities only after field-level approval:

| Proposed sheet | Logical entity / relation | Existing TEST foundation |
|---|---|---|
| الاستقبال_المركزي | immutable citizen submission + reviewable intake envelope | `wasil.intake_operations`, `wasil.intake_receipt_events` |
| سجل_قرارات_الاستقبال | append-only review/decision events, linked by intake ID | `wasil.review_events` |
| فريق_المشروع | membership identity and project assignment | Better Auth user ID + `wasil.team_access_grants`; do not store passwords |
| طلبات_صلاحيات_فريق_المشروع | access request lifecycle, separate from granted access | new table required; grants table alone is not a request queue |
| سجل_التنبيهات | generated notification instances and delivery/escalation history | new table required |
| قواعد_التنبيهات | versioned approved rules with effective dates | new table required |
| استخدام_مواد_التوعية | actual use/return/remaining quantities linked to project and activity | new table required; keep distinct from stock movements and stock requests |
| قاموس_البيانات_والتحديثات | governed field dictionary and change history | versioned documentation or metadata table; approval owner required |

The existing TEST database already has the intake, receipt, attachment, review-event, transfer-log, reference-sync, project, location, and access-grant foundations. Current counts at inspection: 17,546 locations, 490 projects, and zero intake operations, attachments, or team grants. No real citizen/team test records were inserted during this inspection.

## 4. Immutable intake and central review

1. Preserve the citizen's original submitted values and source channel in the intake record (or a dedicated immutable raw-payload column/table before adding transformations).
2. Generate a receipt number and append a receipt event.
3. Store each review action as a separate event: assignment, edit, return for completion, rejection, approval, transfer.
4. Do not overwrite the original payload when staff correct or normalize fields. Store changes/diffs and actor/time in review history.
5. Only approved records can enter the future CHM-SFD TEST transfer adapter. A Wasil status of received/completed must not be treated as formal CHM-SFD approval.
6. Keep the CHM-SFD integration disabled until the receiving TEST endpoint, authentication, request contract, duplicate/idempotency behavior, and audit requirements are verified.

## 5. Duplicate header resolution

Do not use visible Arabic header text as a database column key. Assign stable machine keys (snake_case English identifiers) and retain Arabic labels as display metadata.

Known duplicate labels in the proposed workbook include:
- `المعنيون_بالرد`: `تاريخ أخر إحالة` appears twice.
- `التحليل_والإجراءات`: `ملاحظات` appears twice.
- `أعضاء_اللجنة_الحاضرون`, `أعضاء_اللجنة_الغائبون`, `فريق_المشروع_الحاضرون`, `فريق_المشروع_الغائبون`: `ملاحظات` appears twice in each.
- `تسليم_البرشورات`: `معرف النشاط` appears twice.
- `المخزون` and `طلبات_المخزون`: `ملاحظات` appears twice.

For every duplicate, inspect source position and meaning, assign separate stable keys (for example `notes_internal` and `notes_followup` only after meaning is confirmed), and document the mapping. Do not arbitrarily merge or discard duplicate columns.

## 6. Identity, access, and security gates

- Better Auth establishes identity; `team_access_grants` establishes project-scoped grants. A user identity alone does not authorize a module.
- Do not create staff grants or role-to-form mappings until the organization approves the staff list, project assignments, roles, module permissions, and validity periods.
- Mobile clients must never contain the shared server bearer token or a database connection string.
- Keep upload records in pending scan state until malware scanning and secure retrieval are implemented.
- Do not expose attachment bytes through public URLs.
- Do not send data to production or the live CHM-SFD system.

## 7. Build sequence

1. Approve the field dictionary and unresolved project-field semantics.
2. Implement append-only review history and access-request workflow in TEST.
3. Implement alert rules/instances and awareness-material usage in TEST.
4. Implement citizen short-lived authorization / abuse controls, then wire the Flutter intake form to the API.
5. Implement Better Auth team sign-in, project grants, and role-to-module authorization.
6. Implement team forms and server-side write endpoints.
7. Add attachment scanning and authenticated retrieval.
8. Build and test the CHM-SFD TEST transfer adapter after its API contract is available.
9. Run end-to-end tests against Neon TEST; then produce signed Android ARM64 and iOS distribution builds.

## 8. Explicit non-actions

This document does not execute SQL, change Neon schema or grants, create staff accounts, enable public signup, connect to production, or transfer any record. It is a safe mapping baseline for implementation and approval.
