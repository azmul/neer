"use client";

import { useEffect, useRef, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import type { DailyCall } from "@daily-co/daily-js";

import { api } from "@/lib/api";
import { Button } from "@/components/ui";

type Phase = "connecting" | "live" | "notConfigured" | "error";

/** Video consult — embeds Daily's prebuilt UI for the appointment's room.
 *  Shows an informational state when the backend has no Daily API key. */
export default function CallPage() {
  const { id } = useParams<{ id: string }>();
  const router = useRouter();
  const frameRef = useRef<HTMLDivElement>(null);
  const callRef = useRef<DailyCall | null>(null);
  const [phase, setPhase] = useState<Phase>("connecting");

  useEffect(() => {
    let cancelled = false;

    async function start() {
      try {
        const session = await api.startCall(id);
        if (cancelled) return;
        if (!session.live) {
          setPhase("notConfigured");
          return;
        }
        const DailyIframe = (await import("@daily-co/daily-js")).default;
        if (cancelled || !frameRef.current) return;
        const call = DailyIframe.createFrame(frameRef.current, {
          showLeaveButton: true,
          iframeStyle: { width: "100%", height: "100%", border: "0" },
        });
        callRef.current = call;
        call.on("left-meeting", () => router.push("/chat"));
        await call.join({
          url: session.roomUrl,
          ...(session.token ? { token: session.token } : {}),
        });
        if (!cancelled) setPhase("live");
      } catch {
        if (!cancelled) setPhase("error");
      }
    }

    start();
    return () => {
      cancelled = true;
      callRef.current?.destroy();
      callRef.current = null;
    };
  }, [id, router]);

  return (
    <main className="grad-call flex min-h-dvh flex-col">
      {phase === "connecting" && (
        <Center>
          <Spinner />
          <p className="mt-4 text-[14px] text-on-dark">কল সংযুক্ত হচ্ছে…</p>
        </Center>
      )}

      {phase === "notConfigured" && (
        <Center>
          <div className="text-[52px]">📹</div>
          <h1 className="mt-4 font-display text-[22px] text-on-dark">
            ভিডিও কল প্রস্তুত
          </h1>
          <p className="mt-2 max-w-[300px] text-center text-[13px] font-light text-on-dark-soft">
            সার্ভারে Daily API key যুক্ত করলে সরাসরি ভিডিও কল চালু হবে।
          </p>
          <div className="mt-5 w-40">
            <Button variant="alt" onClick={() => router.push("/chat")}>
              ঠিক আছে
            </Button>
          </div>
        </Center>
      )}

      {phase === "error" && (
        <Center>
          <p className="text-center text-[14px] text-on-dark">
            কল শুরু করা যায়নি।
            <br />
            আবার চেষ্টা করুন।
          </p>
          <div className="mt-5 w-40">
            <Button variant="alt" onClick={() => router.push("/chat")}>
              ফিরে যান
            </Button>
          </div>
        </Center>
      )}

      {/* Daily's prebuilt UI mounts here. */}
      <div
        ref={frameRef}
        className={phase === "live" ? "min-h-dvh flex-1" : "hidden"}
      />
    </main>
  );
}

function Center({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex flex-1 flex-col items-center justify-center px-7">
      {children}
    </div>
  );
}

function Spinner() {
  return (
    <div className="h-8 w-8 animate-spin rounded-full border-2 border-sage border-t-transparent" />
  );
}
