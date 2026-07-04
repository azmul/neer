"use client";

import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { Card, Muted, QueryView, ScreenTitle, SectionLabel } from "@/components/ui";

/** Digital e-prescription issued after a consultation. */
export default function PrescriptionPage() {
  const query = useQuery({
    queryKey: ["prescription"],
    queryFn: api.prescription,
  });

  return (
    <main className="px-6 py-6">
      <SectionLabel>প্রেসক্রিপশন</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>ডিজিটাল প্রেসক্রিপশন</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>কনসালটেশনের পর ডাক্তারের পরামর্শ — সবসময় হাতের কাছে।</Muted>
      </div>

      <div className="mt-4">
        <QueryView query={query}>
          {(rx) => (
            <Card className="fade-in p-5">
              {/* Letterhead */}
              <div className="flex items-start justify-between border-b border-line pb-3">
                <div>
                  <div className="font-display text-[16px] text-pine-deep">
                    {rx.title}
                  </div>
                  <div className="text-[11.5px] text-ink-soft">
                    {rx.date} · কনসালটেশন {rx.consultationNo}
                  </div>
                </div>
                <span className="flex h-9 w-9 items-center justify-center rounded-[10px] bg-apricot font-display text-[18px] text-apricot-ink">
                  নী
                </span>
              </div>

              {/* Doctor */}
              <div className="border-b border-line py-3">
                <div className="text-[14px] font-semibold text-pine-deep">
                  {rx.doctorName}
                </div>
                <div className="text-[11.5px] text-ink-soft">
                  {rx.doctorCredentials}
                </div>
                <div className="text-[11.5px] text-ink-soft">{rx.bmdcReg}</div>
              </div>

              {/* Medications */}
              <div className="space-y-3 py-3.5">
                {rx.medications.map((m) => (
                  <div key={m.name} className="flex items-start gap-3">
                    <span className="flex h-9 w-9 items-center justify-center rounded-[10px] bg-sage-soft text-[16px]">
                      {m.emoji}
                    </span>
                    <div>
                      <div className="text-[13.5px] font-semibold">{m.name}</div>
                      <div className="text-[12px] leading-relaxed text-ink-soft">
                        {m.instructions}
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              {/* Signature + follow-up */}
              <div className="flex items-end justify-between border-t border-line pt-3">
                <div>
                  <div className="text-[11px] text-ink-soft">পরবর্তী কল</div>
                  <div className="text-[13px] font-semibold text-pine-deep">
                    {rx.nextCall}
                  </div>
                </div>
                <div className="text-right">
                  <div className="font-display text-[20px] italic text-pine">
                    {rx.signature}
                  </div>
                  <div className="text-[10.5px] text-ink-soft">
                    ডিজিটাল স্বাক্ষর
                  </div>
                </div>
              </div>
            </Card>
          )}
        </QueryView>
      </div>
    </main>
  );
}
