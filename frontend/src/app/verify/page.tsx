"use client";

import { Suspense, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";

import { api } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { Button, Loader, ScreenTitle, SectionLabel } from "@/components/ui";

/** OTP entry — second step of login. Reads ?phone=&dev= from the URL. */
function VerifyForm() {
  const router = useRouter();
  const params = useSearchParams();
  const { login } = useAuth();

  const phone = params.get("phone") ?? "";
  const devCode = params.get("dev");

  const [code, setCode] = useState(devCode ?? "");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function verify() {
    const c = code.trim();
    if (!c) {
      setError("কোড দিন");
      return;
    }
    setBusy(true);
    setError(null);
    try {
      const res = await api.verifyOtp(phone, c);
      login(res.token, res.user.phone);
      router.replace("/welcome");
    } catch {
      setError("কোড ঠিক নয় বা মেয়াদ শেষ। আবার চেষ্টা করুন।");
      setBusy(false);
    }
  }

  return (
    <main className="min-h-dvh">
      <div className="grad-header rounded-b-[26px] px-7 pb-10 pt-14">
        <div className="font-display text-[26px] text-white">কোড যাচাই</div>
        <p className="mt-2 text-[14px] leading-relaxed text-on-dark">
          {phone}-এ পাঠানো ৬-সংখ্যার কোডটি দিন।
        </p>
      </div>

      <div className="px-6 py-7">
        <SectionLabel>ওটিপি</SectionLabel>
        <div className="mt-1.5">
          <ScreenTitle>যাচাই কোড</ScreenTitle>
        </div>

        <input
          type="text"
          inputMode="numeric"
          maxLength={6}
          value={code}
          onChange={(e) => setCode(e.target.value.replace(/\D/g, ""))}
          onKeyDown={(e) => e.key === "Enter" && verify()}
          placeholder="••••••"
          className="mt-4 w-full rounded-[13px] border-[1.5px] border-line bg-white px-4 py-3.5 text-center text-[22px] font-bold tracking-[10px] outline-none focus:border-pine"
        />

        {devCode && (
          <p className="mt-1.5 text-[12px] text-sage">ডেভ কোড: {devCode}</p>
        )}
        {error && <p className="mt-2 text-[12.5px] text-call-end">{error}</p>}

        <div className="mt-4 space-y-2.5">
          <Button onClick={verify} disabled={busy}>
            {busy ? "যাচাই হচ্ছে…" : "নিশ্চিত করুন"}
          </Button>
          <Button variant="ghost" onClick={() => router.push("/login")} disabled={busy}>
            নম্বর বদলান
          </Button>
        </div>
      </div>
    </main>
  );
}

export default function VerifyPage() {
  return (
    <Suspense fallback={<Loader />}>
      <VerifyForm />
    </Suspense>
  );
}
