"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { authClient } from "@/lib/auth/client";

type Step = "verify" | "password";

export default function ActivateAccountForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [otp, setOtp] = useState("");
  const [verificationSent, setVerificationSent] = useState(false);
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [step, setStep] = useState<Step>("verify");
  const [notice, setNotice] = useState("");
  const [error, setError] = useState("");
  const [pending, setPending] = useState(false);

  async function sendVerificationCode(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setNotice("");
    setPending(true);
    try {
      await authClient.emailOtp.sendVerificationOtp({ email, type: "email-verification" });
      setVerificationSent(true);
      setNotice("تم إرسال رمز التحقق. أدخل الرمز في الحقل الذي ظهر أسفل البريد الإلكتروني.");
    } catch {
      setError("تعذر إرسال رمز التحقق. تحقق من البريد وحاول لاحقاً.");
    } finally {
      setPending(false);
    }
  }

  async function verifyEmail(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setNotice("");
    setPending(true);
    try {
      await authClient.emailOtp.verifyEmail({ email, otp });
      setStep("password");
      setOtp("");
      try {
        await authClient.emailOtp.requestPasswordReset({ email });
        setNotice("تم التحقق من البريد. أرسلنا رمزاً جديداً لتعيين كلمة المرور.");
      } catch {
        setError("تم التحقق من البريد، لكن تعذر إرسال رمز تعيين كلمة المرور. استخدم زر إعادة الإرسال.");
      }
    } catch {
      setError("تعذر التحقق من الرمز. تأكد من الرمز وحاول مجدداً.");
    } finally {
      setPending(false);
    }
  }

  async function resendPasswordCode() {
    setError("");
    setNotice("");
    setPending(true);
    try {
      await authClient.emailOtp.requestPasswordReset({ email });
      setNotice("تم إرسال رمز جديد لتعيين كلمة المرور.");
    } catch {
      setError("تعذر إرسال الرمز الآن. حاول مرة أخرى لاحقاً.");
    } finally {
      setPending(false);
    }
  }

  async function setInitialPassword(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setNotice("");
    if (password.length < 8) {
      setError("يجب ألا تقل كلمة المرور عن 8 أحرف.");
      return;
    }
    if (password !== confirmPassword) {
      setError("كلمتا المرور غير متطابقتين.");
      return;
    }
    setPending(true);
    try {
      await authClient.emailOtp.resetPassword({ email, otp, password });
      setNotice("تم تعيين كلمة المرور. يمكنك الآن تسجيل الدخول.");
      router.replace("/auth/sign-in?activated=1");
    } catch {
      setError("تعذر تعيين كلمة المرور. تحقق من رمز البريد وحاول مجدداً.");
    } finally {
      setPending(false);
    }
  }

  return (
    <form className="auth-form" onSubmit={step === "verify" ? (verificationSent ? verifyEmail : sendVerificationCode) : setInitialPassword}>
      <label htmlFor="activate-email">البريد الإلكتروني</label>
      <input id="activate-email" type="email" autoComplete="email" required value={email}
        disabled={step === "password"} onChange={(event) => setEmail(event.target.value)} />
      {step === "verify" ? (
        <>
          {verificationSent ? (
            <>
              <label htmlFor="verify-otp">رمز التحقق المرسل إلى بريدك الإلكتروني</label>
              <input id="verify-otp" inputMode="numeric" autoComplete="one-time-code" required value={otp}
                onChange={(event) => setOtp(event.target.value)} />
            </>
          ) : null}
          <button type="submit" disabled={pending}>{pending ? "جارٍ الإرسال..." : verificationSent ? "تحقق من البريد" : "إرسال رمز التحقق"}</button>
          {verificationSent ? <button type="button" className="auth-secondary" disabled={pending} onClick={() => { setOtp(""); setVerificationSent(false); setNotice(""); setError(""); }}>تغيير البريد / إعادة البدء</button> : null}
        </>
      ) : (
        <>
          <label htmlFor="reset-otp">رمز تعيين كلمة المرور</label>
          <input id="reset-otp" inputMode="numeric" autoComplete="one-time-code" required value={otp}
            onChange={(event) => setOtp(event.target.value)} />
          <button type="button" className="auth-secondary" disabled={pending} onClick={resendPasswordCode}>إعادة إرسال رمز تعيين كلمة المرور</button>
          <label htmlFor="new-password">كلمة المرور الجديدة</label>
          <input id="new-password" type="password" autoComplete="new-password" minLength={8} required value={password}
            onChange={(event) => setPassword(event.target.value)} />
          <label htmlFor="confirm-password">تأكيد كلمة المرور</label>
          <input id="confirm-password" type="password" autoComplete="new-password" minLength={8} required value={confirmPassword}
            onChange={(event) => setConfirmPassword(event.target.value)} />
          <button type="submit" disabled={pending}>{pending ? "جارٍ حفظ كلمة المرور..." : "حفظ كلمة المرور"}</button>
        </>
      )}
      {notice ? <p className="auth-notice" role="status">{notice}</p> : null}
      {error ? <p className="auth-error" role="alert">{error}</p> : null}
    </form>
  );
}
