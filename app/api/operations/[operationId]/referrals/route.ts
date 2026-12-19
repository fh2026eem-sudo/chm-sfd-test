import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";
import { getOperationsPool } from "@/lib/operations-db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";
type Context = { params: Promise<{ operationId: string }> };

export async function GET(_request: Request, context: Context) {
  const access = await requireChmPermission("operations.read");
  if (!access.ok) return NextResponse.json({ error: access.reason }, { status: access.status });
  const operationId = Number((await context.params).operationId);
  if (!Number.isSafeInteger(operationId) || operationId < 1) return NextResponse.json({ error: "رقم العملية غير صحيح." }, { status: 400 });
  const pool = getOperationsPool();
  if (!pool) return NextResponse.json({ error: "اتصال العمليات غير مهيأ." }, { status: 503 });
  const branchId = access.scope === "all_branches" ? null : access.profile.branch_id;
  try {
    const result = await pool.query("SELECT referral_id,referral_number,operation_id,referred_to,responder_name,reason,due_at,status,response_text,response_received_at,created_at,updated_at FROM public.chm_operation_referrals WHERE operation_id=$1 AND ($2::bigint IS NULL OR branch_id=$2) ORDER BY created_at DESC", [operationId,branchId]);
    return NextResponse.json({ referrals: result.rows }, { headers: { "Cache-Control": "no-store" } });
  } catch { return NextResponse.json({ error: "تعذر تحميل الإحالات." }, { status: 500 }); }
}

export async function POST(request: Request, context: Context) {
  const access = await requireChmPermission("operations.update");
  if (!access.ok) return NextResponse.json({ error: access.reason }, { status: access.status });
  const operationId = Number((await context.params).operationId);
  if (!Number.isSafeInteger(operationId) || operationId < 1) return NextResponse.json({ error: "رقم العملية غير صحيح." }, { status: 400 });
  let body: Record<string,unknown>;
  try { const value=await request.json(); body=value && typeof value==="object" && !Array.isArray(value) ? value : {}; }
  catch { return NextResponse.json({ error: "صيغة الطلب غير صحيحة." }, { status: 400 }); }
  const referredTo=typeof body.referredTo==="string"?body.referredTo.trim().slice(0,250):"";
  const responder=typeof body.responderName==="string"?body.responderName.trim().slice(0,250):"";
  const reason=typeof body.reason==="string"?body.reason.trim().slice(0,4000):"";
  const dueAt=typeof body.dueAt==="string"?body.dueAt.trim():"";
  if(!referredTo||!reason) return NextResponse.json({error:"الجهة المحال إليها وسبب الإحالة حقول إلزامية."},{status:400});
  if(dueAt&&!/^\d{4}-\d{2}-\d{2}$/.test(dueAt)) return NextResponse.json({error:"تاريخ استحقاق الرد غير صحيح."},{status:400});
  const pool=getOperationsPool();
  if(!pool) return NextResponse.json({error:"اتصال العمليات غير مهيأ."},{status:503});
  const client=await pool.connect();
  try {
    await client.query("BEGIN");
    const branchId=access.scope==="all_branches"?null:access.profile.branch_id;
    const op=await client.query("SELECT operation_id,branch_id,operation_number FROM public.chm_operations WHERE operation_id=$1 AND ($2::bigint IS NULL OR branch_id=$2) FOR UPDATE",[operationId,branchId]);
    if(!op.rows[0]) { await client.query("ROLLBACK"); return NextResponse.json({error:"العملية غير موجودة ضمن نطاق صلاحياتك."},{status:404}); }
    const inserted=await client.query("INSERT INTO public.chm_operation_referrals (operation_id,branch_id,referred_to,responder_name,reason,due_at,created_by_profile) VALUES ($1,$2,$3,$4,$5,$6::date,$7) RETURNING referral_id,referral_number,operation_id,referred_to,responder_name,reason,due_at,status,created_at",[operationId,op.rows[0].branch_id,referredTo,responder||null,reason,dueAt||null,access.profile.profile_id]);
    await client.query("INSERT INTO public.chm_operation_events (operation_id,branch_id,actor_profile,action,after_data) VALUES ($1,$2,$3,'referral_created',$4::jsonb)",[operationId,op.rows[0].branch_id,access.profile.profile_id,JSON.stringify({referral_number:inserted.rows[0].referral_number,referred_to:referredTo,due_at:dueAt||null})]);
    await client.query("COMMIT");
    return NextResponse.json({ok:true,referral:inserted.rows[0]},{status:201,headers:{"Cache-Control":"no-store"}});
  } catch { await client.query("ROLLBACK"); return NextResponse.json({error:"تعذر تسجيل الإحالة."},{status:500}); }
  finally { client.release(); }
}