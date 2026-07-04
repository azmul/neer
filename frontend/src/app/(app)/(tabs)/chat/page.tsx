"use client";

import { useEffect, useRef, useState } from "react";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { Loader, ErrorBox } from "@/components/ui";
import type { ChatMessage } from "@/lib/types";

/** Care-coordinator chat: seed thread from the API + reply round-trips. */
export default function ChatPage() {
  const seed = useQuery({ queryKey: ["chat"], queryFn: api.chat });

  if (seed.isPending) return <Loader />;
  if (seed.isError) return <ErrorBox onRetry={() => seed.refetch()} />;

  return (
    <ChatThread
      coordinatorName={seed.data.coordinatorName}
      coordinatorStatus={seed.data.coordinatorStatus}
      seedMessages={seed.data.messages}
    />
  );
}

function ChatThread({
  coordinatorName,
  coordinatorStatus,
  seedMessages,
}: {
  coordinatorName: string;
  coordinatorStatus: string;
  seedMessages: ChatMessage[];
}) {
  const [messages, setMessages] = useState<ChatMessage[]>(seedMessages);
  const [draft, setDraft] = useState("");
  const [turn, setTurn] = useState(0);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages]);

  async function send() {
    const text = draft.trim();
    if (!text) return;
    setDraft("");
    setMessages((m) => [
      ...m,
      { id: `u${Date.now()}`, text, time: "এখন", fromMe: true },
    ]);
    try {
      const reply = await api.chatReply(text, turn);
      setTurn((t) => t + 1);
      if (reply.text) {
        setMessages((m) => [
          ...m,
          { id: `c${Date.now()}`, text: reply.text, time: reply.time, fromMe: false },
        ]);
      }
    } catch {
      // Silent: the user's message stays; retry on next send.
    }
  }

  return (
    <div className="flex h-[calc(100dvh-64px)] flex-col">
      {/* Header */}
      <div className="flex items-center gap-3 border-b border-line bg-white px-5 py-3.5">
        <span className="flex h-10 w-10 items-center justify-center rounded-full bg-apricot-soft text-[18px]">
          👩🏽
        </span>
        <div>
          <div className="text-[14px] font-semibold text-pine-deep">
            {coordinatorName}
          </div>
          <div className="flex items-center gap-1.5 text-[11.5px] text-sage">
            <span className="h-[7px] w-[7px] rounded-full bg-sage" />
            {coordinatorStatus}
          </div>
        </div>
      </div>

      {/* Thread */}
      <div className="flex-1 space-y-2.5 overflow-y-auto px-5 py-4">
        {messages.map((m) => (
          <div
            key={m.id}
            className={`flex ${m.fromMe ? "justify-end" : "justify-start"}`}
          >
            <div
              className={`max-w-[78%] rounded-[16px] px-3.5 py-2.5 text-[13.5px] leading-relaxed ${
                m.fromMe
                  ? "rounded-br-[4px] bg-pine text-white"
                  : "rounded-bl-[4px] border border-line bg-white text-ink"
              }`}
            >
              {m.text}
              <div
                className={`mt-1 text-[10px] ${m.fromMe ? "text-on-dark-soft" : "text-ink-soft"}`}
              >
                {m.time}
              </div>
            </div>
          </div>
        ))}
        <div ref={bottomRef} />
      </div>

      {/* Composer */}
      <div className="flex items-center gap-2.5 border-t border-line bg-white px-4 py-3">
        <input
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
          onKeyDown={(e) => e.key === "Enter" && send()}
          placeholder="লিখুন…"
          className="flex-1 rounded-full border border-line bg-cream px-4 py-2.5 text-[13.5px] outline-none focus:border-pine"
        />
        <button
          type="button"
          onClick={send}
          className="flex h-10 w-10 items-center justify-center rounded-full bg-pine text-white transition active:scale-95"
          aria-label="পাঠান"
        >
          ➤
        </button>
      </div>
    </div>
  );
}
