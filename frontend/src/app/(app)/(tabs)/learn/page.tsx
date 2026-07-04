"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { Muted, QueryView, ScreenTitle, SectionLabel } from "@/components/ui";

/** Learn library: article cards with gradient banners. */
export default function LearnPage() {
  const articles = useQuery({ queryKey: ["articles"], queryFn: api.articles });

  return (
    <main className="px-6 py-6">
      <SectionLabel>জানুন</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>সৎ, সহজ তথ্য</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>লজ্জা নয় — জানাই প্রথম পদক্ষেপ।</Muted>
      </div>

      <div className="mt-4 space-y-3.5">
        <QueryView query={articles}>
          {(arts) => (
            <>
              {arts.map((a) => (
                <Link
                  key={a.id}
                  href={`/article/${a.id}`}
                  className="fade-in block overflow-hidden rounded-[18px] border border-line bg-white transition active:scale-[0.99]"
                >
                  <div
                    className="flex h-24 items-end p-3"
                    style={{
                      background: `linear-gradient(135deg, ${a.gradient[0]}, ${a.gradient[1] ?? a.gradient[0]})`,
                    }}
                  >
                    <span className="text-[14px] font-semibold text-white">
                      {a.bannerHook}
                    </span>
                  </div>
                  <div className="p-3.5">
                    <div className="text-[10.5px] font-bold uppercase tracking-wide text-sage">
                      {a.tag}
                    </div>
                    <div className="mt-0.5 font-display text-[16px] text-pine-deep">
                      {a.title}
                    </div>
                    <div className="mt-1 text-[12px] leading-relaxed text-ink-soft">
                      {a.excerpt}
                    </div>
                  </div>
                </Link>
              ))}
            </>
          )}
        </QueryView>
      </div>
    </main>
  );
}
