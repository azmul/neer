"use client";

import { useRef, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { bn } from "@/lib/bn";
import {
  Card,
  Muted,
  QueryView,
  ScreenTitle,
  SectionLabel,
} from "@/components/ui";
import type { ReportFile } from "@/lib/types";

/** Reports: upload box (real multipart upload), file list, doctor note. */
export default function ReportsPage() {
  const reports = useQuery({ queryKey: ["reports"], queryFn: api.reports });

  return (
    <main className="px-6 py-6">
      <SectionLabel>রেকর্ড</SectionLabel>
      <div className="mt-1.5">
        <ScreenTitle>আপনার রিপোর্ট</ScreenTitle>
      </div>
      <div className="mt-1">
        <Muted>এক জায়গায় সব নিরাপদে — শুধু আপনি ও আপনার ডাক্তার দেখতে পান।</Muted>
      </div>

      <div className="mt-4">
        <UploadBox />
      </div>

      <div className="mt-4">
        <QueryView query={reports}>
          {(data) => (
            <>
              <div className="space-y-2.5">
                {data.files.map((file) => (
                  <FileRow key={file.id} file={file} />
                ))}
              </div>
              <Card className="mt-4 border-apricot-soft bg-blush">
                <div className="text-[13.5px] font-bold text-warm">
                  ডাক্তারের নোট
                </div>
                <p className="mt-1 text-[12.5px] leading-relaxed text-ink-soft">
                  {data.note}
                </p>
              </Card>
            </>
          )}
        </QueryView>
      </div>
    </main>
  );
}

function UploadBox() {
  const inputRef = useRef<HTMLInputElement>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const queryClient = useQueryClient();

  async function onPick(files: FileList | null) {
    const file = files?.[0];
    if (!file) return;
    setBusy(true);
    setMessage(null);
    try {
      await api.uploadReport(file, file.name);
      await queryClient.invalidateQueries({ queryKey: ["reports"] });
      setMessage("রিপোর্ট আপলোড হয়েছে 🤍");
    } catch {
      setMessage("আপলোড ব্যর্থ। আবার চেষ্টা করুন।");
    } finally {
      setBusy(false);
      if (inputRef.current) inputRef.current.value = "";
    }
  }

  return (
    <>
      <input
        ref={inputRef}
        type="file"
        accept=".pdf,.jpg,.jpeg,.png,application/pdf,image/png,image/jpeg"
        className="hidden"
        onChange={(e) => onPick(e.target.files)}
      />
      <button
        type="button"
        disabled={busy}
        onClick={() => inputRef.current?.click()}
        className="w-full rounded-[15px] border-[1.6px] border-sage bg-[#F3F8F5] p-5 text-center transition active:scale-[0.99]"
      >
        <div className="text-[26px]">{busy ? "⏳" : "⬆️"}</div>
        <div className="mt-1 text-[13px] font-semibold text-pine">
          {busy ? "আপলোড হচ্ছে…" : "নতুন রিপোর্ট আপলোড করুন"}
        </div>
        <div className="text-[11.5px] text-ink-soft">ছবি বা PDF · এনক্রিপ্টেড</div>
      </button>
      {message && (
        <p className="mt-2 text-center text-[12.5px] text-ink-soft">{message}</p>
      )}
    </>
  );
}

function FileRow({ file }: { file: ReportFile }) {
  const interpreted = file.status === "interpreted";

  async function openFile() {
    if (!file.fileUrl) return;
    const blob = await api.reportFileBlob(file.fileUrl);
    window.open(URL.createObjectURL(blob), "_blank");
  }

  return (
    <div className="fade-in flex items-center gap-3 rounded-[15px] border border-line bg-white p-3.5">
      <span className="flex h-10 w-10 items-center justify-center rounded-[11px] bg-sage-soft text-[18px]">
        {file.emoji}
      </span>
      <div className="flex-1">
        <div className="text-[13.5px] font-semibold">{file.title}</div>
        <div className="text-[11.5px] text-ink-soft">
          {file.date} · {bn(file.pages)} পৃষ্ঠা
          {file.fileUrl && (
            <>
              {" · "}
              <button
                type="button"
                onClick={openFile}
                className="font-semibold text-pine underline"
              >
                দেখুন
              </button>
            </>
          )}
        </div>
      </div>
      <span
        className={`rounded-[8px] px-2.5 py-1 text-[11px] font-semibold ${
          interpreted ? "bg-sage-soft text-pine" : "bg-apricot-soft text-warm"
        }`}
      >
        {interpreted ? "ব্যাখ্যা হয়েছে" : "পর্যালোচনায়"}
      </span>
    </div>
  );
}
