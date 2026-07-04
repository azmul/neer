"use client";

import Link from "next/link";

import { Button, Card, Muted } from "@/components/ui";
import { useRouter } from "next/navigation";

const TRUST = [
  {
    emoji: "🔒",
    title: "সম্পূর্ণ গোপন",
    body: "আপনার পরিচয় ও তথ্য এনক্রিপ্টেড। কেউ জানবে না।",
  },
  {
    emoji: "🩺",
    title: "নিবন্ধিত বিশেষজ্ঞ",
    body: "BMDC-নিবন্ধিত ফার্টিলিটি ডাক্তার ও কাউন্সেলর।",
  },
  {
    emoji: "🌱",
    title: "দম্পতি একসঙ্গে",
    body: "স্বামী-স্ত্রী দুজনের জন্যই — দোষারোপ নয়, সমাধান।",
  },
];

/** First screen after login: privacy/trust framing + start-quiz CTA. */
export default function WelcomePage() {
  const router = useRouter();

  return (
    <main className="min-h-dvh pb-6">
      <div className="grad-header px-7 pb-16 pt-12">
        <div className="flex items-center gap-2.5">
          <span className="flex h-[34px] w-[34px] items-center justify-center rounded-[10px] bg-apricot font-display text-[22px] text-apricot-ink">
            নী
          </span>
          <span className="font-display text-[22px] text-on-dark">নীড়</span>
        </div>

        <h1 className="mt-9 font-display text-[30px] leading-relaxed text-on-dark">
          যে যাত্রায় আপনি <em className="italic text-apricot">একা নন</em>।
          <br />
          প্রথম প্রশ্ন থেকে পাশে।
        </h1>
        <p className="mt-3 max-w-[280px] text-[14.5px] font-light leading-relaxed text-on-dark-soft">
          সন্তান নেওয়ার পথে বিভ্রান্তি, প্রশ্ন আর অপেক্ষা — সবটুকু গোপনে, একজন
          বিশেষজ্ঞের হাত ধরে।
        </p>
      </div>

      <div className="-mt-6 px-6">
        <Card className="rounded-[22px] p-5 shadow-lg shadow-pine/10">
          {TRUST.map((t, i) => (
            <div
              key={t.title}
              className={`flex items-start gap-3 py-3 ${i > 0 ? "border-t border-line" : ""}`}
            >
              <span className="text-[22px]">{t.emoji}</span>
              <div>
                <div className="text-[14px] font-semibold text-pine-deep">
                  {t.title}
                </div>
                <div className="text-[12.5px] leading-relaxed text-ink-soft">
                  {t.body}
                </div>
              </div>
            </div>
          ))}
          <div className="mt-4 space-y-2.5">
            <Button variant="alt" onClick={() => router.push("/quiz")}>
              গোপনে শুরু করুন
            </Button>
            <Link href="/home" className="block">
              <Button variant="ghost">আমার ইতিমধ্যে অ্যাকাউন্ট আছে</Button>
            </Link>
          </div>
        </Card>
      </div>

      <div className="px-8 pt-4">
        <Muted center size="text-[11.5px]">
          শুরু করলে আপনি আমাদের গোপনীয়তা নীতি ও সম্মতিতে রাজি হচ্ছেন।
        </Muted>
      </div>
    </main>
  );
}
