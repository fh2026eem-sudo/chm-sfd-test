import { NextResponse } from "next/server";
import { requireChmPermission } from "@/lib/authorization";
import { getReferenceImportPool } from "@/lib/reference-import-db";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type CsvRow = Record<string, string>;

function parseCsv(text: string): CsvRow[] {
  const input = text.replace(/^\uFEFF/, "");
  const rows: string[][] = [];
  let row: string[] = [];
  let cell = "";
  let quoted = false;
  for (let i = 0; i < input.length; i++) {
    const ch = input[i];
    if (quoted) {
      if (ch === '"' && input[i + 1] === '"') { cell += '"'; i++; }
      else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"' && cell.length === 0) quoted = true;
    else if (ch === ",") { row.push(cell); cell = ""; }
    else if (ch === "\n") { row.push(cell.replace(/\r$/, "")); rows.push(row); row = []; cell = ""; }
    else cell += ch;
  }
  row.push(cell.replace(/\r$/, ""));
  if (row.some(v => v.length)) rows.push(row);
  if (rows.length < 2) return [];
  const headers = rows[0].map(h => h.trim());
  return rows.slice(1).filter(r => r.some(v => v.trim() !== "")).map(r =>
    Object.fromEntries(headers.map((h, i) => [h, (r[i] ?? "").trim()]))
  );
}

function required(row: CsvRow, key: string) {
  const value = row[key]?.trim();
  if (!value) throw new Error(`Missing required value: ${key}`);
  return value;
}
function optional(row: CsvRow, key: string) { return row[key]?.trim() || null; }
function dateValue(value: string | null) {
  if (!value) return null;
  const match = value.match(/^(\d{4}-\d{2}-\d{2})/);
  return match?.[1] ?? null;
}
function numeric(value: string | null) {
  if (!value) return null;
  const n = Number(value.replace(/,/g, ""));
  return Number.isFinite(n) ? n : null;
}
function dedupe<T>(rows: T[], key: (r: T) => string) {
  const map = new Map<string, T>();
  for (const row of rows) map.set(key(row), row);
  return [...map.values()];
}

export async function POST(request: Request) {
  const access = await requireChmPermission("branches.manage");
  if (!access.ok) return NextResponse.json({ error: access.reason }, { status: access.status, headers: { "Cache-Control": "no-store" } });
  // Reference imports modify shared, cross-branch master data. A branch-scoped
  // manager must never be able to import data for every branch.
  if (access.scope !== "all_branches") {
    return NextResponse.json({ error: "global_scope_required" }, { status: 403, headers: { "Cache-Control": "no-store" } });
  }

  // Reference writes use a dedicated least-privilege connection, separate from the app read-only connection.
  const importPool = getReferenceImportPool();
  if (!importPool) {
    return NextResponse.json({ error: "استيراد المراجع غير مهيأ في بيئة الاختبار." }, { status: 503 });
  }
  const permissions = await importPool.query(`
    SELECT
      has_table_privilege(current_user, 'public.chm_projects', 'INSERT') AS projects_insert,
      has_table_privilege(current_user, 'public.chm_projects', 'UPDATE') AS projects_update,
      has_table_privilege(current_user, 'public.chm_reference_locations', 'INSERT') AS locations_insert,
      has_table_privilege(current_user, 'public.chm_reference_categories', 'INSERT') AS categories_insert,
      has_table_privilege(current_user, 'public.chm_reference_import_batches', 'INSERT') AS batches_insert
  `);
  const writeAccess = permissions.rows[0];
  if (!writeAccess || !Object.values(writeAccess).every(Boolean)) {
    return NextResponse.json(
      { error: "الاستيراد متوقف بأمان: اتصال قاعدة الاختبار الحالي للقراءة فقط. لم يتم رفع الملف أو تنفيذ أي كتابة." },
      { status: 503 }
    );
  }

  const form = await request.formData();
  const kind = String(form.get("kind") ?? "");
  const file = form.get("file");
  if (!["projects", "locations", "categories"].includes(kind) || !(file instanceof File)) {
    return NextResponse.json({ error: "Provide kind and a CSV file." }, { status: 400 });
  }
  if (file.size < 1 || file.size > 4 * 1024 * 1024) {
    return NextResponse.json({ error: "CSV file must be between 1 byte and 4 MB." }, { status: 413 });
  }

  const csv = parseCsv(await file.text());
  if (!csv.length) return NextResponse.json({ error: "The CSV file contains no data rows." }, { status: 400 });

  const client = await importPool.connect();
  let imported = 0;
  let skipped = 0;
  try {
    await client.query("BEGIN");
    if (kind === "projects") {
      const rows = csv.map(row => {
        const project_number = required(row, "رقم المشروع");
        const project_name = required(row, "اسم المشروع");
        const payload = row;
        return {
          project_number, project_name,
          project_type: optional(row, "نوع المشروع"),
          project_status: optional(row, "حالة المشروع"),
          branch_name: optional(row, "الفرع"),
          project_officer: optional(row, "ضابط المشروع"),
          main_sector: optional(row, "القطاع الرئيسي"),
          sub_sector: optional(row, "القطاع الفرعي"),
          unit_name: optional(row, "الوحدة"),
          funder: optional(row, "الممول"),
          agreement_number: optional(row, "رقم الاتفاقية") ?? optional(row, "الاتفاقية"),
          agreement_name: optional(row, "اسم الاتفاقية"),
          address: optional(row, "الموقع"),
          community_type: optional(row, "طبيعة المشروع"),
          start_date: dateValue(optional(row, "تاريخ البدء")),
          end_date: dateValue(optional(row, "تاريخ الانتهاء")),
          completion_pct: numeric(optional(row, "الانجاز المادي")),
          source_payload: payload
        };
      });
      const unique = dedupe(rows, r => r.project_number);
      skipped += rows.length - unique.length;
      for (let i = 0; i < unique.length; i += 250) {
        const chunk = unique.slice(i, i + 250);
        const result = await client.query(
          `INSERT INTO public.chm_projects
            (project_number,project_name,project_type,project_status,branch_name,project_officer,main_sector,sub_sector,unit_name,funder,agreement_number,agreement_name,address,community_type,start_date,end_date,completion_pct,source_payload,source_updated_at,updated_at)
           SELECT x.project_number,x.project_name,x.project_type,x.project_status,x.branch_name,x.project_officer,x.main_sector,x.sub_sector,x.unit_name,x.funder,x.agreement_number,x.agreement_name,x.address,x.community_type,
             x.start_date::date,
             x.end_date::date,
             x.completion_pct,x.source_payload,now(),now()
           FROM jsonb_to_recordset($1::jsonb) AS x(
             project_number text,project_name text,project_type text,project_status text,branch_name text,project_officer text,main_sector text,sub_sector text,unit_name text,funder text,agreement_number text,agreement_name text,address text,community_type text,start_date text,end_date text,completion_pct numeric,source_payload jsonb
           )
           ON CONFLICT (project_number) DO UPDATE SET
             project_name=EXCLUDED.project_name,project_type=EXCLUDED.project_type,project_status=EXCLUDED.project_status,branch_name=EXCLUDED.branch_name,project_officer=EXCLUDED.project_officer,main_sector=EXCLUDED.main_sector,sub_sector=EXCLUDED.sub_sector,unit_name=EXCLUDED.unit_name,funder=EXCLUDED.funder,agreement_number=EXCLUDED.agreement_number,agreement_name=EXCLUDED.agreement_name,address=EXCLUDED.address,community_type=EXCLUDED.community_type,start_date=EXCLUDED.start_date,end_date=EXCLUDED.end_date,completion_pct=EXCLUDED.completion_pct,source_payload=EXCLUDED.source_payload,source_updated_at=now(),updated_at=now()`,
          [JSON.stringify(chunk)]
        );
        imported += result.rowCount ?? 0;
      }
    } else if (kind === "locations") {
      const rows = csv.map(row => ({
        governorate: required(row, "المحافظة"),
        district: optional(row, "المديرية"),
        subdistrict: optional(row, "العزلة"),
        village_or_neighborhood: optional(row, "القرية/الحي")
      }));
      const unique = dedupe(rows, r => JSON.stringify([r.governorate,r.district,r.subdistrict,r.village_or_neighborhood]));
      skipped += rows.length - unique.length;
      for (let i = 0; i < unique.length; i += 500) {
        const result = await client.query(
          `INSERT INTO public.chm_reference_locations(governorate,district,subdistrict,village_or_neighborhood)
           SELECT x.governorate,x.district,x.subdistrict,x.village_or_neighborhood
           FROM jsonb_to_recordset($1::jsonb) AS x(governorate text,district text,subdistrict text,village_or_neighborhood text)
           ON CONFLICT (governorate,district,subdistrict,village_or_neighborhood) DO NOTHING`,
          [JSON.stringify(unique.slice(i,i+500))]
        );
        imported += result.rowCount ?? 0;
      }
    } else {
      const rows = csv.map(row => ({
        main_category: optional(row, "التصنيف الرئيسي"),
        sub_category: optional(row, "التصنيف الفرعي"),
        sub_category_2: optional(row, "التصنيف الفرعي الثاني")
      }));
      const unique = dedupe(rows, r => JSON.stringify([r.main_category,r.sub_category,r.sub_category_2]));
      skipped += rows.length - unique.length;
      for (let i = 0; i < unique.length; i += 500) {
        const result = await client.query(
          `INSERT INTO public.chm_reference_categories(main_category,sub_category,sub_category_2)
           SELECT x.main_category,x.sub_category,x.sub_category_2
           FROM jsonb_to_recordset($1::jsonb) AS x(main_category text,sub_category text,sub_category_2 text)
           ON CONFLICT (main_category,sub_category,sub_category_2) DO NOTHING`,
          [JSON.stringify(unique.slice(i,i+500))]
        );
        imported += result.rowCount ?? 0;
      }
    }

    await client.query(
      `INSERT INTO public.chm_reference_import_batches(kind,source_filename,imported_count,skipped_count,error_count,initiated_by,summary)
       VALUES ($1,$2,$3,$4,0,$5,$6::jsonb)`,
      [kind,file.name,imported,skipped,access.userId,JSON.stringify({ submittedRows: csv.length })]
    );
    await client.query("COMMIT");
    return NextResponse.json({ ok: true, kind, submitted: csv.length, imported, skipped, message: "Reference import committed." }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    await client.query("ROLLBACK");
    // Do not expose SQL, constraint, or connection details to the caller.
    return NextResponse.json({ error: "REFERENCE_IMPORT_FAILED" }, { status: 400, headers: { "Cache-Control": "no-store" } });
  } finally {
    client.release();
  }
}
