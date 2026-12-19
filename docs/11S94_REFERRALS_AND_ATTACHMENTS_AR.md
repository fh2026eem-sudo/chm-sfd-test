# CHM-SFD V11.2 — Referral and attachment foundation

Target: isolated Neon TEST branch `br-patient-pine-av0668yp` and Vercel Preview branch `11S58-operations-foundation`.

## Added
- `chm_operation_referrals`: independent referral records linked to an operation and branch; stores referred party, responder, reason, due date, response text, and timestamps.
- `chm_operation_attachments`: metadata-only attachment records. Actual file upload/storage is intentionally not enabled until a secure storage provider and authorization flow are completed.
- `GET/POST /api/operations/[operationId]/referrals`: list and create referrals with branch-scope enforcement.
- `PATCH /api/operations/[operationId]/referrals/[referralId]`: record an incoming response and append an operation event.

## Least-privilege check
- Operations app role: SELECT/INSERT/UPDATE on referrals; SELECT/INSERT on attachment metadata.
- DELETE/TRUNCATE/REFERENCES/TRIGGER revoked from both new tables.
- DELETE remains denied on operations and operation events.

## Not yet complete
- UI for referrals and responses is still pending.
- No attachments can be uploaded yet; metadata table is only a foundation.
- No operational test records were inserted.
- Full status transition policy, review/approval/return/closure, file storage, and cross-branch automated tests remain pending.

Do not apply these changes to production without a separate migration review and approval.