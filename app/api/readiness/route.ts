import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";
import { getDbPool } from "@/lib/db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const access = await requireChmPermission("reports.read");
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
      data: counts.rows[0],
      profileAssigned: roleAssigned,
      moduleApiAuthorization: "module_pages_permission_gated"
    }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "Readiness query failed" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
