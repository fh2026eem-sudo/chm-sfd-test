"use client";

import { useState } from "react";

type Kind = "projects" | "locations" | "categories";
const labels: Record<Kind,string> = {
  projects: "مرجع المشاريع",
  locations: "مرجع المواقع",
  categories: "مرجع التصنيفات"
};

export default function ReferenceImportForm() {
  const [files, setFiles] = useState<Partial<Record<Kind,File>>>({});
  const [busy, setBusy] = useState<Kind | null>(null);
  const [messages, setMessages] = useState<Partial<Record<Kind,string>>>({});
  async function upload(kind: Kind) {
    const file = files[kind];
    if (!file) {
      setMessages(v => ({...v,[kind]:"اختر ملف CSV أولاً."}));
      return;
    }
    setBusy(kind);
    setMessages(v => ({...v,[kind]:"جارٍ التحقق والاستيراد…"}));
    try {
      const body = new FormData();
      body.set("kind",kind);
      body.set("file",file);
      const response = await fetch("/api/admin/reference-import",{method:"POST",body,credentials:"same-origin"});
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || "تعذر إكمال الاستيراد.");
      setMessages(v => ({...v,[kind]:`اكتمل: ${result.imported} سجل مستورد، ${result.skipped} مكرر تم تجاوزه من أصل ${result.submitted}.`}));
    } catch (error) {
      setMessages(v => ({...v,[kind]:error instanceof Error ? error.message : "حدث خطأ أثناء الاستيراد."}));
    } finally {
      setBusy(null);
    }
  }
  const items: Kind[] = ["projects","locations","categories"];
  return <div className="space-y-4">
    {items.map(kind => <section key={kind} className="rounded-xl border border-slate-200 bg-white p-4 space-y-3">
      <h2 className="font-semibold">{labels[kind]}</h2>
      <input type="file" accept=".csv,text/csv" onChange={e=>setFiles(v=>({...v,[kind]:e.target.files?.[0]}))} className="block w-full text-sm"/>
      <button type="button" disabled={busy!==null} onClick={()=>upload(kind)} className="rounded-lg bg-teal-700 px-4 py-2 text-white disabled:opacity-50">
        {busy===kind ? "جارٍ الاستيراد…" : `استيراد ${labels[kind]}`}
      </button>
      {messages[kind] && <p role="status" className="text-sm text-slate-700">{messages[kind]}</p>}
    </section>)}
    <p className="text-sm text-slate-600">يتم الاستيراد إلى بيئة الاختبار فقط. العملية قابلة لإعادة التشغيل دون إنشاء نسخ مكررة؛ ويتم الاحتفاظ بكل حقول المشروع الأصلية في بيانات المصدر.</p>
  </div>;
}
