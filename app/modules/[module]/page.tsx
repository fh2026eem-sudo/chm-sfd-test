import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { requireChmPermission, type ChmPermission } from "@/lib/authorization";

// This page reads the request's authenticated session/cookies and must never be statically prerendered.
export const dynamic = "force-dynamic";

const modules = {
  operations: { title: "إدارة العمليات", description: "تسجيل ومراجعة الشكاوى والبلاغات والطلبات والمقترحات والاستعلامات والإطراءات، مع إدارة التكرار والإحالات والردود وسجل حركة العملية.", items: ["إدخال عملية جديدة", "سجل العمليات والبحث والفرز", "مراجعة واعتماد مدخل البيانات", "إعادة العملية للتصحيح", "ربط العملية المكررة بالعملية الرئيسة"] },
  "field-management": { title: "الإدارة الميدانية", description: "إدارة الأنشطة الميدانية والتوعية الأساسية والمتكررة، وبيانات اللجان وفريق المشروع والمخرجات والمرفقات.", items: ["بيانات المشروع المرجعية", "التوعية الأساسية والمتكررة", "حضور وغياب اللجنة المجتمعية", "حضور وغياب فريق المشروع", "توعية المستفيدين والملصقات والبرشورات"] },
  "complaint-boxes": { title: "صناديق الشكاوى ومحاضر الفتح", description: "إدارة دورة حياة الصندوق وربط كل محضر بالصندوق والمشروع والفرع، مع التحقق من المرفقات وتطابق أعداد الوثائق.", items: ["سجل صناديق الشكاوى", "تعليق الصندوق وحالته", "محاضر فتح الصناديق", "تفاصيل الوثائق والعمليات المقبولة", "التأخير والتنبيهات"] },
  reports: { title: "الإحصائيات والتقارير والتصدير", description: "تقارير تشغيلية وإدارية حسب الفرع والفترة والمشروع والقطاع ونوع العملية، مع التصدير بعد اكتمال مصدر البيانات.", items: ["لوحة المؤشرات", "تقارير العمليات", "تقارير الصناديق والمحاضر", "تقارير الأنشطة والمتابعة", "تصدير Excel وPDF"] },
  "corrective-actions": { title: "التحليل والإجراءات التصحيحية", description: "توثيق التحليل والأسباب والإجراءات والمسؤوليات والمواعيد ومتابعة التنفيذ والإغلاق.", items: ["تحليل المشكلة والسبب الجذري", "الإجراء التصحيحي", "المسؤول والموعد المستهدف", "متابعة التنفيذ", "التحقق والإغلاق"] },
  "monitoring-evaluation": { title: "إدارة المتابعة والتقييم", description: "متابعة المشاريع والزيارات الميدانية ونتائجها وتوصياتها وخطط المتابعة، مستقلة عن سجل حركة العملية.", items: ["البحث عن المشروع", "تسجيل زيارة من تاريخ إلى تاريخ", "فريق وهدف المتابعة", "النتائج والتوصيات", "المرفقات وخطة المتابعة"] },
  inventory: { title: "إدارة المخزون", description: "إدارة الأصناف والأرصدة وحركات الاستلام والصرف وطلبات المخزون واعتمادها حسب الفرع والصلاحية.", items: ["دليل الأصناف", "أرصدة المخزون", "حركات الاستلام والصرف", "طلبات المخزون", "المراجعة والاعتماد"] },
  alerts: { title: "التنبيهات والتأخير", description: "متابعة المواعيد المستحقة والتأخيرات التشغيلية، مع تنبيهات مرتبطة بالعملية أو الصندوق أو المحضر أو المتابعة.", items: ["عمليات متأخرة عن الرد", "عمليات قيد المعالجة", "تأخر فتح الصناديق", "تأخر تسليم المحاضر", "متابعة الإجراءات المستحقة"] },
  users: { title: "إدارة المستخدمين والصلاحيات", description: "إدارة الحسابات والأدوار والصلاحيات مع نطاق فرع واحد لكل حساب، وإجراءات إيقاف الحسابات وسجل التدقيق.", items: ["إنشاء حساب مستخدم", "ربط الحساب بفرع واحد", "إدارة مدخلي البيانات", "الأدوار والصلاحيات", "إيقاف الحساب وسجل النشاط"] },
  settings: { title: "إعدادات النظام والبيانات المرجعية", description: "إدارة الفروع والمشاريع والمواقع والتصنيفات والبيانات المرجعية وقواعد النظام.", items: ["الفروع العشرة النشطة في سجل الفروع", "مرجع المشاريع", "مرجع المواقع", "مرجع التصنيفات", "إعدادات النظام وسجل الاستيراد"] }
} as const;

export function generateStaticParams() {
  return Object.keys(modules).map(module => ({ module }));
}

const modulePermissions: Record<keyof typeof modules, ChmPermission> = {
  operations: "operations.read",
  "field-management": "field_management.read",
  "complaint-boxes": "complaint_boxes.read",
  reports: "reports.read",
  "corrective-actions": "operations.read",
  "monitoring-evaluation": "monitoring_evaluation.read",
  inventory: "inventory.read",
  alerts: "operations.read",
  users: "users.read",
  settings: "branches.read"
};

export default async function ModulePage({ params }: { params: Promise<{ module: string }> }) {
  const { module } = await params;
  const item = modules[module as keyof typeof modules];
  if (!item) notFound();

  const access = await requireChmPermission(modulePermissions[module as keyof typeof modules]);
  if (!access.ok) {
    if (access.status === 401) redirect("/auth/sign-in");
    if (access.status === 403) redirect("/?error=module_access_denied");
    redirect("/auth/sign-in?error=account_access");
  }

  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark">CH</div><div><strong>CHM-SFD</strong><small>نظام إدارة الشكاوى</small></div></div>
      <div className="nav-title">التنقل</div>
      <Link className="nav-item" href="/">لوحة المعلومات</Link>
      <div className="sidebar-note">بيئة اختبار غير إنتاجية — لا توجد عمليات تشغيلية متاحة من هذه الصفحة بعد.</div>
    </aside>
    <main className="main">
      <header className="topbar"><div><strong>مساحة العمل</strong><br/><small>CHM-SFD V11.2 — TEST</small></div><Link className="user-chip" href="/">العودة إلى لوحة المعلومات</Link></header>
      <section className="content">
        <div className="page-heading"><div><h1>{item.title}</h1><p>{item.description}</p></div><span className="env-pill">وحدة قيد البناء</span></div>
        <section className="panel"><h2>النطاق الوظيفي المعتمد</h2><ul>{item.items.map(entry => <li key={entry}>{entry}</li>)}</ul></section>
        <section className="panel"><h2>حالة الوحدة</h2><p>تم إنشاء مسار الصفحة وربطه بالتنقل حتى لا يبقى الخيار معطلاً. لكن لم يتم تفعيل إدخال البيانات أو تعديلها أو حذفها في هذه الوحدة بعد. لن نعرض نماذج وهمية أو رسالة نجاح غير مرتبطة بقاعدة البيانات.</p><div className="notice">قبل تفعيل التشغيل: يلزم استكمال مطابقة حقول ملف قاعدة التشغيل، ومسارات API، وصلاحيات الفرع والدور، وسجل التدقيق، واختبارات القبول. لا توجد بيانات تشغيلية محمّلة في قاعدة الاختبار حالياً.</div></section>
        <div className="footer"><Link href="/">العودة إلى لوحة المعلومات</Link></div>
      </section>
    </main>
  </div>;
}
