"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useMutation, useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn, taka } from "@/lib/bn";
import {
  Button,
  Muted,
  PaymentRow,
  QueryView,
  ScreenTitle,
  SectionLabel,
} from "@/components/ui";

/** Consultation booking: pick a specialist + slot, confirm → video call. */
export default function BookPage() {
  const router = useRouter();
  const doctors = useQuery({ queryKey: ["doctors"], queryFn: api.doctors });
  const slots = useQuery({ queryKey: ["slots"], queryFn: api.slots });

  const [doctorId, setDoctorId] = useState("farhana");
  const [slotId, setSlotId] = useState<string | null>("s3");
  const [error, setError] = useState<string | null>(null);

  const book = useMutation({
    mutationFn: () => api.book(doctorId, slotId!, "video"),
    onSuccess: (appt) => router.push(`/call/${appt.id}`),
    onError: () => setError("বুকিং সম্পন্ন হয়নি। আবার চেষ্টা করুন।"),
  });

  const slotLabel = slots.data?.find((s) => s.id === slotId)?.label;

  return (
    <main className="px-6 py-6">
      <SectionLabel>কনসালটেশন</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>আপনার বিশেষজ্ঞ বেছে নিন</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>সবাই BMDC-নিবন্ধিত ফার্টিলিটি বিশেষজ্ঞ।</Muted>
      </div>

      <div className="mt-4 space-y-3">
        <QueryView query={doctors}>
          {(docs) => (
            <>
              {docs.map((doc) => {
                const active = doctorId === doc.id;
                return (
                  <button
                    key={doc.id}
                    type="button"
                    onClick={() => setDoctorId(doc.id)}
                    className={`fade-in flex w-full items-center gap-3 rounded-[18px] border-[1.5px] bg-white p-4 text-left transition active:scale-[0.99] ${
                      active ? "border-pine" : "border-line"
                    }`}
                  >
                    <span className="flex h-[52px] w-[52px] items-center justify-center rounded-full bg-sage-soft text-[26px]">
                      {doc.emoji}
                    </span>
                    <span className="flex-1">
                      <span className="block text-[14.5px] font-semibold text-pine-deep">
                        {doc.name}
                      </span>
                      <span className="block text-[12px] text-ink-soft">
                        {doc.specialty}
                      </span>
                      <span className="block text-[11.5px] text-ink-soft">
                        ⭐ {bn(doc.rating)} · {bn(doc.experienceYears)} বছরের
                        অভিজ্ঞতা · {doc.bmdcReg}
                      </span>
                    </span>
                    <span
                      className={`flex h-[22px] w-[22px] items-center justify-center rounded-full border-2 ${
                        active ? "border-pine bg-pine text-[11px] text-white" : "border-line"
                      }`}
                    >
                      {active ? "✓" : ""}
                    </span>
                  </button>
                );
              })}
            </>
          )}
        </QueryView>
      </div>

      <div className="mt-5 text-[13px] font-semibold text-pine-deep">
        আজকের সময়
      </div>
      <div className="mt-2 flex flex-wrap gap-2">
        <QueryView query={slots}>
          {(list) => (
            <>
              {list.map((slot) => {
                const active = slotId === slot.id;
                return (
                  <button
                    key={slot.id}
                    type="button"
                    disabled={!slot.available}
                    onClick={() => setSlotId(slot.id)}
                    className={`rounded-[12px] border-[1.5px] px-4 py-2 text-[13.5px] font-semibold transition ${
                      !slot.available
                        ? "border-line bg-white text-line line-through"
                        : active
                          ? "border-pine bg-pine text-white"
                          : "border-line bg-white text-ink"
                    }`}
                  >
                    {slot.label}
                  </button>
                );
              })}
            </>
          )}
        </QueryView>
      </div>

      <div className="mt-4">
        <PaymentRow label="পেমেন্ট" amount={taka(600)} />
      </div>

      {error && <p className="mt-2 text-[12.5px] text-call-end">{error}</p>}

      <div className="mt-4">
        <Button
          onClick={() => slotId && book.mutate()}
          disabled={!slotId || book.isPending}
        >
          {book.isPending
            ? "বুক হচ্ছে…"
            : slotLabel
              ? `${slotLabel}-এর জন্য নিশ্চিত করুন`
              : "সময় বেছে নিন"}
        </Button>
      </div>
      <div className="mt-2.5">
        <Muted center size="text-[11.5px]">
          অডিও কল ডিফল্ট · চাইলে ভিডিও চালু করতে পারবেন
        </Muted>
      </div>
    </main>
  );
}
