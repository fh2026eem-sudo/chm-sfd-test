# Wasil API — isolated TEST only

This service is a separate Node.js API intended for the Neon branch `wasil-test`.
It does not connect to CHM-SFD, MIS, Google Sheets, Drive, or production.

## Environment

- Node.js 20+
- `DATABASE_URL`: pooled connection string for the isolated Neon TEST database only.
- `WASIL_API_BEARER_TOKEN`: random test token, at least 32 characters.
- `NEON_AUTH_BASE_URL` and `NEON_AUTH_JWKS_URL`: Neon Managed Auth issuer origin and JWKS endpoint for team session JWT verification.
- Optional `PORT` (default 8788), `PGPOOL_MAX` (default 5), and comma-separated `WASIL_ALLOWED_ORIGINS` for exact browser origins. Browser origins are denied unless explicitly listed; native mobile requests without an Origin header are supported.
- Keep secrets in the server environment. Never commit them or embed the shared token in a public mobile build.

Install and run:

```sh
npm install
WASIL_API_BEARER_TOKEN='<test-token>' DATABASE_URL='<neon-test-url>' npm start
```

## Migration

Apply `migrations/003_wasil_api_pending_attachments.sql` and `migrations/004_wasil_intake_receipt_events.sql` to the isolated TEST branch before starting the API. They add temporary attachment staging and a separate immutable receipt-event table. Migration 004 preserves the staff `review_events` action constraints and records the initial citizen receipt independently. Do not apply these migrations to production.

## API v1

Read-only reference routes are public because they contain no personal data. Upload and intake routes require `Authorization: Bearer <test-token>`; this token is server-side only and must never be embedded in Flutter.

- `GET /api/v1/references/operation-types`
- `GET /api/v1/locations/governorates`
- `GET /api/v1/locations/districts?governorateId=...`
- `GET /api/v1/locations/subdistricts?districtId=...`
- `GET /api/v1/locations/villages?subdistrictId=...`
- `GET /api/v1/projects?districtId=...&subdistrictId=...&villageId=...`
- `POST /api/v1/intake/attachments` (multipart field `file`)
- `POST /api/v1/intake/operations` (JSON and `Idempotency-Key` header)
- `GET /api/v1/team/session` (Neon Auth JWT; returns only the caller's currently active project grants; does not grant form permissions)

The API checks the full location parent chain, report-only anonymity, submitter requirements, active project/district consistency when a project number is supplied, attachment IDs, file extension/MIME/signature, 10 MiB upload limit, and idempotency.

## Known safeguards and limitations

- Projects are currently associated only at district level (161 exact district matches from the imported source); no subdistrict/village match is asserted. The projects endpoint returns district candidates and marks `exactLocationMatch` false unless deeper verified mappings exist.
- Uploaded bytes are stored in the TEST database pending malware scanning. The attachment record stays `scan_status=pending`; this service does not claim a clean scan and there is no public attachment download route.
- This is an isolated test service. The shared bearer token protects write endpoints only and is server-side. The public Flutter client may read reference data without a token but cannot submit citizen data until a short-lived authorization or public anti-abuse challenge, rate limits, and appropriate abuse controls are implemented. Production also needs managed file storage and malware scanning, TLS, monitoring, and least-privilege DB credentials.
- Neon Auth JWT verification is implemented for the read-only team session route. The route reports active project grants only; no role-to-form permissions or team write workflow is enabled. The `wasil_team_reader` NOLOGIN role provides SELECT-only grant lookup to the TEST API runtime.
- No team submission workflow, reviewer actions, CHM-SFD transfer, or MIS integration is enabled.
- Do not expose publicly or use real personal data.

## Smoke checks

`GET /health` checks process availability only. API/database integration must be verified with a private test token and test-only data before connecting the mobile UI.


## Vercel TEST deployment

This service includes Vercel Node Function adapters:

- `api/v1/[...path].js` forwards the versioned API routes to the shared router.
- `api/health.js` exposes the database health probe at `/api/health` on Vercel (the local Node server continues to expose `/health`).
- `vercel.json` sets a 30-second function limit and the `iad1` region.

The separate Vercel project is `wasil-api-test`, rooted at `wasil_api`. Runtime secrets are scoped to Preview deployments from `feature/wasil-hybrid-foundation` only and use the Neon `wasil-test` branch plus the least-privilege `wasil_app` role. No Production environment variables or CHM-SFD project settings are used. The shared bearer token remains server-side and must never be passed to Flutter with `--dart-define`.


### Public reference API base URL (TEST preview)

`https://wasil-api-test-git-feature-wasil-hybrid-f-9ebf02-fh2026eem-6781.vercel.app/api/v1/`

The Flutter preview builds may embed this non-secret base URL to read public reference data only. The matching GitHub Pages origin is allowlisted through the Preview-only `WASIL_ALLOWED_ORIGINS` variable. No bearer token is included in mobile builds; the citizen write endpoints remain disabled until short-lived authorization or an abuse-resistant public intake mechanism is implemented.
