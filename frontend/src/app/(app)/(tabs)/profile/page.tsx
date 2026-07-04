"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { bn } from "@/lib/bn";
import { Button, Card, QueryView, SectionLabel } from "@/components/ui";

const SETTINGS: { emoji: string; title: string; sub: string; href: string }[] = [
  {
    emoji: "🌱",
    title: "দৈনিক চেক-ইন",
    sub: "আজ কেমন আছেন — মন ও উপসর্গ",
    href: "/checkin",
  },
  {
    emoji: "💊",
    title: "ওষুধের রিমাইন্ডার",
    sub: "আজকের ডোজ ও অ্যাডহেরেন্স",
    href: "/medications",
  },
  {
    emoji: "👥",
    title: "সঙ্গীকে যুক্ত করুন",
    sub: "স্বামী/স্ত্রীকে যাত্রায় আনুন",
    href: "/partner",
  },
  {
    emoji: "💬",
    title: "সাহায্য ও সাপোর্ট",
    sub: "যেকোনো সময় আমরা আছি",
    href: "/chat",
  },
];

/** Profile + settings: account summary, package, quick links, logout. */
export default function ProfilePage() {
  const { logout } = useAuth();
  const profile = useQuery({ queryKey: ["profile"], queryFn: api.profile });

  return (
    <main className="pb-6">
      <QueryView query={profile}>
        {(p) => (
          <>
            <div className="grad-header px-6 pb-6 pt-10 text-center">
              <div className="mx-auto flex h-[74px] w-[74px] items-center justify-center rounded-full bg-apricot-soft text-[34px]">
                🌱
              </div>
              <div className="mt-3 font-display text-[21px] text-on-dark">
                আপনার অ্যাকাউন্ট
              </div>
              <div className="mt-0.5 text-[12px] font-light text-on-dark-soft">
                {p.anonId}
              </div>
            </div>

            <div className="px-6 pt-5">
              <SectionLabel>আমার প্যাকেজ</SectionLabel>
              <Card className="mt-2 flex items-center gap-3">
                <span className="flex h-[42px] w-[42px] items-center justify-center rounded-[12px] bg-apricot-soft text-[20px]">
                  🌿
                </span>
                <div>
                  <div className="text-[14px] font-semibold text-pine-deep">
                    {p.activePackage}
                  </div>
                  <div className="text-[12px] text-ink-soft">
                    {bn(p.daysLeft)} দিন বাকি · {p.packagePrice}
                  </div>
                </div>
              </Card>

              <div className="mt-5">
                <SectionLabel>সেটিংস</SectionLabel>
              </div>
              <div className="mt-2 space-y-2.5">
                {SETTINGS.map((s) => (
                  <Link key={s.href} href={s.href} className="block">
                    <div className="flex items-center gap-3 rounded-[14px] border border-line bg-white p-3.5 transition active:scale-[0.99]">
                      <span className="flex h-9 w-9 items-center justify-center rounded-[10px] bg-sage-soft text-[17px]">
                        {s.emoji}
                      </span>
                      <span className="flex-1">
                        <span className="block text-[13.5px] font-semibold">
                          {s.title}
                        </span>
                        <span className="block text-[11.5px] text-ink-soft">
                          {s.sub}
                        </span>
                      </span>
                      <span className="text-ink-soft">›</span>
                    </div>
                  </Link>
                ))}
              </div>

              <div className="mt-5">
                <Button variant="ghost" onClick={logout}>
                  লগআউট
                </Button>
              </div>
            </div>
          </>
        )}
      </QueryView>
    </main>
  );
}
