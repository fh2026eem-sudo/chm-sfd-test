import SignOutButton from "@/components/auth/sign-out-button";
import { redirect } from "next/navigation";
import { auth } from "@/lib/auth/server";
import { getDbPool } from "@/lib/db";

export const dynamic = "force-dynamic";

const modules = [
  { slug: "operations", title: "إدارة العمليات", detail: "تسجيل الشكاوى والبلاغات والطلبات والمقترحات والاستعلامات والإطراءات، ومتابعة الإحالات والردود.", state: "قيد البناء" },
  { slug: "field-management", title: "الإدارة الميدانية", detail: "الأنشطة الميدانية والتوعية الأساسية والمتكررة والحضور والغياب ومخرجات التوعية.", state: "قيد البناء" },
  { slug: "complaint-boxes", title: "صناديق الشكاوى ومحاضر الفتح", detail: "سجل الصناديق وحالاتها ومحاضر الفتح والوثائق المقبولة والمرفوضة والتنبيهات.", state: "قيد البناء" },
  { slug: "reports", title: "الإحصائيات والتقارير والتصدير", detail: "المؤشرات والتقارير الدورية والتصفية حسب الفرع والفترة والتصدير.", state: "قيد البناء" },
  { slug: "corrective-actions", title: "التحليل والإجراءات التصحيحية", detail: "تحليل الاتجاهات والأسباب والإجراءات والمسؤوليات ومتابعة الإغلاق.", state: "قيد البناء" },
  { slug: "monitoring-evaluation", title: "إدارة المتابعة والتقييم", detail: "متابعة المشاريع والزيارات والأهداف والنتائج والتوصيات وخطط المتابعة.", state: "قيد البناء" },
  { slug: "inventory", title: "إدارة المخزون", detail: "الأصناف والأرصدة وحركات الصرف والاستلام وطلبات المخزون واعتمادها.", state: "قيد البناء" },
  { slug: "alerts", title: "التنبيهات والتأخير", detail: "التنبيه بمواعيد الاستحقاق وتأخير المعالجة وفتح الصناديق وتسليم المحاضر.", state: "قيد البناء" },
  { slug: "users", title: "إدارة المستخدمين والصلاحيات", detail: "حساب مستقل لكل مستخدم ضمن فرع واحد، والأدوار والصلاحيات وسجل النشاط.", state: "قيد البناء" },
  { slug: "settings", title: "إعدادات النظام والبيانات المرجعية", detail: "الفروع والمشاريع والمواقع والتصنيفات والبيانات المرجعية وإعدادات التشغيل.", state: "قيد البناء" }
];

export default async function HomePage() {
  const { data: session, error: sessionError } = await auth.getSession();
  if (sessionError || !session?.user?.id) redirect("/auth/sign-in");
  const pool = getDbPool();
  let counts = { projects: 0, locations: 0, categories: 0, field_activities: 0, complaint_boxes: 0, opening_minutes: 0 };
  let profile: { email: string; display_name: string | null; branch_id: number | null; branch_name: string | null; role_key: string | null; account_status: string } | null = null;
  if (pool && session?.user) {
    const [countResult, profileResult] = await Promise.all([
      pool.query("SELECT (SELECT count(*)::int FROM public.chm_projects) AS projects, (SELECT count(*)::int FROM public.chm_reference_locations) AS locations, (SELECT count(*)::int FROM public.chm_reference_categories) AS categories, (SELECT count(*)::int FROM public.chm_field_activities) AS field_activities, (SELECT count(*)::int FROM public.chm_complaint_boxes) AS complaint_boxes, (SELECT count(*)::int FROM public.chm_box_opening_minutes) AS opening_minutes"),
      pool.query("SELECT p.email, p.display_name, p.branch_id, b.branch_name, p.role_key, p.account_status FROM public.chm_user_profiles p LEFT JOIN public.chm_branches b ON b.branch_id = p.branch_id WHERE p.auth_user_id = $1 LIMIT 1", [session.user.id])
    ]);
    counts = countResult.rows[0] ?? counts;
    profile = profileResult.rows[0] ?? null;
  }
  const metrics = [
    { label: "المشاريع", value: counts.projects.toLocaleString("en-US"), note: "سجلات مرجع المشاريع" },
    { label: "المواقع", value: counts.locations.toLocaleString("en-US"), note: "سجلات مرجع المواقع" },
    { label: "التصنيفات", value: counts.categories.toLocaleString("en-US"), note: "سجلات مرجع التصنيفات" },
    { label: "الأنشطة الميدانية", value: counts.field_activities.toLocaleString("en-US"), note: "سجلات تشغيلية" },
    { label: "صناديق الشكاوى", value: counts.complaint_boxes.toLocaleString("en-US"), note: "سجلات تشغيلية" },
    { label: "محاضر الفتح", value: counts.opening_minutes.toLocaleString("en-US"), note: "سجلات تشغيلية" }
  ];
  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark">CH</div><div><strong>CHM-SFD</strong><small>نظام إدارة الشكاوى</small></div></div>
      <div className="nav-title">القائمة الرئيسية</div>
      <a className="nav-item active" href="/">لوحة المعلومات</a>
      {modules.map(item => <a className="nav-item" href={`/modules/${item.slug}`} key={item.slug}>{item.title}</a>)}
      <a className="nav-item" href="/admin/reference-import">استيراد البيانات المرجعية</a><div className="sidebar-note">نسخة اختبار غير إنتاجية. صفحات الوحدات تعريفية حتى اكتمال واجهات API والصلاحيات واختبارات القبول.</div>
    </aside>
    <main className="main">
      <header className="topbar"><div><strong>مساحة العمل</strong><br/><small>إدارة الشكاوى والمساءلة المجتمعية</small></div><div className="topbar-actions"><div className="user-chip">بيئة الاختبار — TEST</div><SignOutButton /></div></header>
      <section className="content">
        <div className="page-heading"><div><h1>لوحة المعلومات</h1><p>نظرة عامة على الإدارات والوحدات العشر المعتمدة لنظام CHM-SFD V11.2.</p></div><span className="env-pill">بيئة اختبار غير إنتاجية</span></div>
        <div className="cards">{metrics.map(item=><article className="metric" key={item.label}><div className="metric-label">{item.label}</div><div className="metric-value">{item.value}</div><div className="metric-foot">{item.note}</div></article>)}</div>
        <section className="panel"><h2>الإدارات والوحدات الرئيسية</h2><p>تظهر هنا الوحدات المعتمدة. يمكنك فتح صفحة كل وحدة من القائمة أو البطاقات. حالة «قيد البناء» تعني أن الصفحة التعريفية متاحة وأن وظائف التشغيل الفعلية ما زالت تحتاج استكمال الربط والاختبار.</p>
          <div className="quick-grid">{modules.map(item=><a className="quick-link" href={`/modules/${item.slug}`} key={item.slug}><strong>{item.title}</strong><span>{item.detail}</span><small>{item.state} ← فتح الوحدة</small></a>)}</div>
          <div className="notice">تنبيه: أعداد المراجع تعرض السجلات الموجودة فعلياً في قاعدة الاختبار. لا توجد حتى الآن سجلات تشغيلية فعلية للعمليات أو الأنشطة أو الصناديق أو المحاضر؛ لا تستخدم بيانات تجريبية على أنها بيانات المؤسسة الحقيقية.</div>
        </section>
        <section className="panel"><h2>حالة الحساب والصلاحيات</h2>
          {profile ? <><p>الحساب: <strong>{profile.display_name || profile.email}</strong></p><p>حالة ملف الصلاحيات: <strong>{profile.account_status === "active" ? "نشط" : profile.account_status}</strong></p><p>الفرع: <strong>{profile.branch_name || "غير محدد"}</strong> — الدور: <strong>{profile.role_key === "system_admin" ? "مدير النظام" : profile.role_key || "غير محدد"}</strong></p><div className="notice">تم تفعيل ملف مدير النظام بنطاق جميع الفروع في قاعدة الاختبار. هذا لا يعني أن كل الوحدات أصبحت تشغيلية؛ ما زال ربط واجهات كل وحدة واختبارها مطلوباً.</div></> : <p>لم يتم العثور على ملف صلاحيات مرتبط بالحساب بعد.</p>}
          <p>واجهة فحص الجاهزية المحمية: <code>/api/readiness</code>. فحص قاعدة البيانات: <code>/api/health</code>.</p>
        </section>
        <div className="footer">CHM-SFD V11.2 · بيئة الاختبار · لا تعتبر هذه الواجهة اعتماداً تشغيلياً أو إطلاقاً للإنتاج</div>
      </section>
    </main>
  </div>;
}
