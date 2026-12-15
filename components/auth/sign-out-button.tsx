"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { authClient } from "@/lib/auth/client";

export default function SignOutButton() {
  const router = useRouter();
  const [pending, setPending] = useState(false);

  async function signOut() {
    setPending(true);
    try {
      await authClient.signOut();
      router.replace("/auth/sign-in");
      router.refresh();
    } finally {
      setPending(false);
    }
  }

  return <button className="sign-out-button" type="button" onClick={signOut} disabled={pending}>
    {pending ? "جارٍ الخروج..." : "تسجيل الخروج"}
  </button>;
}
