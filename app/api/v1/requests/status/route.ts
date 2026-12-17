import { NextRequest, NextResponse } from "next/server";
import { getDbPool } from "@/lib/db";
import { getAuthenticatedSession } from "@/lib/auth/session";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const REQUEST_TYPES = ["FIELD_ACTIVITY", "BOX_MINUTES", "ATTACHMENT_UPLOAD"] as const;
type RequestType = (typeof REQUEST_TYPES)[number];

function json(body: unknown, status = 200) {
  return NextResponse.json(body, {
    status,
    headers: { "Cache-Control": "no-store, private" }
  });
}

/**
 * Read-only status lookup for the authenticated actor's own idempotency record.
 * It deliberately does not return payload hashes, result_json, target ids, or file URLs.
 */
export async function GET(request: NextRequest) {
  const session = await getAuthenticatedSession();
  if (!session?.user?.id) {
    return json({ error: "UNAUTHORIZED" }, 401);
  }

  const requestId = request.nextUrl.searchParams.get("requestId")?.trim() ?? "";
  const requestType = request.nextUrl.searchParams.get("type")?.trim() ?? "";

  if (!/^[A-Za-z0-9_-]{12,80}$/.test(requestId)) {
    return json({ error: "INVALID_REQUEST_ID" }, 400);
  }
  if (!REQUEST_TYPES.includes(requestType as RequestType)) {
    return json({ error: "INVALID_REQUEST_TYPE" }, 400);
  }

  const pool = getDbPool();
  if (!pool) {
    return json({ error: "DATABASE_NOT_CONFIGURED" }, 503);
  }

  try {
    const result = await pool.query<{
      request_status: "PENDING" | "COMMITTED" | "NEEDS_REVIEW";
      updated_at: Date;
    }>(
      `SELECT request_status, updated_at
         FROM public.chm_request_ledger
        WHERE actor_subject = $1
          AND request_type = $2
          AND client_request_id = $3
        LIMIT 2`,
      [session.user.id, requestType, requestId]
    );

    if (result.rowCount === 0) {
      return json({ found: false, state: "NOT_FOUND", requestId, type: requestType });
    }
    if (result.rowCount !== 1) {
      return json({ error: "DUPLICATE_LEDGER_RECORD_REQUIRES_REVIEW" }, 409);
    }

    const row = result.rows[0];
    return json({
      found: true,
      state: row.request_status,
      requestId,
      type: requestType,
      updatedAt: row.updated_at.toISOString()
    });
  } catch {
    // The ledger proposal is not yet installed on the current Neon test branch.
    // Fail closed and avoid leaking SQL or connection details.
    return json({ error: "REQUEST_STATUS_TEMPORARILY_UNAVAILABLE" }, 503);
  }
}
