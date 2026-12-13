import { Pool } from "pg";
declare global { var chmPgPool: Pool | undefined; }
export function getDbPool(): Pool | null {
  // Use an application-specific secret so the unrelated Marketplace DATABASE_URL
  // cannot silently point this app at a different Neon project.
  const connectionString = process.env.CHM_DATABASE_URL;
  if (!connectionString) return null;
  if (!global.chmPgPool) {
    global.chmPgPool = new Pool({
      connectionString,
      max: 3,
      idleTimeoutMillis: 10000,
      connectionTimeoutMillis: 5000,
      ssl: { rejectUnauthorized: true }
    });
  }
  return global.chmPgPool;
}
