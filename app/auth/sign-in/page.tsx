import SignInForm from "./sign-in-form";

export const metadata = {
  title: "تسجيل الدخول | CHM-SFD",
  description: "تسجيل الدخول إلى نظام إدارة الشكاوى"
};

export default function SignInPage() {
  return (
    <main className="auth-shell">
      <section className="auth-panel">
        <div className="brand-mark auth-mark">CH</div>
        <h1>تسجيل الدخول</h1>
        <p>أدخل بيانات الحساب المخصص لفرعك للوصول إلى نظام CHM-SFD.</p>
        <SignInForm />
        <small className="auth-footnote"><a href="/auth/activate">تفعيل الحساب لأول مرة أو تعيين كلمة المرور</a></small>
        <small className="auth-footnote">إنشاء الحسابات يتم بواسطة إدارة النظام. التسجيل الذاتي غير متاح.</small>
      </section>
    </main>
  );
}
