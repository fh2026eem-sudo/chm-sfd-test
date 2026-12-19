import { redirect } from "next/navigation";
import { requireChmPermission } from "@/lib/authorization";
import ReferenceImportForm from "./reference-import-form";

export const dynamic = "force-dynamic";

export default async function ReferenceImportPage() {
  const access = await requireChmPermission("branches.manage");
  if (!access.ok) redirect("/");
  return <main className="mx-auto max-w-3xl space-y-6 p-6" dir="rtl">
    <header className="space-y-2">
      <p className="text-sm text-teal-700">CHM-SFD V11.2 — بيئة الاختبار</p>
      <h1 className="text-2xl font-bold">استيراد البيانات المرجعية</h1>
      <p className="text-slate-600">ارفع ملفات CSV المصدّرة من أوراق مرجع المشاريع ومرجع المواقع ومرجع التصنيفات في ملف قاعدة التشغيل المحدث.</p>
    </header>
    <div className="rounded-xl border border-amber-300 bg-amber-50 p-4 text-sm text-amber-900">
      قبل الرفع: صدّر كل ورقة على حدة بصيغة CSV UTF-8، ولا ترفع المصنف كاملاً أو أي ورقة تشغيلية تحتوي بيانات مستفيدين أو شكاوى.
    </div>
    <ReferenceImportForm />
  </main>;
}
