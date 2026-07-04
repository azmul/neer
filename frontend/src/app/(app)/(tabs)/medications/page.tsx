"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn } from "@/lib/bn";
import {
  Card,
  Muted,
  QueryView,
  ScreenTitle,
  SectionLabel,
} from "@/components/ui";
import type { MedicationReminder } from "@/lib/types";

/** Medication reminders: today's doses, mark-taken, rolling adherence. */
export default function MedicationsPage() {
  const meds = useQuery({ queryKey: ["medications"], queryFn: api.medications });

  return (
    <main className="px-6 py-6">
      <SectionLabel>ওষুধ</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>আজকের ডোজ</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>প্রেসক্রিপশন অনুযায়ী রিমাইন্ডার — নেওয়া হলে টিক দিন।</Muted>
      </div>

      <div className="mt-4">
        <QueryView query={meds}>
          {(data) => (
            <>
              {/* Adherence summary */}
              <Card className="mb-4 flex items-center gap-4">
                <div className="relative flex h-16 w-16 items-center justify-center">
                  <svg viewBox="0 0 36 36" className="h-16 w-16 -rotate-90">
                    <circle cx="18" cy="18" r="15.5" fill="none" stroke="var(--color-sage-soft)" strokeWidth="4" />
                    <circle
                      cx="18"
                      cy="18"
                      r="15.5"
                      fill="none"
                      stroke="var(--color-pine)"
                      strokeWidth="4"
                      strokeLinecap="round"
                      strokeDasharray={`${(data.adherencePct / 100) * 97.4} 97.4`}
                    />
                  </svg>
                  <span className="absolute text-[13px] font-bold text-pine-deep">
                    {bn(data.adherencePct)}%
                  </span>
                </div>
                <div>
                  <div className="text-[14px] font-semibold text-pine-deep">
                    সাপ্তাহিক অ্যাডহেরেন্স
                  </div>
                  <div className="text-[12px] text-ink-soft">
                    গত ৭ দিনে নেওয়া ডোজের হার
                  </div>
                </div>
              </Card>

              <div className="space-y-2.5">
                {data.items.length === 0 ? (
                  <Muted>কোনো ওষুধের রিমাইন্ডার নেই।</Muted>
                ) : (
                  data.items.map((item) => <MedRow key={item.id} item={item} />)
                )}
              </div>
            </>
          )}
        </QueryView>
      </div>
    </main>
  );
}

function MedRow({ item }: { item: MedicationReminder }) {
  const queryClient = useQueryClient();
  const done = item.takenToday >= item.times.length;

  const take = useMutation({
    mutationFn: () => api.markDoseTaken(item.id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["medications"] });
      queryClient.invalidateQueries({ queryKey: ["today"] });
    },
  });

  return (
    <div className="fade-in flex items-center gap-3 rounded-[15px] border border-line bg-white p-4">
      <span className="flex h-10 w-10 items-center justify-center rounded-[11px] bg-sage-soft text-[18px]">
        {item.emoji}
      </span>
      <div className="flex-1">
        <div className="text-[14px] font-semibold text-pine-deep">
          {item.name}
        </div>
        <div className="text-[12px] leading-relaxed text-ink-soft">
          {item.instructions}
        </div>
        <div className="mt-0.5 text-[11.5px] text-ink-soft">
          ⏰ {item.times.join(" · ")} — {bn(item.takenToday)}/
          {bn(item.times.length)} নেওয়া হয়েছে
        </div>
      </div>
      <button
        type="button"
        disabled={done || take.isPending}
        onClick={() => take.mutate()}
        className={`rounded-full px-3.5 py-2 text-[12px] font-bold transition active:scale-95 ${
          done
            ? "bg-sage-soft text-pine"
            : "bg-pine text-white disabled:opacity-50"
        }`}
      >
        {done ? "সম্পন্ন ✓" : take.isPending ? "…" : "নিয়েছি"}
      </button>
    </div>
  );
}
