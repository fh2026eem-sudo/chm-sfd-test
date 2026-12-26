# Wasil TEST — Managed Auth foundation

Updated: 2026-12-27

## Scope

Managed Better Auth is enabled only on Neon project `holy-sea-20870862`, branch `wasil-test` (`br-small-snow-blx5aqf3`), database `wasil`. No CHM-SFD database, production branch, or production Vercel project was changed.

## Configuration

- Provider: Managed Better Auth.
- Auth URL: `https://ep-mute-cake-blforayj.neonauth.c-17.us-east-1.aws.neon.tech/wasil/auth`
- JWKS URL: `https://ep-mute-cake-blforayj.neonauth.c-17.us-east-1.aws.neon.tech/wasil/auth/.well-known/jwks.json`
- Application name: `واصل – بيئة الاختبار`.
- Trusted web origin: `https://fh2026eem-sudo.github.io`.
- Email/password sign-in: enabled.
- Public self-signup: disabled.
- Email verification required; OTP method; verification on sign-in enabled.
- Password reset revokes existing sessions.
- Google provider remains Neon's shared development provider; no social login is wired into the Flutter app.

## Vercel Preview environment

The separate Vercel project `wasil-api-test` has the following non-secret settings scoped only to Preview deployments from `feature/wasil-hybrid-foundation`:

- `NEON_AUTH_BASE_URL`
- `NEON_AUTH_JWKS_URL`

These values are branch-specific and must not be reused for another Neon branch. The Vercel project `chm-sfd-v11-test` was not modified.

## Authorization model still to implement

A valid identity token is not project authorization. Each team request must:
1. Verify JWT signature using the branch JWKS, algorithm EdDSA, issuer and audience equal to the origin of the Auth URL.
2. Read `sub` as the authenticated user ID; ignore any user ID supplied by the client.
3. Find a non-revoked `wasil.team_access_grants` record for that user and selected project, within `valid_from` / `valid_until`.
4. Confirm project is active and not completed.
5. Enforce an approved role-to-form permission matrix server-side.
6. Write an audit event for every accepted submission and every review action.

Neon Managed Better Auth access JWTs are short-lived (15 minutes). The mobile client must obtain/refresh tokens using the supported Neon Auth flow; it must never embed a shared API bearer token.

## Not yet enabled

- No team accounts have been provisioned.
- `wasil.team_access_grants` currently contains zero rows.
- No team API endpoints are implemented.
- No Flutter login or authenticated team submission flow is wired.
- No public citizen submission flow is wired.
- No CHM-SFD transfer or MIS integration is enabled.
- Auth setup is a foundation only; sign-in/session/protected-route flows still require end-to-end testing.
