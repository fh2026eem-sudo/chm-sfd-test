import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/**
 * Temporary, read-only deployment diagnostic.
 * Restricted to an authenticated global administrator with audit.read.
 * Never returns connection strings, credentials, hostnames, or environment values.
 */
export async function GET() {
  const access = await requireChmPermission("audit.read");
  if (!access.ok) {
    return NextResponse.json(
      { error: access.reason },
      { status: access.status, headers: { "Cache-Control": "no-store" } }
    );
  }

  if (access.scope !== "all_branches") {
    return NextResponse.json(
      { error: "global_scope_required" },
      { status: 403, headers: { "Cache-Control": "no-store" } }
    );
  }

  try {
    const result = await access.pool.query(`
      SELECT
        current_user::text AS effective_role,
        session_user::text AS login_role,
        r.rolsuper AS is_superuser,
        r.rolbypassrls AS bypasses_rls,
        r.rolcreaterole AS can_create_roles,
        r.rolcreatedb AS can_create_databases,
        EXISTS (
          SELECT 1
          FROM pg_class c
          JOIN pg_namespace n ON n.oid = c.relnamespace
          WHERE n.nspname = 'public'
            AND c.relname IN (
              'chm_projects',
              'chm_field_activities',
              'chm_complaint_boxes',
              'chm_box_opening_minutes',
              'chm_attachments'
            )
            AND c.relowner = (SELECT oid FROM pg_roles WHERE rolname = current_user)
        ) AS owns_core_tables,
        has_table_privilege(current_user, 'public.chm_projects', 'INSERT') AS can_insert_projects,
        has_table_privilege(current_user, 'public.chm_projects', 'UPDATE') AS can_update_projects,
        has_table_privilege(current_user, 'public.chm_projects', 'DELETE') AS can_delete_projects,
        has_table_privilege(current_user, 'public.chm_field_activities', 'INSERT') AS can_insert_activities,
        has_table_privilege(current_user, 'public.chm_complaint_boxes', 'INSERT') AS can_insert_boxes
      FROM pg_roles r
      WHERE r.rolname = current_user
    `);

    if (!result.rows[0]) {
      return NextResponse.json(
        { error: "database_role_not_resolved" },
        { status: 503, headers: { "Cache-Control": "no-store" } }
      );
    }

    return NextResponse.json(
      { status: "ok", diagnostic: result.rows[0], readOnlyDiagnostic: true },
      { headers: { "Cache-Control": "no-store, no-cache, must-revalidate", Pragma: "no-cache" } }
    );
  } catch {
    return NextResponse.json(
      { error: "database_role_check_failed" },
      { status: 503, headers: { "Cache-Control": "no-store" } }
    );
  }
}
