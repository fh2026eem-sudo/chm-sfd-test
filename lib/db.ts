import { Pool } from "pg";
declare global { var chmPgPool: Pool | undefined; }
export function getDbPool(): Pool | null {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) return null;
  if (!global.chmPgPool) {
    global.chmPgPool = new Pool({ connectionString, max: 3, idleTimeoutMillis: 10000, connectionTimeoutMillis: 5000, ssl: { rejectUnauthorized: true } });
  }
  return global.chmPgPool;
}
