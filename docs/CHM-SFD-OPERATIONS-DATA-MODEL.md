# CHM-SFD V11.2 — Operations Module Data Model (Design Only)

Status: design reviewed against the approved workbook; NOT migrated to Neon and NOT enabled in the app.
Target: isolated TEST branch only.
Source: worksheet `العمليات` (78 columns), plus `المعنيون_بالرد`, `سجل_الإحالات`, `سجل_المتابعة`.

## 1. Existing foundation and gap

The current database has `chm_projects` with a unique `project_number`, `chm_reference_categories`, `chm_reference_locations`, `chm_branches`, `chm_user_profiles`, `chm_attachments`, and `chm_audit_events`. It has no operations master table and no dedicated referral, response-party, or operation-follow-up tables.

The current project reference table already contains the workbook's main project attributes (project officer, sectors, unit, funder, agreement/contract, implementing partner, address, community type and dates). The operations UI should select a project by its stable project number and display these details from the reference table; it should not overwrite project master data from an operation form.

## 2. Recommended relational tables

### A. `chm_operations` — one row per operation

Proposed responsibilities:
- Stable operation identifier and user-visible operation number.
- Operation type: complaint, report, request, suggestion, inquiry, appreciation.
- Duplicate handling: `is_duplicate`, `parent_operation_id` (nullable self-reference); preserve the primary operation number for a repeated case.
- Priority: `عادية` or `عاجلة`.
- Intake channel, received/created timestamps, due date, current workflow status, sensitivity.
- Submitter name, gender, role, primary phone, alternate phone/fax, email, and contact preferences.
- Branch ownership and project reference by `project_number`.
- Location reference (governorate, district, subdistrict/isolation, village/neighborhood) with source snapshot fields only where a historic value must remain stable.
- Respondent/complainee, subject, summary, additional details, minutes reference, and category IDs for the three classification levels.
- Final response channel/message, closure date, closure evaluation, development-required flag, and closing user.
- Import lineage fields: source type, source name, source record key, import batch, imported timestamp.
- Standard created/updated actor and timestamp fields.

The 78 source columns are grouped in section 3 below. Project descriptive fields (project name, officer, sectors, unit, funder, agreement, contract, partner, address, community type, project dates and stage) are project-reference attributes, not duplicated editable operation fields. The operation may store a read-only snapshot only if an explicit historical-reporting need is approved.

### B. `chm_operation_assignees` — response parties

One operation can have multiple response parties and assignments over time. Keep branch, person/role, assignment status, active flag, assignment timestamps, and the source workbook's record number. Do not keep only one mutable `المعني بالرد` value on the master row.

### C. `chm_operation_referrals` — append-only referral history

One row per referral/review cycle:
- Operation ID, referral sequence, referring user, referred branch/team/person.
- Referral reason, referral timestamp, response due date, referral status.
- Response timestamp, response text, response decision, response rationale, response attachment reference.
- Calculated response duration / delay values for display; store the due date and timestamps as source facts.
- Never overwrite prior referral rows when re-referring. `تاريخ آخر إحالة` and `عدد مرات الإحالة/المراجعة` should be derived from this history.

### D. `chm_operation_followups` — append-only activity log

One row per event/action: operation ID, action code/label, actor profile, branch, occurred_at, details, notes. This is the operational timeline and does not replace the audit log.

### E. `chm_operation_responses` — response versions

Keep internal responses and final complainant-facing responses as separate response records with type, author, status, decision, channel, message body, timestamp, and linked attachments. A final response should not erase an earlier internal response.

### F. Attachments

Reuse `chm_attachments` only after adding a safe polymorphic link table (or an explicitly reviewed typed FK design). Link each attachment to the operation/referral/response/closure entity and record its purpose. Do not store file bytes, public links, or untrusted Drive URLs in the operation master row.

## 3. Exact source column inventory — `العمليات` (78)

| # | Workbook column | Proposed ownership |
|---:|---|---|
| 1 | رقم العملية | `chm_operations.operation_no` (unique, human-readable) |
| 2 | نوع العملية | `chm_operations.operation_type` |
| 3 | منفذ الإضافة | `created_by` actor profile |
| 4 | تاريخ الاضافة | `created_at` |
| 5 | تاريخ الاستحقاق | `due_at` |
| 6 | حالة العملية | `workflow_status` |
| 7 | قناة الاستلام | `intake_channel` |
| 8 | رقم الهاتف | submitter contact |
| 9 | اسم مقدم العملية | submitter name |
| 10 | الجنس | submitter gender |
| 11 | صفة مقدم العملية | submitter role |
| 12 | رقم الجوال | submitter mobile |
| 13 | رقم أخر/الفاكس | alternate phone/fax |
| 14 | البريد الإلكتروني | submitter email |
| 15 | الفرع | branch FK / historical display |
| 16–19 | المحافظة، المديرية، العزلة، القرية/الحي | location reference + optional source snapshot |
| 20 | المشتكى ضده | respondent / subject of complaint |
| 21 | الموضوع | subject |
| 22 | ملخص العملية | summary |
| 23 | البيانات الإضافية | details |
| 24 | مرفقات العملية | attachment relation |
| 25 | درجة الحساسية | sensitivity |
| 26–28 | التصنيف الرئيسي، التصنيف الفرعي، التصنيف الفرعي الثاني | category references |
| 29 | رقم المحضر | minute reference (business identifier, not an assumed FK until validated) |
| 30 | الأولوية | priority: عادية / عاجلة |
| 31 | رقم المشروع | project FK by stable `project_number` |
| 32–47 | اسم المشروع، ضابط المشروع، القطاع الرئيسي، القطاع الفرعي، الوحدة، الممول، نوع المشروع، رقم الاتفاقية، الاتفاقية، رقم العقد، الشريك المنفذ، العنوان، طبيعة المجتمع، تاريخ البدء، تاريخ الانتهاء، مرحلة المشروع | read-only project reference from `chm_projects`; add only approved historical snapshot fields |
| 48–49 | الإحالة للمعنيين، المعني بالرد | assignment/referral relation |
| 50–54 | نص رد المعني، مرفقات رد المعني، حالة الرد، قرار الرد، ملاحظات/مبررات الرد | response version linked to referral |
| 55–63 | منفذ الإحالة، تاريخ الإحالة، تاريخ آخر إحالة، تاريخ الرد الداخلي، تاريخ الاستحقاق للرد، فترة الاستحقاق (يوم)، حالة المدة/ مدة التأخير، عدد مرات الإحالة/المراجعة، نص الرد النهائي | referral history + derived summaries / final response |
| 64–70 | قنوات الرد على الشاكي، نص رسالة الرد، تاريخ الرد النهائي، منفذ الرد النهائي، حالة الرد النهائي، مرفقات الإغلاق، التقييم النهائي | final response and closure |
| 71 | تطلب تطوير | development-required flag |
| 72–73 | تاريخ الإغلاق، منفذ الإغلاق | closure metadata |
| 74 | نوع الإدخال | entry mode (individual/bulk/import, exact allowed values to be validated) |
| 75–77 | مصدر_الاستيراد، معرف_السجل_المصدر، تاريخ_الاستيراد | import lineage |
| 78 | ملاحظات | notes |

## 4. Source child sheets and their role

- `المعنيون_بالرد`: assignment roster/history. The workbook repeats `تاريخ أخر إحالة`; treat as a calculated summary, not two independent facts. Confirm whether the two repeated columns are a workbook defect before import.
- `سجل_الإحالات`: canonical append-only referral events; the duplicate count/date fields on the master sheet are derived.
- `سجل_المتابعة`: chronological operation activity log. Keep separate from immutable security audit events.

## 5. Business rules to implement and test

1. Branch ownership is mandatory for every operation. A non-admin user can access only records in their assigned branch. A user remains assigned to one branch; multi-branch data-entry requires separate accounts, as already agreed.
2. System administrators can have cross-branch scope, but every query must still pass through the shared authorization layer.
3. Validate operation type against the six approved types. Validate priority against exactly `عادية` and `عاجلة`.
4. Duplicate operations must reference a primary operation; do not silently merge or overwrite the primary record.
5. A referral creates a new history row; it never overwrites earlier referrals or responses.
6. Due dates and timestamps are source facts. Delay days and current duration labels are derived consistently using one timezone policy.
7. Project and category references must resolve before saving. Keep project metadata read-only in the operation form.
8. Attachments require authorization, size/type validation, malware-aware storage policy, and lifecycle state; do not trust client-provided object keys.
9. Every create/update/status transition/referral/response/closure writes an audit event with actor, branch, entity, action, and before/after values. Audit history is append-only.
10. CSV/bulk intake must stage, validate, show a dry-run summary, reject duplicates/unknown project references, and require a separately approved commit action. No import is enabled now.

## 6. Authorization and API boundary

Proposed endpoints (not implemented yet):
- `GET /api/operations` — paginated/filterable list with branch scope enforced server-side.
- `POST /api/operations` — create one operation, validate references and permissions.
- `GET /api/operations/:id` — read one operation plus its timeline/referrals/responses.
- `PATCH /api/operations/:id` — update only allowed fields with optimistic concurrency.
- `POST /api/operations/:id/referrals` — append referral.
- `POST /api/operations/:id/responses` — append internal/final response.
- `POST /api/operations/:id/close` — controlled closure transition.
- `POST /api/operations/import/preview` — validation-only staging; no write to business tables.

Do not trust branch IDs, actor IDs, role names, or permission flags supplied by the browser. Resolve the signed-in user and active CHM profile on the server for every request.

## 7. Acceptance gates before migration

- Confirm exact allowed values for operation status, intake channel, gender, submitter role, sensitivity, category hierarchy, response status/decision, final response channel, evaluation, and entry mode.
- Confirm the business numbering rule for `رقم العملية`, including uniqueness and bulk-import behavior.
- Confirm the primary-operation/duplicate linkage rule.
- Review the proposed foreign keys and attachment relation.
- Add migration only to TEST after approval; keep the app DB role read-only until the minimum write grants are explicitly approved.
- Test branch isolation, role denial, validation, referrals, response history, attachments, audit events, concurrent edits, and rollback.
- No production spreadsheet, Apps Script, or live records are modified by this design document.
