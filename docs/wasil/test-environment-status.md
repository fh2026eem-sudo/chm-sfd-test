# Wasil test environment status

Updated: 2026-12-25

## Isolation boundary

- Neon project: `Wasil-Test`
- Project ID: `holy-sea-20870862`
- Region: `aws-us-east-1`
- Database: `wasil`
- Default test branch: `wasil-test`
- Branch ID: `br-small-snow-blx5aqf3`
- PostgreSQL: 17
- This project is separate from `CHM-SFD-V11-TEST`. Do not point Wasil writes at the CHM-SFD database.

## Applied database schema

The following migrations were applied successfully to the isolated Wasil database:

- `database/001_wasil_core.sql`
- `database/002_wasil_location_catalog_provenance.sql`

Verified tables in schema `wasil`:

- `reference_sync_runs`
- `locations`
- `projects`
- `intake_operations`
- `attachments`
- `review_events`
- `idempotency_keys`
- `team_access_grants`
- `external_transfer_log`

A least-privilege `wasil_app` role was created with read/write access scoped to schema `wasil`. Do not commit or print its password or any connection string.

## Remaining integration work

- Import the prepared geographic CSV catalog and verify its parent hierarchy and row counts.
- Implement the real API against this database; the current `wasil_gateway_test` server remains a local synthetic JSON-file contract test and is not connected to Neon.
- Implement secure file-byte storage, scanning/quarantine, and attachment linkage.
- Implement the CHM-SFD staging/transfer adapter only after its separate test endpoint and authentication are configured.
- Run mobile/API integration tests against this isolated test environment.

## Mobile build status

GitHub Actions run: [51814105428](https://github.com/fh2026eem-sudo/chm-sfd-test/actions/runs/51814105428)

- Android debug APK: succeeded.
- iOS simulator job: queued at last check; do not claim iOS build success until the job completes successfully.

The Android APK is a development/debug artifact, not a signed store release.
