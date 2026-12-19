import { auth } from "@/lib/auth/server";

/**
 * Reads the current Neon Auth session on the server.
 * Returns null when there is no verified signed-in user.
 *
 * This proves identity only. It does not prove a CHM-SFD branch assignment
 * or any application permission; callers must enforce those separately.
 */
export async function getAuthenticatedSession() {
  try {
    const { data: session, error } = await auth.getSession();
    if (error || !session?.user?.id) return null;
    return session;
  } catch {
    return null;
  }
}

/**
 * Small fail-closed primitive for future Route Handlers and Server Actions.
 * Do not treat this as authorization for business data.
 */
export async function requireAuthenticatedUser() {
  const session = await getAuthenticatedSession();

  if (!session) {
    return { authenticated: false as const };
  }

  return {
    authenticated: true as const,
    user: session.user,
    session
  };
}
