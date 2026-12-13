import { NextResponse } from "next/server";
import { getDbPool } from "@/lib/db";
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export async function GET() {
  const pool = getDbPool();
  if (!pool) return NextResponse.json({ status: "not_configured", database: "not_checked" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  try {
    await pool.query("SELECT 1");
    return NextResponse.json({ status: "ok", database: "reachable", mode: "read_only_probe" }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ status: "degraded", database: "unreachable" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}
