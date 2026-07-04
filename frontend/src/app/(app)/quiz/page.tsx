"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn } from "@/lib/bn";
import {
  Button,
  Muted,
  Pill,
  QueryView,
  ReassureBanner,
  ScreenTitle,
} from "@/components/ui";
import type { QuizQuestion } from "@/lib/types";

/** Screening quiz — question steps with progress, mirrors mobile. */
export default function QuizPage() {
  const query = useQuery({ queryKey: ["quiz"], queryFn: api.quiz });

  return (
    <main className="min-h-dvh px-6 py-6">
      <QueryView query={query}>
        {(questions) => <QuizBody questions={questions} />}
      </QueryView>
    </main>
  );
}

function QuizBody({ questions }: { questions: QuizQuestion[] }) {
  const router = useRouter();
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState<Record<number, number>>({});

  const total = questions.length;
  const current = questions[index];
  const selected = answers[index];
  const isLast = index === total - 1;
  const progress = total === 0 ? 0 : ((index + 1) / total) * 100;

  function next() {
    if (selected === undefined) return;
    if (isLast) {
      router.push("/result");
      return;
    }
    setIndex((i) => i + 1);
  }

  function previous() {
    if (index === 0) {
      router.push("/welcome");
      return;
    }
    setIndex((i) => i - 1);
  }

  if (!current) return null;

  return (
    <>
      <div className="flex items-center justify-between">
        <span className="text-[11px] font-semibold tracking-[2px] text-sage">
          ধাপ {bn(index + 1)} / {bn(total)}
        </span>
        <Pill leading="⏱" label={`${bn(total - index)} প্রশ্ন বাকি`} />
      </div>

      <div className="mt-3.5 h-[6px] overflow-hidden rounded-full bg-sage-soft">
        <div
          className="h-full rounded-full bg-gradient-to-r from-sage to-pine transition-all duration-300"
          style={{ width: `${progress}%` }}
        />
      </div>

      <div key={index} className="fade-in mt-5">
        <ScreenTitle>{current.question}</ScreenTitle>
        <div className="mt-1.5">
          <Muted>{current.subtitle}</Muted>
        </div>

        <div className="mt-4 space-y-2.5">
          {current.options.map((option, i) => {
            const active = selected === i;
            return (
              <button
                key={option}
                type="button"
                onClick={() => setAnswers((a) => ({ ...a, [index]: i }))}
                className={`flex w-full items-center gap-3 rounded-[15px] border-[1.5px] p-4 text-left transition active:scale-[0.99] ${
                  active
                    ? "border-pine bg-[#F2F7F4]"
                    : "border-line bg-white"
                }`}
              >
                <span
                  className={`flex h-[21px] w-[21px] items-center justify-center rounded-full border-2 ${
                    active ? "border-pine bg-pine" : "border-line"
                  }`}
                >
                  {active && <span className="h-[9px] w-[9px] rounded-full bg-white" />}
                </span>
                <span className="text-[14.5px] font-medium">{option}</span>
              </button>
            );
          })}
        </div>

        <div className="mt-2">
          <ReassureBanner emoji="🤍">{current.reassure}</ReassureBanner>
        </div>
      </div>

      <div className="mt-5 flex gap-2.5">
        <button
          type="button"
          onClick={previous}
          className="w-[56px] rounded-[15px] border border-line bg-white text-[16px] text-pine"
        >
          ←
        </button>
        <div className="flex-1">
          <Button onClick={next} disabled={selected === undefined}>
            {isLast ? "শেষ করুন" : "পরবর্তী"}
          </Button>
        </div>
      </div>
    </>
  );
}
