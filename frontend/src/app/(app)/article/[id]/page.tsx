"use client";

import { useParams, useRouter } from "next/navigation";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { Button, Card, QueryView } from "@/components/ui";

/** Article reader — full-screen overlay opened from the Learn list. */
export default function ArticlePage() {
  const { id } = useParams<{ id: string }>();
  const router = useRouter();
  const query = useQuery({
    queryKey: ["article", id],
    queryFn: () => api.article(id),
  });

  return (
    <main className="min-h-dvh pb-8">
      <QueryView query={query}>
        {(article) => (
          <>
            <div
              className="relative flex min-h-[190px] items-end p-6 pt-14"
              style={{
                background: `linear-gradient(135deg, ${article.gradient[0]}, ${article.gradient[1] ?? article.gradient[0]})`,
              }}
            >
              <button
                type="button"
                onClick={() => router.back()}
                className="absolute left-4 top-4 flex h-9 w-9 items-center justify-center rounded-full bg-white/20 text-white"
                aria-label="ফিরে যান"
              >
                ←
              </button>
              <h1 className="font-display text-[24px] leading-snug text-white">
                {article.title}
              </h1>
            </div>

            <div className="px-6 pt-4">
              <div className="text-[10.5px] font-bold uppercase tracking-widest text-sage">
                {article.tag}
              </div>

              {article.blocks.map((block, i) =>
                block.isHeading ? (
                  <h2
                    key={i}
                    className="mt-4 font-display text-[18px] text-pine-deep"
                  >
                    {block.text}
                  </h2>
                ) : (
                  <p
                    key={i}
                    className="mt-3 text-[14px] leading-[1.75] text-ink"
                  >
                    {block.text}
                  </p>
                ),
              )}

              <Card className="mt-5 border-blush bg-blush text-center">
                <p className="text-[13px] font-medium text-pine-deep">
                  এই বিষয়ে কথা বলতে চান? গোপনে, একজন বিশেষজ্ঞের সঙ্গে।
                </p>
                <div className="mt-2.5">
                  <Button variant="alt" onClick={() => router.push("/book")}>
                    গোপন পরামর্শ নিন
                  </Button>
                </div>
              </Card>
            </div>
          </>
        )}
      </QueryView>
    </main>
  );
}
