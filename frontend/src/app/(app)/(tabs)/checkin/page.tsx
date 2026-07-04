"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api } from "@/lib/api";
import {
  Button,
  Muted,
  QueryView,
  ScreenTitle,
  SectionLabel,
} from "@/components/ui";

const MOODS: [string, string][] = [
  ["hopeful", "আশাবাদী 🌱"],
  ["calm", "শান্ত 🤍"],
  ["anxious", "চিন্তিত 😟"],
  ["low", "মনখারাপ 🌧"],
];

const SYMPTOMS = [
  "ক্লান্তি",
  "পেটে ব্যথা",
  "মাথাব্যথা",
  "বমিভাব",
  "ঘুমের সমস্যা",
  "মানসিক চাপ",
];

function todayISO(): string {
  const n = new Date();
  return `${n.getFullYear()}-${String(n.getMonth() + 1).padStart(2, "0")}-${String(n.getDate()).padStart(2, "0")}`;
}

/** Daily symptom/mood check-in + history. */
export default function CheckinPage() {
  const queryClient = useQueryClient();
  const logs = useQuery({ queryKey: ["logs"], queryFn: api.dailyLogs });

  const [mood, setMood] = useState("hopeful");
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [note, setNote] = useState("");
  const [message, setMessage] = useState<string | null>(null);

  const save = useMutation({
    mutationFn: () =>
      api.createDailyLog({
        date: todayISO(),
        mood,
        symptoms: [...selected],
        note: note.trim(),
      }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["logs"] });
      queryClient.invalidateQueries({ queryKey: ["today"] });
      setNote("");
      setSelected(new Set());
      setMessage("আজকের চেক-ইন সেভ হয়েছে 🤍");
    },
    onError: () => setMessage("সেভ করা যায়নি। আবার চেষ্টা করুন।"),
  });

  function toggleSymptom(s: string) {
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(s)) next.delete(s);
      else next.add(s);
      return next;
    });
  }

  return (
    <main className="px-6 py-6">
      <SectionLabel>দৈনিক চেক-ইন</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>আজ কেমন আছেন?</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>প্রতিদিনের ছোট নোট আপনার যত্নের অংশ — সবটুকু গোপন।</Muted>
      </div>

      <Label>মন</Label>
      <div className="flex flex-wrap gap-2">
        {MOODS.map(([key, label]) => (
          <Chip key={key} active={mood === key} onClick={() => setMood(key)}>
            {label}
          </Chip>
        ))}
      </div>

      <Label>উপসর্গ (যদি থাকে)</Label>
      <div className="flex flex-wrap gap-2">
        {SYMPTOMS.map((s) => (
          <Chip key={s} active={selected.has(s)} onClick={() => toggleSymptom(s)}>
            {s}
          </Chip>
        ))}
      </div>

      <Label>নোট</Label>
      <textarea
        value={note}
        onChange={(e) => setNote(e.target.value)}
        rows={3}
        placeholder="আজকের অনুভূতি লিখুন…"
        className="w-full rounded-[13px] border-[1.5px] border-line bg-white px-4 py-3 text-[14px] outline-none focus:border-pine"
      />

      {message && (
        <p className="mt-2 text-[12.5px] text-ink-soft">{message}</p>
      )}

      <div className="mt-3">
        <Button onClick={() => save.mutate()} disabled={save.isPending}>
          {save.isPending ? "সেভ হচ্ছে…" : "চেক-ইন সেভ করুন"}
        </Button>
      </div>

      <Label>আগের চেক-ইন</Label>
      <QueryView query={logs}>
        {(items) =>
          items.length === 0 ? (
            <Muted>এখনো কোনো চেক-ইন নেই।</Muted>
          ) : (
            <div className="space-y-2.5">
              {items.map((log) => (
                <div
                  key={log.id}
                  className="fade-in rounded-[15px] border border-line bg-white p-3.5"
                >
                  <div className="flex items-center justify-between">
                    <span className="text-[12px] text-ink-soft">{log.date}</span>
                    <span className="text-[13px] font-semibold">
                      {MOODS.find(([k]) => k === log.mood)?.[1] ?? log.mood}
                    </span>
                  </div>
                  {log.symptoms.length > 0 && (
                    <div className="mt-1 text-[12.5px] text-ink-soft">
                      {log.symptoms.join(" · ")}
                    </div>
                  )}
                  {log.note && (
                    <div className="mt-1 text-[13px]">{log.note}</div>
                  )}
                </div>
              ))}
            </div>
          )
        }
      </QueryView>
    </main>
  );
}

function Label({ children }: { children: React.ReactNode }) {
  return (
    <div className="mb-2 mt-5 text-[13px] font-semibold text-pine-deep">
      {children}
    </div>
  );
}

function Chip({
  children,
  active,
  onClick,
}: {
  children: React.ReactNode;
  active: boolean;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-full border-[1.5px] px-3.5 py-2 text-[13px] font-medium transition active:scale-95 ${
        active ? "border-pine bg-[#F2F7F4] text-pine-deep" : "border-line bg-white"
      }`}
    >
      {children}
    </button>
  );
}
