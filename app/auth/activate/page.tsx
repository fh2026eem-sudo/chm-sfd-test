import ActivateAccountForm from "./activate-form";

export const metadata = {
  title: "تفعيل الحساب | CHM-SFD",
  description: "التحقق من البريد وتعيين كلمة مرور حساب الاختبار"
};

export default function ActivateAccountPage() {
  return (
    <main className="auth-shell">
      <section className="auth-panel">
        <div className="brand-mark auth-mark">CH</div>
        <h1>تفعيل الحساب لأول مرة</h1>
        <p>تحقق من ملكية بريدك الإلكتروني، ثم عيّن كلمة مرور خاصة بحساب CHM-SFD. لا يؤدي ذلك إلى إنشاء حساب جديد أو فتح التسجيل العام.</p>
        <ActivateAccountForm />
        <small className="auth-footnote"><a href="/auth/sign-in">العودة إلى تسجيل الدخول</a></small>
      </section>
    </main>
  );
}
