# Wasil isolated test gateway

Local Node.js built-in HTTP server. Synthetic data and in-memory storage only. It does not connect to CHM-SFD, Google Sheets, Drive, MIS, Neon, or production. Restart clears records and attachments.

## Run
- Node.js 20+
- \`node server.js\`
- Optional: \`PORT=8787 WASIL_TEST_TOKEN=your-local-token node server.js\`
- Health: \`GET /health\`
- API token (local default only): \`Authorization: Bearer wasil-test-token\`

## Checks
Run \`node --test gateway.test.js\`.

## Routes
- GET operation types and synthetic governorate/district/subdistrict/village references.
- GET projects filtered by all three geographic identifiers.
- GET /reviewer: Arabic reviewer console for the isolated intake queue.\n- POST attachments: multipart field \`file\`, PDF/JPG/JPEG/PNG/DOC/DOCX, maximum 10 MiB per file; MIME must match extension.
- POST intake: anonymous-report-only, identity-field, required-field, geographic hierarchy,
  test-accepted attachment and idempotency checks.

## Limitations
- Local JSON file persistence for synthetic test records, attachments metadata, idempotency keys and audit events; configure `WASIL_TEST_DATA_FILE` to choose the file location. This is not a production database, files themselves are not stored, and the reviewer console is not an institutional identity/access system.
- Test bearer token is not real authentication.
- Synthetic references are not approved geographic/project data.
- Attachment status is marked accepted_test_only for contract testing only; no malware scanner or content inspection is connected. This is not a security verification.
- No TLS, rate limiting, notifications, CHM-SFD adapter, MIS connector, tracking endpoint, or team intake.
- Never expose publicly or use real personal data. Not production-ready.
