"use client";

import { useRouter } from "next/navigation";

import { bn } from "@/lib/bn";
import { Button, Card, SectionLabel } from "@/components/ui";

const PLAN = [
  {
    title: "বিশেষজ্ঞের সঙ্গে কথা",
    body: "একজন BMDC-নিবন্ধিত ফার্টিলিটি ডাক্তারের সঙ্গে প্রথম কনসালটেশন।",
  },
  {
    title: "কিছু প্রাথমিক টেস্ট",
    body: "সম্ভবত হরমোন ও সিমেন অ্যানালাইসিস — হোম স্যাম্পল কালেকশন সম্ভব।",
  },
  {
    title: "চলমান কাউন্সেলিং",
    body: "পুরো পথজুড়ে মানসিক সাপোর্ট ও যেকোনো প্রশ্নের উত্তর।",
  },
];

/** Quiz result: reassuring hero + 3-step personalized plan preview. */
export default function ResultPage() {
  const router = useRouter();

  return (
    <main className="min-h-dvh pb-6">
      <div className="grad-result px-6 pb-7 pt-12 text-center">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-apricot text-[34px] text-apricot-ink">
          ✓
        </div>
        <h1 className="mt-4 font-display text-[24px] text-on-dark">
          আপনার যাত্রা প্রস্তুত
        </h1>
        <p className="mx-auto mt-2 max-w-[320px] text-[13.5px] font-light leading-relaxed text-on-dark-soft">
          আপনার উত্তরের ভিত্তিতে আমরা একটি ব্যক্তিগত পরিকল্পনা সাজিয়েছি। মনে
          রাখবেন — অনেক দম্পতির ব্যয়বহুল চিকিৎসা লাগেই না, শুধু সঠিক
          দিকনির্দেশনা দরকার।
        </p>
      </div>

      <div className="px-6 pt-5">
        <SectionLabel>আপনার জন্য পরবর্তী ধাপ</SectionLabel>
        <Card className="mt-2.5 px-4 py-1.5">
          {PLAN.map((step, i) => (
            <div
              key={step.title}
              className={`flex items-start gap-3 py-3.5 ${i > 0 ? "border-t border-line" : ""}`}
            >
              <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-[9px] bg-sage-soft text-[13px] font-bold text-pine">
                {bn(i + 1)}
              </span>
              <div>
                <div className="text-[14px] font-semibold text-pine-deep">
                  {step.title}
                </div>
                <div className="text-[12.5px] leading-relaxed text-ink-soft">
                  {step.body}
                </div>
              </div>
            </div>
          ))}
        </Card>

        <div className="mt-4 space-y-2.5">
          <Button variant="alt" onClick={() => router.push("/subscribe")}>
            আমার প্যাকেজ দেখুন
          </Button>
          <Button variant="ghost" onClick={() => router.push("/home")}>
            আগে ড্যাশবোর্ড দেখি
          </Button>
        </div>
      </div>
    </main>
  );
}
