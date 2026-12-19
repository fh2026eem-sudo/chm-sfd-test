import { NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/**
 * Temporary preview-only diagnostic for a broken login flow.
 * Reports configuration presence and upstream reachability only.
 * Never returns secret values, cookies, request headers, or response bodies.
 */
export async function GET() {
  const baseUrl = process.env.NEON_AUTH_BASE_URL;
  const cookieSecret = process.env.NEON_AUTH_COOKIE_SECRET;
  let authHost: string | null = null;
  let urlValid = false;

  try {
    if (baseUrl) {
      const parsed = new URL(baseUrl);
      authHost = parsed.host;
      urlValid = parsed.protocol === "https:";
    }
  } catch {
    // Keep diagnostic output non-sensitive.
  }

  let upstream: "not_checked" | "reachable" | "http_error" | "unreachable" = "not_checked";
  let upstreamStatus: number | null = null;

  if (baseUrl && urlValid) {
    try {
      const response = await fetch(new URL("get-session", baseUrl.endsWith("/") ? baseUrl : baseUrl + "/"), {
        method: "GET",
        cache: "no-store",
        signal: AbortSignal.timeout(5000),
        headers: { Accept: "application/json" }
      });
      upstreamStatus = response.status;
      upstream = response.status < 500 ? "reachable" : "http_error";
      await response.body?.cancel();
    } catch {
      upstream = "unreachable";
    }
  }

  return NextResponse.json(
    {
      environment: "preview-diagnostic",
      authBaseUrlConfigured: Boolean(baseUrl),
      authBaseUrlValidHttps: urlValid,
      authHost,
      cookieSecretConfigured: Boolean(cookieSecret && cookieSecret.length >= 32),
      upstream,
      upstreamStatus,
      readOnly: true
    },
    { headers: { "Cache-Control": "no-store, no-cache, must-revalidate", Pragma: "no-cache" } }
  );
}
