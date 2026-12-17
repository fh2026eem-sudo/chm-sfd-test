import SignOutButton from "@/components/auth/sign-out-button";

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

const metrics = [
  { label: "المشاريع", value: "—", note: "بانتظار ربط واستيراد مرجع المشاريع" },
  { label: "الأنشطة الميدانية", value: "—", note: "لم يتم تحميل سجلات التشغيل" },
  { label: "صناديق الشكاوى", value: "—", note: "لم يتم تحميل سجلات التشغيل" },
  { label: "محاضر الفتح", value: "—", note: "لم يتم تحميل سجلات التشغيل" }
];

export default function HomePage() {
  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark">CH</div><div><strong>CHM-SFD</strong><small>نظام إدارة الشكاوى</small></div></div>
      <div className="nav-title">القائمة الرئيسية</div>
      <a className="nav-item active" href="/">لوحة المعلومات</a>
      {modules.map(item => <a className="nav-item" href={`/modules/${item.slug}`} key={item.slug}>{item.title}</a>)}
      <div className="sidebar-note">نسخة اختبار غير إنتاجية. صفحات الوحدات أصبحت قابلة للفتح، لكن وظائف البيانات والحفظ لا تُعد مفعّلة حتى اكتمال واجهات API والصلاحيات واختبارات القبول.</div>
    </aside>
    <main className="main">
      <header className="topbar"><div><strong>مساحة العمل</strong><br/><small>إدارة الشكاوى والمساءلة المجتمعية</small></div><div className="topbar-actions"><div className="user-chip">بيئة الاختبار — TEST</div><SignOutButton /></div></header>
      <section className="content">
        <div className="page-heading"><div><h1>لوحة المعلومات</h1><p>نظرة عامة على الإدارات والوحدات العشر المعتمدة لنظام CHM-SFD V11.2.</p></div><span className="env-pill">بيئة اختبار غير إنتاجية</span></div>
        <div className="cards">{metrics.map(item=><article className="metric" key={item.label}><div className="metric-label">{item.label}</div><div className="metric-value">{item.value}</div><div className="metric-foot">{item.note}</div></article>)}</div>
        <section className="panel"><h2>الإدارات والوحدات الرئيسية</h2><p>تظهر هنا الوحدات المعتمدة. يمكنك فتح صفحة كل وحدة من القائمة أو البطاقات. حالة «قيد البناء» تعني أن الصفحة التعريفية متاحة وأن وظائف التشغيل الفعلية ما زالت تحتاج استكمال الربط والاختبار.</p>
          <div className="quick-grid">{modules.map(item=><a className="quick-link" href={`/modules/${item.slug}`} key={item.slug}><strong>{item.title}</strong><span>{item.detail}</span><small>{item.state} ← فتح الوحدة</small></a>)}</div>
          <div className="notice">تنبيه: الأرقام المعروضة كشرطة (—) تعني أن البيانات لم تُحمّل بعد، ولا تمثل أصفاراً أو نتائج تشغيلية. لم يتم استيراد بيانات المشاريع أو الشكاوى إلى قاعدة الاختبار.</div>
        </section>
        <section className="panel"><h2>حالة الربط التقني</h2><p>مسار فحص قاعدة البيانات للقراءة فقط: <code>/api/health</code>. لا يعرض بيانات اعتماد أو معلومات اتصال حساسة.</p></section>
        <div className="footer">CHM-SFD V11.2 · بيئة الاختبار · لا تعتبر هذه الواجهة اعتماداً تشغيلياً أو إطلاقاً للإنتاج</div>
      </section>
    </main>
  </div>;
}
