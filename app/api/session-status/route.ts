import { NextResponse } from "next/server";
import { getAuthenticatedSession } from "@/lib/auth/session";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const session = await getAuthenticatedSession();

  return NextResponse.json(
    {
      authenticated: Boolean(session?.user?.id),
      checkedAt: new Date().toISOString()
    },
    {
      headers: {
        "Cache-Control": "no-store, no-cache, must-revalidate",
        Pragma: "no-cache"
      }
    }
  );
}
