import { Pool } from "pg";
declare global { var chmOperationsPool: Pool | undefined; }

export function getOperationsPool(): Pool | null {
  const connectionString = process.env.CHM_OPERATIONS_DATABASE_URL;
  if (!connectionString) return null;
  if (!global.chmOperationsPool) {
    global.chmOperationsPool = new Pool({
      connectionString,
      max: 3,
      idleTimeoutMillis: 10000,
      connectionTimeoutMillis: 5000,
      ssl: { rejectUnauthorized: true }
    });
  }
  return global.chmOperationsPool;
}
