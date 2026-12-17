# 11S84 — System administrator account assignment (test only)

## Confirmed authorization decision
The user explicitly approved assigning `fh2026eem@gmail.com` to the `الإدارة العامة` branch with role `system_admin` and all-branch scope.

## Database result verified
- Branch `الإدارة العامة` created as branch_id `11`.
- Profile email: `fh2026eem@gmail.com`.
- Role: `system_admin`.
- Status: `active`.
- Branch: `الإدارة العامة` (11).
- Scope: `all_branches`.
- Permission JSON includes user/branch administration, operations review/approval/return, field management, monitoring/evaluation, inventory, complaint boxes, reporting and audit read access.
- The profile was verified by joining `chm_user_profiles` to `chm_branches`.

## Code changes
- Added `lib/authorization.ts` with session-aware profile lookup, one-branch profile validation, and a permission guard that recognizes global system admin scope.
- Updated `app/api/readiness/route.ts` to use the shared access lookup and report account/branch/role plus whether module API authorization is still pending.
- Added migration `db/migrations/11S84_general_management_branch.sql` for the additive general-management branch record.

## Important implementation boundary
This activates the administrator's profile and prepares a reusable authorization guard. It does **not** mean every module is now operational or protected: each module API must call `requireChmPermission`, enforce branch scope in its SQL, write audit events, and pass tests. The reference data has not yet been imported; operational record tables remain empty. No production branch, production deployment, or live Google Sheets system was changed.
