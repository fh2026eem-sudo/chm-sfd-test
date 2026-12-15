import SignOutButton from "@/components/auth/sign-out-button";

const metrics = [
  { label: "المشاريع", value: "—", note: "بانتظار تفعيل مصدر البيانات" },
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
      <a className="nav-item" href="#projects">إدارة المشاريع</a>
      <a className="nav-item" href="#field">الإدارة الميدانية</a>
      <a className="nav-item" href="#boxes">صناديق الشكاوى</a>
      <a className="nav-item" href="#minutes">محاضر فتح الصناديق</a>
      <a className="nav-item" href="#reports">التقارير والمتابعة</a>
      <div className="sidebar-note">نسخة تأسيسية للاختبار. وظائف الإدخال والتعديل غير مفعّلة إلى حين استكمال المصادقة والصلاحيات.</div>
    </aside>
    <main className="main">
      <header className="topbar"><div><strong>مساحة العمل</strong><br/><small>إدارة الشكاوى والمساءلة المجتمعية</small></div><div className="topbar-actions"><div className="user-chip">بيئة الاختبار — TEST</div><SignOutButton /></div></header>
      <section className="content">
        <div className="page-heading"><div><h1>لوحة المعلومات</h1><p>نظرة عامة على المشاريع والأنشطة الميدانية وصناديق الشكاوى.</p></div><span className="env-pill">بيئة اختبار غير إنتاجية</span></div>
        <div className="cards">{metrics.map(item=><article className="metric" key={item.label}><div className="metric-label">{item.label}</div><div className="metric-value">{item.value}</div><div className="metric-foot">{item.note}</div></article>)}</div>
        <section className="panel" id="projects"><h2>مكونات النظام</h2><p>تم إعداد الهيكل المرئي الأولي. ستُربط كل وحدة ببياناتها الفعلية بعد اعتماد مطابقة الحقول وقواعد الوصول.</p>
          <div className="quick-grid">
            <a className="quick-link" href="#projects"><strong>إدارة المشاريع</strong><span>مرجع المشروع والقطاع والفرع وحالة التنفيذ.</span></a>
            <a className="quick-link" href="#field"><strong>الإدارة الميدانية</strong><span>الأنشطة والزيارات والتوعية وبيانات فرق العمل.</span></a>
            <a className="quick-link" href="#boxes"><strong>صناديق الشكاوى</strong><span>بيانات التركيب والحالة والمسؤولين عن الفتح.</span></a>
          </div>
          <div className="notice">تنبيه: الأرقام المعروضة كشرطة (—) تعني أن البيانات لم تُحمّل بعد، ولا تمثل أصفارًا أو نتائج تشغيلية.</div>
        </section>
        <section className="panel" id="field"><h2>حالة الربط التقني</h2><p>مسار فحص قاعدة البيانات للقراءة فقط: <code>/api/health</code>. لا يعرض بيانات اعتماد أو معلومات اتصال حساسة.</p></section>
        <div className="footer">CHM-SFD V11.2 · أساس الواجهة قيد التطوير · لا توجد عمليات كتابة على قاعدة البيانات</div>
      </section>
    </main>
  </div>;
}
