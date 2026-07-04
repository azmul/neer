"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn, taka } from "@/lib/bn";
import {
  Button,
  Muted,
  PaymentRow,
  QueryView,
  ScreenTitle,
  SectionLabel,
  Toggle,
} from "@/components/ui";
import type { LabTest } from "@/lib/types";

/** Doctor-recommended tests: multi-select, home-collection toggle, total. */
export default function TestsPage() {
  const tests = useQuery({ queryKey: ["tests"], queryFn: api.tests });

  return (
    <main className="px-6 py-6">
      <SectionLabel>টেস্ট</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>ডাক্তারের পরামর্শকৃত টেস্ট</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>
          ডা. ফারহানা এই টেস্টগুলো করতে বলেছেন। লজ্জার কিছু নেই — ঘরে বসেই নমুনা
          দেওয়া যায়।
        </Muted>
      </div>

      <div className="mt-4">
        <QueryView query={tests}>{(list) => <TestsBody list={list} />}</QueryView>
      </div>
    </main>
  );
}

function TestsBody({ list }: { list: LabTest[] }) {
  const router = useRouter();
  // TestsBody only mounts once data is loaded (QueryView), so the default
  // selection can be derived in the lazy initial state.
  const [selected, setSelected] = useState<Set<string>>(
    () => new Set(list.filter((t) => t.defaultSelected).map((t) => t.id)),
  );
  const [homeCollection, setHomeCollection] = useState(false);

  const total = list
    .filter((t) => selected.has(t.id))
    .reduce((sum, t) => sum + t.price, 0);

  function toggle(id: string) {
    setSelected((s) => {
      const next = new Set(s);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  }

  return (
    <>
      <div className="space-y-2.5">
        {list.map((test) => {
          const active = selected.has(test.id);
          return (
            <button
              key={test.id}
              type="button"
              onClick={() => toggle(test.id)}
              className={`fade-in flex w-full items-center gap-3 rounded-[15px] border-[1.5px] bg-white p-4 text-left transition active:scale-[0.99] ${
                active ? "border-pine" : "border-line"
              }`}
            >
              <span
                className={`flex h-[22px] w-[22px] items-center justify-center rounded-[7px] border-2 text-[12px] ${
                  active ? "border-pine bg-pine text-white" : "border-line"
                }`}
              >
                {active ? "✓" : ""}
              </span>
              <span className="flex-1">
                <span className="block text-[14px] font-semibold text-pine-deep">
                  {test.title}
                </span>
                <span className="block text-[12px] text-ink-soft">
                  {test.description}
                </span>
              </span>
              <span className="font-display text-[15px] text-pine-deep">
                {taka(test.price)}
              </span>
            </button>
          );
        })}
      </div>

      <div className="mt-3 flex items-center justify-between rounded-[15px] border border-line bg-white p-4">
        <div>
          <div className="text-[13.5px] font-semibold text-pine-deep">
            🏠 হোম স্যাম্পল কালেকশন
          </div>
          <div className="text-[11.5px] text-ink-soft">
            বাসা থেকে নমুনা সংগ্রহ — সম্পূর্ণ গোপনে
          </div>
        </div>
        <Toggle value={homeCollection} onChange={setHomeCollection} />
      </div>

      <div className="mt-3">
        <PaymentRow
          label={`মোট (${bn(selected.size)}টি নির্বাচিত)`}
          amount={taka(total)}
        />
      </div>

      <div className="mt-4">
        <Button
          disabled={selected.size === 0}
          onClick={() => router.push("/chat")}
        >
          সময় নির্ধারণ করুন
        </Button>
      </div>
      <div className="mt-2.5">
        <Muted center size="text-[11.5px]">
          রিপোর্ট সরাসরি আপনার অ্যাপে আসবে · শুধু আপনি ও ডাক্তার দেখবেন
        </Muted>
      </div>
    </>
  );
}
