import { createHash } from "node:crypto";
import type { Pool, PoolClient } from "pg";

export type ChmRequestType = "FIELD_ACTIVITY" | "BOX_MINUTES" | "ATTACHMENT_UPLOAD";

export class IdempotencyConflictError extends Error {
  readonly code = "IDEMPOTENCY_PAYLOAD_MISMATCH";
  constructor() { super("معرف الطلب مستخدم سابقاً مع بيانات مختلفة."); }
}
export class IdempotencyPendingError extends Error {
  readonly code = "IDEMPOTENCY_REQUIRES_REVIEW";
  constructor(readonly requestStatus: "PENDING" | "NEEDS_REVIEW") {
    super("هذا الطلب قيد المعالجة أو يحتاج إلى مراجعة؛ لن تتم إعادة تنفيذه تلقائياً.");
  }
}

function canonicalize(value: unknown, seen = new WeakSet<object>()): unknown {
  if (value === null || typeof value === "string" || typeof value === "boolean") return value;
  if (typeof value === "number") {
    if (!Number.isFinite(value)) throw new Error("الحمولة تحتوي قيمة رقمية غير صالحة.");
    return value;
  }
  if (value instanceof Date) {
    if (Number.isNaN(value.getTime())) throw new Error("الحمولة تحتوي تاريخاً غير صالح.");
    return value.toISOString();
  }
  if (Array.isArray(value)) return value.map((item) => canonicalize(item, seen));
  if (typeof value === "object") {
    if (seen.has(value)) throw new Error("الحمولة تحتوي مرجعاً دائرياً.");
    seen.add(value);
    const result: Record<string, unknown> = {};
    for (const key of Object.keys(value).sort()) {
      const item = (value as Record<string, unknown>)[key];
      if (item !== undefined && typeof item !== "function") result[key] = canonicalize(item, seen);
    }
    seen.delete(value);
    return result;
  }
  throw new Error("الحمولة تحتوي نوع بيانات غير مدعوم.");
}

export function hashRequestPayload(payload: unknown): string {
  const canonical = JSON.stringify(canonicalize(payload));
  if (canonical === undefined) throw new Error("حمولة الطلب مطلوبة.");
  return createHash("sha256").update(canonical, "utf8").digest("hex");
}

export interface IdempotencyContext {
  actorSubject: string;
  requestType: ChmRequestType;
  clientRequestId: string;
}

export async function runIdempotentDbWrite<T>(
  pool: Pool,
  context: IdempotencyContext,
  payload: unknown,
  work: (client: PoolClient) => Promise<T>
): Promise<{ result: T; replayed: boolean }> {
  const actorSubject = context.actorSubject.trim();
  const clientRequestId = context.clientRequestId.trim();
  if (!actorSubject) throw new Error("هوية المستخدم المصادق عليه مطلوبة.");
  if (!/^[A-Za-z0-9_-]{12,80}$/.test(clientRequestId)) {
    throw new Error("clientRequestId يجب أن يتكون من 12 إلى 80 رمزاً صالحاً.");
  }

  const payloadHash = hashRequestPayload(payload);
  const client = await pool.connect();
  let transactionOpen = false;
  try {
    await client.query("BEGIN");
    transactionOpen = true;

    const inserted = await client.query<{ request_id: string }>(
      `INSERT INTO public.chm_request_ledger
        (actor_subject, request_type, client_request_id, payload_sha256, request_status)
       VALUES ($1, $2, $3, $4, 'PENDING')
       ON CONFLICT (actor_subject, request_type, client_request_id) DO NOTHING
       RETURNING request_id`,
      [actorSubject, context.requestType, clientRequestId, payloadHash]
    );

    if (inserted.rowCount === 0) {
      const existing = await client.query<{
        payload_sha256: string;
        request_status: "PENDING" | "COMMITTED" | "NEEDS_REVIEW";
        result_json: T | null;
      }>(
        `SELECT payload_sha256, request_status, result_json
           FROM public.chm_request_ledger
          WHERE actor_subject = $1 AND request_type = $2 AND client_request_id = $3
          FOR UPDATE`,
        [actorSubject, context.requestType, clientRequestId]
      );
      const row = existing.rows[0];
      if (!row) throw new Error("تعذر قراءة سجل منع تكرار الطلب.");
      if (row.payload_sha256.trim() !== payloadHash) throw new IdempotencyConflictError();
      if (row.request_status !== "COMMITTED") throw new IdempotencyPendingError(row.request_status);
      if (row.result_json === null) throw new Error("سجل الطلب المكتمل لا يحتوي نتيجة محفوظة.");
      await client.query("COMMIT");
      transactionOpen = false;
      return { result: row.result_json, replayed: true };
    }

    const result = await work(client);
    const resultJson = JSON.stringify(result);
    if (resultJson === undefined) throw new Error("يجب أن تعيد عملية الحفظ نتيجة قابلة للتخزين بصيغة JSON.");

    await client.query(
      `UPDATE public.chm_request_ledger
          SET request_status = 'COMMITTED',
              result_json = $2::jsonb,
              updated_at = now(),
              committed_at = now()
        WHERE actor_subject = $1 AND request_type = $3 AND client_request_id = $4`,
      [actorSubject, resultJson, context.requestType, clientRequestId]
    );
    await client.query("COMMIT");
    transactionOpen = false;
    return { result, replayed: false };
  } catch (error) {
    if (transactionOpen) {
      try { await client.query("ROLLBACK"); } catch { /* preserve the original error */ }
    }
    throw error;
  } finally {
    client.release();
  }
}
