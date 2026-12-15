import { createNeonAuth } from "@neon/auth/next/server";

const baseUrl = process.env.NEON_AUTH_BASE_URL;
const cookieSecret = process.env.NEON_AUTH_COOKIE_SECRET;

if (!baseUrl || !cookieSecret || cookieSecret.length < 32) {
  throw new Error("Neon Auth is not configured correctly for this deployment.");
}

export const auth = createNeonAuth({
  baseUrl,
  cookies: { secret: cookieSecret }
});
