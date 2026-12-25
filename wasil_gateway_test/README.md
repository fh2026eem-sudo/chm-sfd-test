# Wasil isolated test gateway

Node.js built-in HTTP server for synthetic contract tests. The gateway does not connect to CHM-SFD, Google Sheets, Drive, MIS, Neon, or production.

## Run
- Node.js 20+
- Set `WASIL_TEST_TOKEN` to a random secret of at least 32 characters; the server refuses to start without it.
- `WASIL_TEST_HOST` defaults to `127.0.0.1`; the server is local-only unless an operator explicitly overrides the bind host for an isolated test network.
- Example (POSIX shell): `WASIL_TEST_TOKEN="$(node -e \"console.log(require('node:crypto').randomBytes(32).toString('hex'))\")" node server.js`
- Optional: `PORT=8787 WASIL_TEST_HOST=127.0.0.1 WASIL_TEST_TOKEN=your-32-character-random-secret WASIL_TEST_DATA_FILE=./data/test-store.json node server.js`
- Health: `GET /health`
- API token: `Authorization: Bearer $WASIL_TEST_TOKEN`

## Checks
Run `node --test gateway.test.js`.

## Routes
- GET operation types and synthetic governorate/district/subdistrict/village references.
- GET projects filtered by district, subdistrict, and village.
- GET `/reviewer`: Arabic RTL reviewer console for the isolated intake queue.
- POST `/attachments`: multipart field `file`; PDF/JPG/JPEG/PNG/DOC/DOCX; maximum 10 MiB; extension and declared MIME must match.
- POST `/api/v1/intake/operations`: validates operation type, anonymous-report-only rule, identity requirements, geographic hierarchy, required project name/subject/summary, verified test attachment metadata, and idempotency key.
- GET `/api/v1/review/operations` and POST `/api/v1/review/operations/:id`: test review queue and actions.
- GET `/api/v1/review/audit`: test audit events.

## Persistence and limitations
- Local JSON persistence stores synthetic operation records, attachment metadata, idempotency keys, and audit events; set `WASIL_TEST_DATA_FILE` to choose its location.
- File bytes are not persisted by this gateway. Attachment acceptance is only a contract-test placeholder, not content inspection or malware scanning.
- The bearer token must be supplied through the environment and must be at least 32 characters; there is no built-in default token. It is a local test credential, not institutional authentication.
- The server binds to loopback by default. Do not override `WASIL_TEST_HOST` to expose it publicly.
- The local JSON file is not a multi-user production database.
- No TLS, rate limiting, staff identity, notifications, CHM-SFD adapter, MIS connector, or project-team intake is implemented.
- Never expose publicly or use real personal data. Not production-ready.

## Database status
The core schema and location provenance migration have been applied to the isolated Neon project `Wasil-Test`, database `wasil`, branch `wasil-test`. The gateway code in this folder is still a local synthetic contract-test server: it uses a JSON file and does **not** connect to Neon. The real API/database adapter, geographic catalog import, file-byte storage and malware scanning are not yet implemented. Never treat the local gateway as a live Wasil backend.

See `../database/001_wasil_core.sql`, `../database/002_wasil_location_catalog_provenance.sql`, and `../docs/wasil/architecture.md`.
