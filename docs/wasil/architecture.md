# Wasil — Hybrid architecture and PostgreSQL design

## Current boundary
- This repository branch is an isolated development/test workspace.
- The Node test gateway uses synthetic reference data and local JSON persistence for contract tests.
- The PostgreSQL schema in `database/001_wasil_core.sql` is a design artifact only; it has not been applied to Neon.
- No production CHM-SFD connection, MIS synchronization, or official record transfer is enabled.

## Hybrid target
1. Android/iOS Arabic RTL client: beneficiary flow and separately authenticated project-team flow.
2. Wasil API gateway: authentication, validation, attachment orchestration, rate limiting, idempotency, review workflow, audit, and integration adapters.
3. PostgreSQL (Neon test branch to be designated): authoritative Wasil operational data and synchronized reference snapshots.
4. Private object storage: attachment bytes; PostgreSQL stores metadata, hash, scan state, and object key.
5. CHM-SFD/MIS adapters: isolated interfaces for reference synchronization and approved outbound transfer. No direct database coupling from mobile clients.

## Reference synchronization
- Import locations and active projects from the approved CHM-SFD/MIS source.
- Keep source identifiers and source update timestamps.
- Project lookup requires district, subdistrict, and village; return only matching active projects.
- Hide completed projects from new beneficiary selection and revoke project-team access when project status becomes completed.
- Keep a submitted project-name snapshot even if the reference record later changes.
- Track each synchronization run, counts, cursor, and errors.

## Beneficiary operation flow
- Supported types: complaint, report, request, inquiry, suggestion, compliment.
- Sign-in/contact may use phone or email; account creation is not a prerequisite for using the app.
- Anonymous submission is allowed only for reports, subject to the central policy; never store identity fields for anonymous submissions.
- Require location, project name, subject, summary, and at least one verified attachment according to the approved form rules.
- Project number is optional; typed project name is required.
- Do not expose the entire project catalog; filter by the selected geographic hierarchy.
- All external submissions enter the staging queue as received. They do not become official CHM-SFD records automatically.

## Review workflow in CHM-SFD
- Branch data-entry staff or complaints officer reviews and may edit the incoming record.
- Allowed outcomes: return for completion (reason required), reject (reason required), or approve for transfer.
- Approval and transfer are separate actions. Transfer requires explicit authorization, mapping validation, idempotency, and an auditable result.
- Classifying, assigning, closing, and final case management remain within CHM-SFD permissions.

## Project-team flow
- Separate app area for field management, awareness reports, box-opening minutes, monitoring/evaluation, and awareness-material requests.
- Access grants are project-scoped and time-bounded by branch complaints officer.
- Completed project status disables team access automatically.
- Team users may still submit as beneficiaries through the public flow.

## Security and operational controls before real deployment
- Replace test bearer token with managed identity, MFA for staff, scoped roles, and short-lived sessions.
- Encrypt transport and storage; keep secrets in managed secret storage.
- Validate file signatures and content, scan for malware, quarantine suspicious files, and use private object storage with expiring URLs.
- Add retention/deletion rules, backups, restore tests, rate limits, monitoring, and alerting.
- Enforce row-level or service-layer authorization; never trust client-supplied project or role identifiers.
- Use an outbox/retry strategy for integration calls and retain correlation IDs.
- Add compatibility/versioning policy for mobile clients and APIs.

## Deployment gates
1. Approve and provision a dedicated Wasil test Neon project/branch (do not reuse CHM-SFD-V11-TEST by assumption).
2. Apply the schema to that test branch and test migrations.
3. Implement API persistence and attachment object storage.
4. Integrate the mobile UI and staff review console.
5. Test reference synchronization with sanitized test exports.
6. Test transfer adapter against a CHM-SFD sandbox only.
7. Formal security, user acceptance, and integration sign-off.
8. Production integration only after explicit approval.
