"use client";

import { useRouter } from "next/navigation";
import { useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";
import { taka } from "@/lib/bn";
import { Button, Muted, QueryView } from "@/components/ui";

/** Subscription packages: single consult + the featured journey plan. */
export default function SubscribePage() {
  const router = useRouter();
  const packages = useQuery({ queryKey: ["packages"], queryFn: api.packages });

  return (
    <main className="pb-6">
      <div className="grad-header px-6 pb-7 pt-11 text-center">
        <h1 className="font-display text-[23px] text-on-dark">
          আপনার পথের সঙ্গী বেছে নিন
        </h1>
        <p className="mt-1.5 text-[13px] font-light leading-relaxed text-on-dark-soft">
          একবারের পরামর্শ নয় — পুরো যাত্রায় পাশে থাকার ব্যবস্থা।
        </p>
      </div>

      <div className="px-6 pt-5">
        <QueryView query={packages}>
          {(pkgs) => (
            <>
              {pkgs.map((pkg) => (
                <div key={pkg.id} className="fade-in relative mb-5 mt-3">
                  {pkg.featured && pkg.badge && (
                    <span className="absolute -top-3 left-4 z-10 rounded-full bg-apricot px-3 py-1 text-[11px] font-bold text-apricot-ink">
                      {pkg.badge}
                    </span>
                  )}
                  <div
                    className={`rounded-[20px] border-[1.5px] bg-white p-5 ${
                      pkg.featured
                        ? "border-apricot shadow-lg shadow-apricot/20"
                        : "border-line"
                    }`}
                  >
                    <div className="text-[15px] font-semibold text-pine-deep">
                      {pkg.name}
                    </div>
                    <div className="mt-1 flex items-baseline gap-1">
                      <span className="font-display text-[28px] text-pine-deep">
                        {taka(pkg.price)}
                      </span>
                      <span className="text-[12.5px] text-ink-soft">
                        {pkg.period}
                      </span>
                    </div>
                    <p className="mt-1 text-[12.5px] text-ink-soft">
                      {pkg.description}
                    </p>
                    <ul className="mt-3 space-y-1.5">
                      {pkg.features.map((f) => (
                        <li
                          key={f}
                          className="flex items-start gap-2 text-[13px] text-ink"
                        >
                          <span className="text-sage">✓</span>
                          {f}
                        </li>
                      ))}
                    </ul>
                    <div className="mt-4">
                      <Button
                        variant={pkg.featured ? "alt" : "ghost"}
                        onClick={() => router.push("/book")}
                      >
                        {pkg.featured ? "এই প্যাকেজ শুরু করুন" : "বেছে নিন"}
                      </Button>
                    </div>
                  </div>
                </div>
              ))}
              <Muted center size="text-[11.5px]">
                পেমেন্ট bKash / Nagad · যেকোনো সময় বাতিল করতে পারবেন
              </Muted>
            </>
          )}
        </QueryView>
      </div>
    </main>
  );
}
