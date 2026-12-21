# CHM-SFD V11.2 — Test Repository

This repository is a non-production test workspace. All Wasil integration work must remain on dedicated feature/test branches. Do not deploy this repository or its contents to production.

## Wasil
- Architecture: hybrid (existing CHM-SFD services plus an isolated integration layer).
- Mobile: Flutter for Android and iOS (initial UI foundation).
- Architecture and API contracts: `docs/wasil/`.
- Production access and production deployment are prohibited for this phase.
- The app currently uses a temporary text-based SFD mark; replace it with the approved official logo asset before visual acceptance.
- No live API, authentication provider, attachment storage, or CHM-SFD test endpoint is configured.

## Safety
- Use synthetic test data.
- Never commit credentials, tokens, production URLs, or personal data.
- Do not run setup/migration functions against a live Apps Script or Google Sheet.
