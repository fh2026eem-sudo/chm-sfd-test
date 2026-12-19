import { Pool } from "pg";

declare global {
  // Dedicated connection used only by the guarded reference-data import endpoint.
  // It must never be reused for normal application queries.
  var chmReferenceImportPool: Pool | undefined;
}

export function getReferenceImportPool(): Pool | null {
  const connectionString = process.env.CHM_REFERENCE_IMPORT_DATABASE_URL;
  if (!connectionString) return null;
  if (!global.chmReferenceImportPool) {
    global.chmReferenceImportPool = new Pool({
      connectionString,
      max: 1,
      idleTimeoutMillis: 10000,
      connectionTimeoutMillis: 5000,
      ssl: { rejectUnauthorized: true }
    });
  }
  return global.chmReferenceImportPool;
}
