import { NextResponse } from "next/server";
import { getChmAccess } from "@/lib/authorization";
import { getDbPool } from "@/lib/db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const access = await getChmAccess();
  if (!access.ok) {
    return NextResponse.json({ error: access.reason }, { status: access.status, headers: { "Cache-Control": "no-store" } });
  }

  const pool = getDbPool();
  if (!pool) return NextResponse.json({ error: "Database unavailable" }, { status: 503 });

  try {
    const counts = await pool.query(`
      SELECT
        (SELECT count(*)::int FROM public.chm_projects) AS projects,
        (SELECT count(*)::int FROM public.chm_reference_locations) AS locations,
        (SELECT count(*)::int FROM public.chm_reference_categories) AS categories,
        (SELECT count(*)::int FROM public.chm_field_activities) AS field_activities,
        (SELECT count(*)::int FROM public.chm_complaint_boxes) AS complaint_boxes,
        (SELECT count(*)::int FROM public.chm_box_opening_minutes) AS opening_minutes,
        (SELECT count(*)::int FROM public.chm_audit_events) AS audit_events
    `);
    const roleAssigned = access.profile.account_status === "active" && Boolean(access.profile.branch_id && access.profile.role_key);
    return NextResponse.json({
      status: "ok",
      account: {
        email: access.profile.email,
        displayName: access.profile.display_name,
        branch: access.profile.branch_name,
        branchId: access.profile.branch_id,
        role: access.profile.role_key,
        status: access.profile.account_status,
        scope: access.profile.permissions?.scope ?? "branch"
      },
      data: counts.rows[0],
      profileAssigned: roleAssigned,
      moduleApiAuthorization: "foundation_added_module_routes_still_require_integration"
    }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "Readiness query failed" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
