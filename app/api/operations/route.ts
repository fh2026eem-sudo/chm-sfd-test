import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";
import { getOperationsPool } from "@/lib/operations-db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const priorities = ["عادية", "عاجلة"] as const;
type JsonObject = Record<string, unknown>;

function objectValue(value: unknown): JsonObject {
  return value && typeof value === "object" && !Array.isArray(value) ? value as JsonObject : {};
}
function textValue(value: unknown, max = 4000): string {
  return typeof value === "string" ? value.trim().slice(0, max) : "";
}

export async function GET(request: Request) {
  const access = await requireChmPermission("operations.read");
  if (!access.ok) return NextResponse.json({ error: access.reason }, { status: access.status });
  const operationsPool = getOperationsPool();
  if (!operationsPool) return NextResponse.json({ error: "اتصال العمليات غير مهيأ في بيئة الاختبار." }, { status: 503 });
  const url = new URL(request.url);
  const search = (url.searchParams.get("q") ?? "").trim().slice(0, 120);
  const status = (url.searchParams.get("status") ?? "").trim().slice(0, 80);
  const limit = Math.min(100, Math.max(1, Number(url.searchParams.get("limit") ?? 50) || 50));
  const branchId = access.scope === "all_branches" ? null : access.profile.branch_id;
  try {
    const result = await operationsPool.query(
      `SELECT o.operation_id, o.operation_number, o.operation_type, o.status, o.priority,
              o.subject, o.summary, o.intake_channel, o.project_number, p.project_name,
              b.branch_name, o.due_at, o.created_at, o.updated_at
         FROM public.chm_operations o
         JOIN public.chm_branches b ON b.branch_id = o.branch_id
         LEFT JOIN public.chm_projects p ON p.project_number = o.project_number
        WHERE ($1::bigint IS NULL OR o.branch_id = $1)
          AND ($2::text = '' OR o.status = $2)
          AND ($3::text = '' OR o.operation_number ILIKE '%' || $3 || '%'
               OR o.subject ILIKE '%' || $3 || '%'
               OR COALESCE(o.project_number,'') ILIKE '%' || $3 || '%')
        ORDER BY o.created_at DESC
        LIMIT $4`,
      [branchId, status, search, limit]
    );
    return NextResponse.json({ operations: result.rows }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "تعذر تحميل سجل العمليات." }, { status: 500 });
  }
}

export async function POST(request: Request) {
  const access = await requireChmPermission("operations.create");
  if (!access.ok) return NextResponse.json({ error: access.reason }, { status: access.status });
  let body: JsonObject;
  try { body = objectValue(await request.json()); }
  catch { return NextResponse.json({ error: "صيغة الطلب غير صحيحة." }, { status: 400 }); }

  const source = objectValue(body.sourcePayload);
  const operationType = textValue(source["نوع العملية"], 100);
  const subject = textValue(source["الموضوع"], 500);
  const summary = textValue(source["ملخص العملية"], 8000);
  const priority = textValue(source["الأولوية"] || "عادية", 20);
  const projectNumber = textValue(source["رقم المشروع"], 80) || null;
  const dueAt = textValue(source["تاريخ الاستحقاق"], 20) || null;
  if (!operationType) {
    return NextResponse.json({ error: "نوع العملية حقل إلزامي." }, { status: 400 });
  }
  if (!subject || !summary) {
    return NextResponse.json({ error: "الموضوع وملخص العملية حقول إلزامية." }, { status: 400 });
  }
  if (source["حالة العملية"] && textValue(source["حالة العملية"],80) !== "جديدة") {
    return NextResponse.json({ error: "حالة العملية تُحدد تلقائياً عند التسجيل ولا يمكن تغييرها من نموذج الإدخال." }, { status: 400 });
  }
  if (source["رقم العملية"] || source["منفذ الإضافة"] || source["تاريخ الاضافة"] || source["منفذ الإغلاق"]) {
    return NextResponse.json({ error: "الحقول الإدارية تُنشأ تلقائياً ولا تقبل الإدخال اليدوي." }, { status: 400 });
  }
  if (!priorities.includes(priority as typeof priorities[number])) {
    return NextResponse.json({ error: "الأولوية يجب أن تكون عادية أو عاجلة." }, { status: 400 });
  }
  if (dueAt && !/^\d{4}-\d{2}-\d{2}$/.test(dueAt)) {
    return NextResponse.json({ error: "تاريخ الاستحقاق غير صحيح." }, { status: 400 });
  }

  const requestedBranch = Number(body.branchId);
  const branchId = access.scope === "all_branches" && Number.isSafeInteger(requestedBranch) && requestedBranch > 0
    ? requestedBranch : access.profile.branch_id;
  if (!branchId) return NextResponse.json({ error: "لا يوجد فرع مرتبط بالحساب." }, { status: 403 });

  const operationsPool = getOperationsPool();
  if (!operationsPool) return NextResponse.json({ error: "اتصال العمليات غير مهيأ في بيئة الاختبار." }, { status: 503 });
  const client = await operationsPool.connect();
  try {
    await client.query("BEGIN");
    const branch = await client.query(
      "SELECT branch_id, branch_name FROM public.chm_branches WHERE branch_id=$1 AND is_active=true",
      [branchId]
    );
    if (!branch.rows[0]) {
      await client.query("ROLLBACK");
      return NextResponse.json({ error: "الفرع المحدد غير نشط أو غير موجود." }, { status: 400 });
    }
    if (projectNumber) {
      const project = await client.query(
        "SELECT project_number, project_name, branch_name, project_officer, main_sector, sub_sector, unit_name, funder, project_type, agreement_number, agreement_name, contract_number, implementing_partner, address, community_type, start_date, end_date, project_status FROM public.chm_projects WHERE project_number=$1",
        [projectNumber]
      );
      if (!project.rows[0] || (access.scope !== "all_branches" && project.rows[0].branch_name !== access.profile.branch_name)) {
        await client.query("ROLLBACK");
        return NextResponse.json({ error: "المشروع غير موجود ضمن نطاق الفرع المسموح." }, { status: 400 });
      }
      const p = project.rows[0];
      source["اسم المشروع"] = p.project_name;
      source["الفرع"] = p.branch_name;
      source["ضابط المشروع"] = p.project_officer;
      source["القطاع الرئيسي"] = p.main_sector;
      source["القطاع الفرعي"] = p.sub_sector;
      source["الوحدة"] = p.unit_name;
      source["الممول"] = p.funder;
      source["نوع المشروع"] = p.project_type;
      source["رقم الاتفاقية"] = p.agreement_number;
      source["الاتفاقية"] = p.agreement_name;
      source["رقم العقد"] = p.contract_number;
      source["الشريك المنفذ"] = p.implementing_partner;
      source["العنوان"] = p.address;
      source["طبيعة المجتمع"] = p.community_type;
      source["تاريخ البدء"] = p.start_date;
      source["تاريخ الانتهاء"] = p.end_date;
      source["مرحلة المشروع"] = p.project_status;
    }
    source["الفرع"] = branch.rows[0].branch_name;
    source["حالة العملية"] = "جديدة";
    source["الأولوية"] = priority;
    source["رقم العملية"] = null;
    source["تاريخ الاضافة"] = new Date().toISOString();
    source["منفذ الإضافة"] = access.profile.display_name;
    const complainant = {
      "اسم مقدم العملية": source["اسم مقدم العملية"] ?? null,
      "الجنس": source["الجنس"] ?? null,
      "صفة مقدم العملية": source["صفة مقدم العملية"] ?? null,
      "رقم الهاتف": source["رقم الهاتف"] ?? null,
      "رقم الجوال": source["رقم الجوال"] ?? null,
      "البريد الاكتروني": source["البريد الاكتروني"] ?? null
    };
    const classification = {
      "التصنيف الرئيسي": source["التصنيف الرئيسي"] ?? null,
      "التصنيف الفرعي": source["التصنيف الفرعي"] ?? null,
      "التصنيف الفرعي الثاني": source["التصنيف الفرعي الثاني"] ?? null
    };
    const workflow = {
      "الإحالة للمعننين": source["الإحالة للمعننين"] ?? null,
      "المعني بالرد": source["المعني بالرد"] ?? null,
      "نص رد المعني": source["نص رد المعني"] ?? null,
      "حالة الرد": source["حالة الرد"] ?? null,
      "قرار الرد": source["قرار الرد"] ?? null,
      "نص الرد النهائي": source["نص الرد النهائي"] ?? null,
      "قنوات الرد على الشاكي": source["قنوات الرد على الشاكي"] ?? null
    };
    const inserted = await client.query(
      `INSERT INTO public.chm_operations
        (branch_id,project_number,operation_type,priority,intake_channel,subject,summary,
         sensitivity,complainant_data,classification_data,workflow_data,source_payload,
         created_by_profile,due_at)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9::jsonb,$10::jsonb,$11::jsonb,$12::jsonb,$13,$14::date)
       RETURNING operation_id,operation_number,operation_type,status,priority,subject,summary,project_number,created_at`,
      [branchId, projectNumber, operationType, priority, textValue(source["قناة الاستلام"],100) || null,
       subject, summary, textValue(source["درجة الحساسية"],80) || null,
       JSON.stringify(complainant), JSON.stringify(classification), JSON.stringify(workflow),
       JSON.stringify(source), access.profile.profile_id, dueAt]
    );
    const operation = inserted.rows[0];
    await client.query(
      `INSERT INTO public.chm_operation_events
        (operation_id,branch_id,actor_profile,action,after_data)
       VALUES ($1,$2,$3,'created',$4::jsonb)`,
      [operation.operation_id, branchId, access.profile.profile_id, JSON.stringify({
        operation_number: operation.operation_number, operation_type: operation.operation_type,
        status: operation.status, priority: operation.priority
      })]
    );
    await client.query("COMMIT");
    return NextResponse.json({ ok: true, operation }, { status: 201, headers: { "Cache-Control": "no-store" } });
  } catch {
    await client.query("ROLLBACK");
    return NextResponse.json({ error: "تعذر حفظ العملية. لم يتم اعتمادها." }, { status: 500 });
  } finally {
    client.release();
  }
}
