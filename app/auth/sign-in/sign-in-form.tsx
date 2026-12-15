"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { authClient } from "@/lib/auth/client";

export default function SignInForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [pending, setPending] = useState(false);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setPending(true);
    try {
      const result = await authClient.signIn.email({ email, password });
      if (result.error) {
        setError("تعذر تسجيل الدخول. تحقق من البريد الإلكتروني وكلمة المرور.");
        return;
      }
      router.replace("/");
      router.refresh();
    } catch {
      setError("حدث خطأ أثناء الاتصال بخدمة المصادقة. حاول مرة أخرى.");
    } finally {
      setPending(false);
    }
  }

  return (
    <form className="auth-form" onSubmit={handleSubmit}>
      <label htmlFor="email">البريد الإلكتروني</label>
      <input id="email" type="email" autoComplete="username" required value={email}
        onChange={(event) => setEmail(event.target.value)} />
      <label htmlFor="password">كلمة المرور</label>
      <input id="password" type="password" autoComplete="current-password" required value={password}
        onChange={(event) => setPassword(event.target.value)} />
      {error ? <p className="auth-error" role="alert">{error}</p> : null}
      <button type="submit" disabled={pending}>{pending ? "جارٍ التحقق..." : "دخول"}</button>
    </form>
  );
}
