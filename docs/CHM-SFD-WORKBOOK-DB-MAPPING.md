# CHM-SFD V11.2 — Workbook / Database Gap Assessment

Date: 2026-12-18  
Scope: TEST branch only. This document is an assessment; it does not alter database data or grant write privileges.

## Executive findings

- The approved workbook `CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر.xlsx` contains **33 worksheets**. Its `اقرأني` sheet still says the workbook contains 22 sheets; that instruction is stale and should be corrected in a later workbook revision.
- The TEST database currently has **12 application tables** in `public` plus 4 views. These tables are not a complete relational representation of the 33 worksheets.
- Reference tables exist for projects, locations, and complaint categories. Some field activity, complaint-box, opening-minute, attachment, audit, and user-profile foundations also exist.
- There is no dedicated operational table for the main complaint/operation register, response parties, referral history, follow-up log, inventory movements/requests, or several field-management sub-registers.
- The current application database connection role is read-only. Do not run import or enable create/update/delete workflows until role permissions, schema mapping, and an explicit staging write plan have been reviewed.
- No production Google Sheets / Apps Script resources or data are changed by this assessment.

## Worksheet inventory and current database fit

| Workbook worksheet | Current database mapping | Assessment |
|---|---|---|
| اقرأني | Documentation only | Stale count says 22; actual workbook has 33 sheets. |
| مرجع_المشاريع | `chm_projects` | Partial mapping; source workbook has many additional project attributes. Preserve unmapped source fields in a documented payload until normalized. |
| مرجع_التصنيفات | `chm_reference_categories` | Direct structural match for three category levels. |
| مرجع_المواقع | `chm_reference_locations` | Direct structural match for governorate, district, subdistrict, village/neighborhood. |
| العمليات | None | Critical missing operational register. Must be designed before Operations can be implemented. |
| المعنيون_بالرد | None | Missing response-party / assignee relation. |
| سجل_الإحالات | None | Missing append-only referral history; each referral must remain a separate record. |
| سجل_المتابعة | None | Missing operation activity/history log. |
| التحليل_والإجراءات | None | Missing corrective-action analysis and workflow table. |
| الإدارة_الميدانية | `chm_field_activities` | Partial; current table has a small set of typed columns plus JSON payload. Needs full field mapping and child relations. |
| أعضاء_اللجنة_الحاضرون | None | Missing attendance detail table. |
| أعضاء_اللجنة_الغائبون | None | Missing absence detail table; reason and attendance status must remain distinct. |
| تفاصيل_أيام_التوعية | Partial candidate: `chm_field_activities` payload | No dedicated day/session table; multiple days per activity require child records. |
| فريق_المشروع_الحاضرون | None | Missing team attendance detail table. |
| فريق_المشروع_الغائبون | None | Missing team absence detail table. |
| توعية_المستفيدين | Partial candidate: `chm_field_activities` payload | No dedicated beneficiary-awareness detail table. |
| تعليق_الملصقات | Partial candidate: `chm_field_activities` payload | No dedicated materials/quantity tracking table. |
| تسليم_البرشورات | Partial candidate: `chm_field_activities` payload | No dedicated distribution and return tracking table. |
| تسليم_دفتر_المحاضر | None | Missing handover record and recipient details. |
| تعليق_صندوق_الشكاوى | `chm_complaint_boxes` / `chm_field_activities` | Partial; distinguish installation event from the continuing box record. |
| تعليق_لوحات_الشكاوى | None | Missing signage installation register. |
| صناديق_الشكاوى_الميدانية | `chm_complaint_boxes` | Partial; typed fields exist, but all workbook fields and history need reconciliation. |
| محاضر_فتح_صناديق_الشكاوى | `chm_box_opening_minutes` | Partial; typed counts and dates exist, but workbook has additional fields and attachments. Validate business rules and key semantics. |
| المخزون | None | Missing stock movement ledger. |
| طلبات_المخزون | None | Missing inventory request and approval workflow. |
| المتابعة_والتقييم | None | Missing dedicated monitoring/evaluation visits and follow-up workflow. |
| المستخدمون | `neon_auth.user` + `chm_user_profiles` | Different security model; do not import workbook password hashes. Use Neon Auth identities and one branch per CHM profile. |
| إعدادات_النظام | None | Missing key/value configuration table and controlled settings API. |
| سجل_التدقيق | `chm_audit_events` | Partial; current audit schema is generic and does not yet map every workbook context field. |
| سجل_الرسائل_النصية | None | Missing outbound message log and provider delivery state. |
| سجل_المرفقات | `chm_attachments` | Partial; current storage model uses provider/object key, while workbook has Google Drive IDs/URLs and domain-specific links. |
| سجل_استيراد_البيانات | `chm_reference_import_batches` + `chm_reference_import_runs` | Partial; existing constraints currently cover only projects, locations, and categories. |
| سجل_تكامل_MIS | None | Missing integration run/cursor/error tracking. |

## Database tables observed

The 12 current `public` tables are:

- `chm_projects`
- `chm_reference_locations`
- `chm_reference_categories`
- `chm_field_activities`
- `chm_complaint_boxes`
- `chm_box_opening_minutes`
- `chm_attachments`
- `chm_audit_events`
- `chm_branches`
- `chm_user_profiles`
- `chm_reference_import_batches`
- `chm_reference_import_runs`

Observed views: `v_chm_box_alerts`, `v_chm_box_dashboard`, `v_chm_minutes_history`, `v_chm_reference_readiness`.

## Safe implementation sequence

1. Confirm authentication behavior using a genuinely cookie-free browser context. The server page guard and Next.js 16 `proxy.ts` both check Neon Auth; a dashboard shown in a private window can still mean that the private browsing session already has an active cookie. Do not infer unauthenticated access solely from that observation.
2. Finalize canonical project, location, and category field mapping. Project number must remain the stable business key; do not replace project metadata with partial CSV rows.
3. Design the Operations domain first: operation master, respondent/contact data, response parties, append-only referrals, attachments, and operation history. Preserve operation type, priority, duplicate/master-operation linkage, due date, and review/return states.
4. Design Field Management as a parent activity plus separate child tables for day sessions, committee attendance/absence, project-team attendance/absence, beneficiary awareness, printed materials, signage, box installation, and handover.
5. Reconcile complaint-box and opening-minute constraints with the workbook's complete fields, including one-to-many minutes per box and one-to-many attachments.
6. Add monitoring/evaluation, corrective actions, inventory, SMS, MIS integration, and settings only after their field mappings and permission matrices are approved.
7. Keep audit events append-only and enforce branch scoping in every API query and mutation.
8. Add non-destructive migrations to the TEST branch only after the table designs are reviewed. Keep the app role read-only until explicit approval for the minimum required write grants.
9. Test every workflow for create/read/update, validation, branch isolation, permission denial, audit trail, attachment lifecycle, and rollback before calling a module operational.

## Current release status

The ten module pages remain informational / under construction. The existence of a database foundation or a navigation entry does not mean the module is operational. Reference import remains blocked safely while the app database role is read-only.
