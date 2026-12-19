import { auth } from "@/lib/auth/server";
import { getDbPool } from "@/lib/db";

export type ChmPermission =
  | "users.read" | "users.create" | "users.update" | "users.suspend"
  | "branches.read" | "branches.manage"
  | "operations.read" | "operations.create" | "operations.update" | "operations.review" | "operations.approve" | "operations.return_to_branch"
  | "field_management.read" | "field_management.create" | "field_management.update" | "field_management.approve"
  | "monitoring_evaluation.read" | "monitoring_evaluation.create" | "monitoring_evaluation.update" | "monitoring_evaluation.approve"
  | "inventory.read" | "inventory.create" | "inventory.update" | "inventory.approve"
  | "complaint_boxes.read" | "complaint_boxes.create" | "complaint_boxes.update" | "complaint_boxes.approve"
  | "reports.read" | "reports.export" | "audit.read";

export async function getChmAccess() {
  let userId: string | undefined;
  try {
    const { data: session } = await auth.getSession();
    userId = session?.user?.id;
  } catch {
    return { ok: false as const, status: 503, reason: "auth_unavailable" as const };
  }

  if (!userId) {
    return { ok: false as const, status: 401, reason: "unauthenticated" as const };
  }

  const pool = getDbPool();
  if (!pool) {
    return { ok: false as const, status: 503, reason: "database_unavailable" as const };
  }

  try {
    const result = await pool.query(
      `SELECT p.profile_id, p.email, p.display_name, p.branch_id, b.branch_name,
              b.is_active AS branch_is_active, p.role_key, p.account_status, p.permissions
         FROM public.chm_user_profiles p
         LEFT JOIN public.chm_branches b ON b.branch_id = p.branch_id
        WHERE p.auth_user_id = $1 LIMIT 1`,
      [userId]
    );
    const profile = result.rows[0];

    if (!profile || profile.account_status !== "active" || !profile.branch_id || !profile.role_key) {
      return { ok: false as const, status: 403, reason: "profile_not_assigned" as const };
    }
    if (!profile.branch_name || profile.branch_is_active !== true) {
      return { ok: false as const, status: 403, reason: "branch_inactive" as const };
    }

    return { ok: true as const, userId, profile, pool };
  } catch {
    return { ok: false as const, status: 503, reason: "access_check_failed" as const };
  }
}

export async function requireChmPermission(permission: ChmPermission) {
  const access = await getChmAccess();
  if (!access.ok) return access;

  const [area, action] = permission.split(".");
  const permissions = (access.profile.permissions ?? {}) as Record<string, unknown>;
  const areaPermissions = permissions[area] as Record<string, unknown> | undefined;
  const isGlobalAdmin =
    access.profile.role_key === "system_admin" &&
    permissions.scope === "all_branches";

  if (!isGlobalAdmin && areaPermissions?.[action] !== true) {
    return { ok: false as const, status: 403, reason: "permission_denied" as const };
  }

  return {
    ...access,
    scope: isGlobalAdmin ? "all_branches" as const : "branch" as const
  };
}
