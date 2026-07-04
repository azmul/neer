"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn } from "@/lib/bn";
import { Card, Muted, QueryView } from "@/components/ui";
import type { JourneyStep } from "@/lib/types";

/** Journey dashboard: greeting, next-step + today cards, timeline, learn. */
export default function HomePage() {
  const journey = useQuery({ queryKey: ["journey"], queryFn: api.journey });
  const today = useQuery({ queryKey: ["today"], queryFn: api.today });

  return (
    <main className="pb-6">
      <div className="grad-header rounded-b-[26px] px-6 pb-8 pt-10">
        <div className="text-[13px] font-light text-on-dark-soft">শুভ সকাল,</div>
        <div className="font-display text-[21px] text-on-dark">আপনার যাত্রা</div>

        <Link href="/book" className="mt-4 block">
          <Card className="flex items-center gap-3 p-4 shadow-lg shadow-pine/15">
            <span className="flex h-[46px] w-[46px] items-center justify-center rounded-[13px] bg-apricot-soft text-[22px]">
              🩺
            </span>
            <span className="flex-1">
              <span className="block text-[11px] font-bold tracking-wide text-apricot">
                পরবর্তী ধাপ
              </span>
              <span className="block text-[14.5px] font-semibold text-pine-deep">
                প্রথম কনসালটেশন বুক করুন
              </span>
              <span className="block text-[12px] text-ink-soft">
                ডা. ফারহানার সঙ্গে কথা বলুন
              </span>
            </span>
            <span className="flex h-[34px] w-[34px] items-center justify-center rounded-full bg-pine text-white">
              →
            </span>
          </Card>
        </Link>
      </div>

      <div className="px-6 pt-5">
        {/* Today aggregate — check-in + meds at a glance. */}
        {today.data && (
          <div className="fade-in mb-5 grid grid-cols-2 gap-2.5">
            <Link href="/checkin">
              <Card className="h-full p-3.5">
                <div className="text-[20px]">{today.data.checkedInToday ? "✅" : "🌱"}</div>
                <div className="mt-1 text-[13px] font-semibold text-pine-deep">
                  দৈনিক চেক-ইন
                </div>
                <div className="text-[11.5px] text-ink-soft">
                  {today.data.checkedInToday ? "আজ সম্পন্ন" : "আজ এখনো বাকি"}
                </div>
              </Card>
            </Link>
            <Link href="/medications">
              <Card className="h-full p-3.5">
                <div className="text-[20px]">💊</div>
                <div className="mt-1 text-[13px] font-semibold text-pine-deep">
                  আজকের ওষুধ
                </div>
                <div className="text-[11.5px] text-ink-soft">
                  {bn(today.data.medsTaken)}/{bn(today.data.medsDue)} নেওয়া হয়েছে
                </div>
              </Card>
            </Link>
          </div>
        )}

        <h2 className="font-display text-[18px] text-pine-deep">
          আপনার ফার্টিলিটি জার্নি
        </h2>
        <div className="mt-1">
          <Muted>প্রতিটি ধাপে আমরা পাশে আছি। তাড়াহুড়ো নেই।</Muted>
        </div>

        <div className="mt-4">
          <QueryView query={journey}>
            {(steps) => (
              <div>
                {steps.map((step, i) => (
                  <StepRow key={step.title} step={step} last={i === steps.length - 1} />
                ))}
              </div>
            )}
          </QueryView>
        </div>

        <Link href="/learn" className="mt-3 block">
          <div className="flex items-center gap-3 rounded-[14px] bg-blush p-3.5 transition active:scale-[0.99]">
            <span className="flex h-[38px] w-[38px] items-center justify-center rounded-[11px] bg-white text-[18px]">
              📚
            </span>
            <span className="flex-1">
              <span className="block text-[13.5px] font-semibold text-pine-deep">
                জানুন — সৎ, সহজ তথ্য
              </span>
              <span className="block text-[11.5px] text-ink-soft">
                লজ্জা নয় — জানাই প্রথম পদক্ষেপ।
              </span>
            </span>
            <span className="text-ink-soft">›</span>
          </div>
        </Link>
      </div>
    </main>
  );
}

function StepRow({ step, last }: { step: JourneyStep; last: boolean }) {
  const content = (
    <div className="flex gap-4">
      <div className="flex w-[22px] flex-col items-center">
        <Node status={step.status} />
        {!last && <div className="w-[2px] flex-1 bg-line" />}
      </div>
      <div className={`flex-1 ${last ? "" : "pb-5"}`}>
        <div
          className={`text-[14.5px] font-semibold ${
            step.status === "todo"
              ? "text-ink-soft"
              : step.status === "now"
                ? "text-pine-deep"
                : "text-ink"
          }`}
        >
          {step.title}
        </div>
        <div className="text-[12px] leading-relaxed text-ink-soft">
          {step.description}
        </div>
        {step.tag && (
          <span
            className={`mt-1.5 inline-block rounded-[8px] px-2.5 py-0.5 text-[11px] font-semibold ${
              step.status === "now"
                ? "bg-apricot text-apricot-ink"
                : "bg-sage-soft text-pine"
            }`}
          >
            {step.tag}
          </span>
        )}
      </div>
    </div>
  );

  if (!step.route) return <div className="fade-in">{content}</div>;
  return (
    <Link href={step.route === "/book" ? "/book" : step.route.replace("/home/", "/")} className="fade-in block">
      {content}
    </Link>
  );
}

function Node({ status }: { status: JourneyStep["status"] }) {
  if (status === "done") {
    return (
      <span className="flex h-[22px] w-[22px] items-center justify-center rounded-full bg-sage text-[11px] text-white">
        ✓
      </span>
    );
  }
  if (status === "now") {
    return (
      <span className="h-[22px] w-[22px] rounded-full bg-apricot ring-[5px] ring-apricot-soft" />
    );
  }
  return (
    <span className="h-[22px] w-[22px] rounded-full border-2 border-line bg-white" />
  );
}
