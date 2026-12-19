import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";
import { getOperationsPool } from "@/lib/operations-db";
export const runtime = "nodejs";
export const dynamic = "force-dynamic";
type Context = { params: Promise<{ operationId: string; referralId: string }> };
export async function PATCH(request: Request, context: Context) {
 const access=await requireChmPermission("operations.update");
 if(!access.ok) return NextResponse.json({error:access.reason},{status:access.status});
 const params=await context.params; const operationId=Number(params.operationId); const referralId=Number(params.referralId);
 if(!Number.isSafeInteger(operationId)||operationId<1||!Number.isSafeInteger(referralId)||referralId<1) return NextResponse.json({error:"معرف العملية أو الإحالة غير صحيح."},{status:400});
 let body:Record<string,unknown>; try { const v=await request.json(); body=v&&typeof v==="object"&&!Array.isArray(v)?v:{}; } catch { return NextResponse.json({error:"صيغة الطلب غير صحيحة."},{status:400}); }
 const responseText=typeof body.responseText==="string"?body.responseText.trim().slice(0,8000):"";
 if(!responseText) return NextResponse.json({error:"نص الرد حقل إلزامي."},{status:400});
 const pool=getOperationsPool(); if(!pool) return NextResponse.json({error:"اتصال العمليات غير مهيأ."},{status:503});
 const client=await pool.connect();
 try {
  await client.query("BEGIN");
  const branchId=access.scope==="all_branches"?null:access.profile.branch_id;
  const result=await client.query("UPDATE public.chm_operation_referrals SET response_text=$1,status='تم الرد',response_received_at=now(),updated_by_profile=$2,updated_at=now() WHERE referral_id=$3 AND operation_id=$4 AND ($5::bigint IS NULL OR branch_id=$5) RETURNING referral_id,referral_number,operation_id,status,response_text,response_received_at",[responseText,access.profile.profile_id,referralId,operationId,branchId]);
  if(!result.rows[0]) { await client.query("ROLLBACK"); return NextResponse.json({error:"الإحالة غير موجودة ضمن نطاق صلاحياتك."},{status:404}); }
  const referral=result.rows[0];
  await client.query("INSERT INTO public.chm_operation_events (operation_id,branch_id,actor_profile,action,after_data) SELECT $1,branch_id,$2,'referral_response_received',$3::jsonb FROM public.chm_operation_referrals WHERE referral_id=$4",[operationId,access.profile.profile_id,JSON.stringify({referral_number:referral.referral_number,status:referral.status}),referralId]);
  await client.query("COMMIT");
  return NextResponse.json({ok:true,referral},{headers:{"Cache-Control":"no-store"}});
 } catch { await client.query("ROLLBACK"); return NextResponse.json({error:"تعذر حفظ الرد على الإحالة."},{status:500}); }
 finally { client.release(); }
}