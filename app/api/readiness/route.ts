import { NextResponse } from "next/server";
import { auth } from "@/lib/auth/server";
import { getDbPool } from "@/lib/db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const { data: session } = await auth.getSession();
  if (!session?.user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401, headers: { "Cache-Control": "no-store" } });
  }

  const pool = getDbPool();
  if (!pool) {
    return NextResponse.json({ error: "Database is not configured" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }

  try {
    const [counts, profile] = await Promise.all([
      pool.query(`
        SELECT
          (SELECT count(*)::int FROM public.chm_projects) AS projects,
          (SELECT count(*)::int FROM public.chm_reference_locations) AS locations,
          (SELECT count(*)::int FROM public.chm_reference_categories) AS categories,
          (SELECT count(*)::int FROM public.chm_field_activities) AS field_activities,
          (SELECT count(*)::int FROM public.chm_complaint_boxes) AS complaint_boxes,
          (SELECT count(*)::int FROM public.chm_box_opening_minutes) AS opening_minutes,
          (SELECT count(*)::int FROM public.chm_audit_events) AS audit_events
      `),
      pool.query(
        `SELECT email, display_name, branch_id, role_key, account_status
         FROM public.chm_user_profiles WHERE auth_user_id = $1 LIMIT 1`,
        [session.user.id]
      )
    ]);

    return NextResponse.json({
      status: "ok",
      account: profile.rows[0] ?? null,
      data: counts.rows[0],
      operationalAccess: profile.rows[0]?.account_status === "active" && Boolean(profile.rows[0]?.branch_id && profile.rows[0]?.role_key)
    }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "Readiness query failed" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
