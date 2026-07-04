"use client";

import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import {
  Card,
  Muted,
  Pill,
  QueryView,
  ReassureBanner,
  ScreenTitle,
  SectionLabel,
} from "@/components/ui";

/** নীড়-verified clinic directory + the neutrality/transparency banner. */
export default function ReferralPage() {
  const query = useQuery({ queryKey: ["clinics"], queryFn: api.clinics });

  return (
    <main className="px-6 py-6">
      <SectionLabel>রেফারেল</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>যাচাই করা ক্লিনিক</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>দরকার হলে — নীড়-যাচাইকৃত কেন্দ্রে। অনেকেরই লাগে না।</Muted>
      </div>

      <div className="mt-4">
        <QueryView query={query}>
          {(data) => (
            <>
              <div className="space-y-3">
                {data.clinics.map((clinic) => (
                  <Card key={clinic.id} className="fade-in">
                    <div className="flex items-start gap-3">
                      <span className="flex h-11 w-11 items-center justify-center rounded-[12px] bg-sage-soft text-[20px]">
                        {clinic.emoji}
                      </span>
                      <div className="flex-1">
                        <div className="flex items-center gap-2">
                          <span className="text-[14.5px] font-semibold text-pine-deep">
                            {clinic.name}
                          </span>
                          {clinic.verified && (
                            <span className="text-[13px] text-sage">✔</span>
                          )}
                        </div>
                        <div className="text-[12px] text-ink-soft">
                          📍 {clinic.location}
                        </div>
                      </div>
                    </div>
                    <div className="mt-3 flex flex-wrap gap-2">
                      {clinic.facts.map((fact) => (
                        <Pill
                          key={fact.label}
                          label={
                            fact.value ? `${fact.label} ${fact.value}` : fact.label
                          }
                        />
                      ))}
                    </div>
                  </Card>
                ))}
              </div>

              <div className="mt-4">
                <ReassureBanner emoji="🤝">{data.transparency}</ReassureBanner>
              </div>
            </>
          )}
        </QueryView>
      </div>
    </main>
  );
}
