"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { Button, QueryView, ReassureBanner } from "@/components/ui";

/** Partner invite: share the private code so both partners share the journey. */
export default function PartnerPage() {
  const router = useRouter();
  const profile = useQuery({ queryKey: ["profile"], queryFn: api.profile });
  const [copied, setCopied] = useState(false);

  return (
    <main className="min-h-dvh pb-8">
      <div className="grad-header px-6 pb-8 pt-12 text-center">
        <div className="text-[46px]">👫</div>
        <h1 className="mt-2 font-display text-[23px] text-on-dark">
          সঙ্গীকে যুক্ত করুন
        </h1>
        <p className="mx-auto mt-2 max-w-[330px] text-[13px] font-light leading-relaxed text-on-dark-soft">
          বন্ধ্যাত্ব দুজনের যাত্রা। সঙ্গীকে যুক্ত করলে দুজনেই একই তথ্য, একই
          কেয়ার-টিম পাবেন — কেউ একা বোঝা বইবেন না।
        </p>
      </div>

      <div className="px-6 pt-4">
        <QueryView query={profile}>
          {(p) => (
            <div className="my-4 rounded-[16px] border-[1.5px] border-sage bg-white p-5 text-center">
              <div className="text-[11.5px] text-ink-soft">
                এই গোপন কোডটি আপনার সঙ্গীকে দিন
              </div>
              <div className="mt-1.5 font-display text-[26px] font-bold text-pine-deep">
                {p.inviteCode}
              </div>
              <div className="mt-1.5 text-[11.5px] text-ink-soft">
                কোডটি শুধু আপনাদের দুজনের মধ্যেই কাজ করবে
              </div>
              <button
                type="button"
                onClick={async () => {
                  await navigator.clipboard.writeText(p.inviteCode);
                  setCopied(true);
                  setTimeout(() => setCopied(false), 2000);
                }}
                className="mt-3 rounded-full bg-sage-soft px-4 py-1.5 text-[12px] font-semibold text-pine"
              >
                {copied ? "কপি হয়েছে ✓" : "🔗 কোড কপি করুন"}
              </button>
            </div>
          )}
        </QueryView>

        <ReassureBanner emoji="🔒">
          সঙ্গী যুক্ত হলেও আপনার ব্যক্তিগত কাউন্সেলিং চ্যাট আলাদা ও গোপন থাকবে।
        </ReassureBanner>

        <div className="mt-4">
          <Button variant="ghost" onClick={() => router.back()}>
            পরে করব
          </Button>
        </div>
      </div>
    </main>
  );
}
