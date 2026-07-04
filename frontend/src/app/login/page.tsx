"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

import { api } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { Button, ReassureBanner, ScreenTitle, SectionLabel } from "@/components/ui";

/** Phone-number entry — first step of OTP login (parity with mobile). */
export default function LoginPage() {
  const router = useRouter();
  const { status } = useAuth();
  const [phone, setPhone] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  if (status === "authenticated") {
    router.replace("/welcome");
  }

  async function sendCode() {
    const p = phone.trim();
    if (!p) {
      setError("ফোন নম্বর দিন");
      return;
    }
    setBusy(true);
    setError(null);
    try {
      const res = await api.requestOtp(p);
      const dev = res.devCode ? `&dev=${res.devCode}` : "";
      router.push(`/verify?phone=${encodeURIComponent(p)}${dev}`);
    } catch {
      setError("কোড পাঠানো যায়নি। আবার চেষ্টা করুন।");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="min-h-dvh">
      <div className="grad-header rounded-b-[26px] px-7 pb-10 pt-14">
        <div className="font-display text-[30px] text-white">নীড়</div>
        <p className="mt-2 text-[14px] leading-relaxed text-on-dark">
          গোপনে, আপনার পাশে। শুরু করতে আপনার ফোন নম্বর দিন।
        </p>
      </div>

      <div className="px-6 py-7">
        <SectionLabel>লগইন</SectionLabel>
        <div className="mt-1.5">
          <ScreenTitle>আপনার ফোন নম্বর</ScreenTitle>
        </div>

        <input
          type="tel"
          inputMode="tel"
          value={phone}
          onChange={(e) => setPhone(e.target.value.replace(/[^0-9+]/g, ""))}
          onKeyDown={(e) => e.key === "Enter" && sendCode()}
          placeholder="+8801XXXXXXXXX"
          className="mt-4 w-full rounded-[13px] border-[1.5px] border-line bg-white px-4 py-3.5 text-[15px] outline-none focus:border-pine"
        />

        {error && (
          <p className="mt-2.5 text-[12.5px] text-call-end">{error}</p>
        )}

        <div className="mt-4">
          <Button onClick={sendCode} disabled={busy}>
            {busy ? "পাঠানো হচ্ছে…" : "কোড পাঠান"}
          </Button>
        </div>

        <div className="mt-3">
          <ReassureBanner emoji="🤍">
            আপনার নম্বর গোপন থাকবে। কোনো পাসওয়ার্ড লাগবে না।
          </ReassureBanner>
        </div>
      </div>
    </main>
  );
}
