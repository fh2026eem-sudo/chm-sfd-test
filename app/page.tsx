import SignOutButton from "@/components/auth/sign-out-button";
import { redirect } from "next/navigation";
import { getChmAccess } from "@/lib/authorization";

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
  const access = await getChmAccess();
  if (!access.ok) {
    if (access.status === 401) redirect("/auth/sign-in");
    redirect("/auth/sign-in?error=account_access");
  }

  const profile = access.profile;
  const permissions = (profile.permissions ?? {}) as Record<string, unknown>;
  const isGlobalAdmin =
    profile.role_key === "system_admin" &&
    permissions.scope === "all_branches";
  const branchFilter = isGlobalAdmin ? null : profile.branch_name;

  const countResult = await access.pool.query(
    `SELECT
       (SELECT count(*)::int FROM public.chm_projects p
         WHERE ($1::text IS NULL OR p.branch_name = $1)) AS projects,
       (SELECT count(*)::int FROM public.chm_reference_locations) AS locations,
       (SELECT count(*)::int FROM public.chm_reference_categories) AS categories,
       (SELECT count(*)::int FROM public.chm_field_activities a
         WHERE ($1::text IS NULL OR a.branch_name = $1)) AS field_activities,
       (SELECT count(*)::int
          FROM public.chm_complaint_boxes b
          JOIN public.chm_projects p ON p.project_number = b.project_number
         WHERE ($1::text IS NULL OR p.branch_name = $1)) AS complaint_boxes,
       (SELECT count(*)::int
          FROM public.chm_box_opening_minutes m
          JOIN public.chm_complaint_boxes b ON b.box_no = m.box_no
          JOIN public.chm_projects p ON p.project_number = b.project_number
         WHERE ($1::text IS NULL OR p.branch_name = $1)) AS opening_minutes`,
    [branchFilter]
  );
  const counts = countResult.rows[0] ?? {
    projects: 0, locations: 0, categories: 0,
    field_activities: 0, complaint_boxes: 0, opening_minutes: 0
  };

  const metrics = [
    { label: "المشاريع", value: counts.projects.toLocaleString("en-US"), note: isGlobalAdmin ? "سجلات مرجع المشاريع — جميع الفروع" : "سجلات مرجع المشاريع — فرعك" },
    { label: "المواقع", value: counts.locations.toLocaleString("en-US"), note: "مرجع المواقع المشترك" },
    { label: "التصنيفات", value: counts.categories.toLocaleString("en-US"), note: "مرجع التصنيفات المشترك" },
    { label: "الأنشطة الميدانية", value: counts.field_activities.toLocaleString("en-US"), note: "سجلات نطاق الفرع" },
    { label: "صناديق الشكاوى", value: counts.complaint_boxes.toLocaleString("en-US"), note: "سجلات نطاق الفرع" },
    { label: "محاضر الفتح", value: counts.opening_minutes.toLocaleString("en-US"), note: "سجلات نطاق الفرع" }
  ];

  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark">CH</div><div><strong>CHM-SFD</strong><small>نظام إدارة الشكاوى</small></div></div>
      <div className="nav-title">القائمة الرئيسية</div>
      <a className="nav-item active" href="/">لوحة المعلومات</a>
      {modules.map(item => <a className="nav-item" href={`/modules/${item.slug}`} key={item.slug}>{item.title}</a>)}
      <a className="nav-item" href="/admin/reference-import">استيراد البيانات المرجعية</a>
      <div className="sidebar-note">نسخة اختبار غير إنتاجية. صفحات الوحدات تعريفية حتى اكتمال واجهات API والصلاحيات واختبارات القبول.</div>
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
          <p>الحساب: <strong>{profile.display_name || profile.email}</strong></p>
          <p>حالة ملف الصلاحيات: <strong>نشط</strong></p>
          <p>الفرع: <strong>{profile.branch_name}</strong> — الدور: <strong>{profile.role_key === "system_admin" ? "مدير النظام" : profile.role_key}</strong></p>
          <p>نطاق عرض لوحة المعلومات: <strong>{isGlobalAdmin ? "جميع الفروع (مدير النظام)" : "الفرع المرتبط بالحساب فقط"}</strong></p>
          <div className="notice">تم تطبيق نطاق الفرع على مؤشرات المشاريع والأنشطة والصناديق والمحاضر. المواقع والتصنيفات مراجع مشتركة. هذا لا يعني أن الوحدات أصبحت تشغيلية؛ ما زال ربط واجهات كل وحدة واختبارها مطلوباً.</div>
          <p>واجهة فحص الجاهزية المحمية: <code>/api/readiness</code>. فحص قاعدة البيانات: <code>/api/health</code>.</p>
        </section>
        <div className="footer">CHM-SFD V11.2 · بيئة الاختبار · لا تعتبر هذه الواجهة اعتماداً تشغيلياً أو إطلاقاً للإنتاج</div>
      </section>
    </main>
  </div>;
}
