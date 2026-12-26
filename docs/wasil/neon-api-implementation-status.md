# Wasil TEST API implementation status

Updated: 2026-12-26

## Completed in the development branch

- Added a separate Node.js API service in `wasil_api/`; it does not alter the CHM-SFD application or production.
- Added PostgreSQL access through the `pg` driver and environment-only configuration.
- Implemented authenticated endpoints for the six operation types, hierarchical location lists, district-level project candidates, attachment uploads, and operation intake.
- Enforced the report-only anonymous rule, required submitter contact/role for non-anonymous submissions, location parent-chain validation, project-number/district validation when a project number is supplied, attachment type/signature and 10 MiB size checks, and idempotency handling.
- Added exact browser-origin allowlisting. Requests without an Origin header can be used by native test clients.
- Added a database-backed pending attachment table. Bytes remain in the TEST database and metadata is marked `pending`; no malware scanner or public download endpoint is connected.
- Applied migration `003_wasil_api_pending_attachments.sql` to Neon TEST branch `wasil-test`.
- Added Node.js unit tests and a dedicated GitHub Actions workflow.

## Verified database facts

- Locations: 17,546 (10 governorates, 135 districts, 398 subdistricts, 17,003 villages).
- Projects: 490.
- Projects with matched district: 161.
- Projects with matched subdistrict/village: 0.
- Pending uploaded attachments: 0 at last check.

The project endpoint therefore returns district-level candidates and reports `exactLocationMatch`; it does not claim a village-level project assignment.

## CI

- Workflow: `Wasil API CI`
- Run: `52005344474`
- Result: success (npm install, unit tests, Node syntax check).

## Not yet completed

- API service is committed but not deployed. No Vercel project or public endpoint was created.
- The API has not yet been exercised end-to-end against Neon using a runtime credential.
- A least-privilege API database role and server-side environment secrets must be configured before starting the service.
- The shared bearer token is for isolated testing only and must never be embedded in a public mobile build.
- Malware scanning, managed object storage, staff identity/session provider, team activity endpoints, reviewer workflow, CHM-SFD TEST transfer adapter, and MIS integration remain disabled.
- No production database, production CHM-SFD system, or production deployment was changed.

## Next safe sequence

1. Create a least-privilege runtime DB role for the API and configure its secret only in the isolated service environment.
2. Start the API in a private test deployment and verify health, location reads, project filtering, file upload, operation insert, and idempotent retry.
3. Add a real file-scanning/storage service before treating attachments as safe or downloadable.
4. Implement the institutional identity/session provider and team endpoints.
5. Connect the Flutter test UI only after the API smoke tests pass.


## Database runtime role — TEST branch

The existing `wasil_app` login role was reviewed on Neon branch `wasil-test` and narrowed to least privilege. It is not a superuser, cannot create databases or roles, and does not bypass RLS. Its grants are limited to:

- SELECT on `wasil.locations` and `wasil.projects`.
- SELECT/INSERT on `wasil.intake_operations` and `wasil.idempotency_keys`.
- INSERT on `wasil.attachments` and `wasil.intake_receipt_events`.
- SELECT/INSERT/UPDATE/DELETE on `wasil.pending_attachments` for upload, linking, lookup, and expiry cleanup.

All other table and sequence privileges in schema `wasil` were revoked from this role, including staff review, team grants, and external transfer log. Privileges were verified using PostgreSQL privilege checks. This role remains TEST-only; its password must be stored only in the API hosting provider's encrypted environment variables, never in GitHub or the mobile app.

## Mobile secret-handling guard

The Flutter review screen no longer reads `WASIL_API_TOKEN` from compile-time defines and cannot embed the shared server bearer token into an Android/iOS build. Citizen submission remains disabled until a public-safe intake flow (one-time verification or anti-abuse challenge, rate limits, and server-issued short-lived authorization) is implemented. The protected server API is not to be called directly by a public mobile build with a shared token.
