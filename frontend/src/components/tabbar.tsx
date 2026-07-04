"use client";

/** Bottom tab bar — web counterpart of mobile's MainShell (5 branches). */

import Link from "next/link";
import { usePathname } from "next/navigation";

type Tab = { href: string; label: string; icon: React.ReactNode; match: string[] };

function Icon({ d }: { d: string }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" className="h-[22px] w-[22px]">
      <path d={d} />
    </svg>
  );
}

const TABS: Tab[] = [
  {
    href: "/home",
    label: "যাত্রা",
    icon: <Icon d="M3 10.5 12 3l9 7.5M5 9.5V21h14V9.5" />,
    match: ["/home", "/subscribe", "/tests", "/prescription", "/referral", "/learn", "/checkin", "/medications"],
  },
  {
    href: "/book",
    label: "বুকিং",
    icon: <Icon d="M8 2v4M16 2v4M3 9h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z" />,
    match: ["/book"],
  },
  {
    href: "/chat",
    label: "সাপোর্ট",
    icon: <Icon d="M21 12a8 8 0 0 1-8 8H4l2-3a8 8 0 1 1 15-5Z" />,
    match: ["/chat"],
  },
  {
    href: "/reports",
    label: "রিপোর্ট",
    icon: <Icon d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8ZM14 2v6h6M9 13h6M9 17h6" />,
    match: ["/reports"],
  },
  {
    href: "/profile",
    label: "প্রোফাইল",
    icon: <Icon d="M20 21a8 8 0 1 0-16 0M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z" />,
    match: ["/profile"],
  },
];

export function TabBar() {
  const pathname = usePathname();

  return (
    <nav className="sticky bottom-0 z-20 border-t border-line bg-white">
      <div className="flex h-[64px]">
        {TABS.map((tab) => {
          const active = tab.match.some((m) => pathname.startsWith(m));
          return (
            <Link
              key={tab.href}
              href={tab.href}
              className={`flex flex-1 flex-col items-center justify-center gap-0.5 ${
                active ? "text-pine" : "text-ink-soft"
              }`}
            >
              <span className="relative">
                {active && (
                  <span className="absolute -top-1.5 left-1/2 h-[5px] w-[5px] -translate-x-1/2 rounded-full bg-apricot" />
                )}
                {tab.icon}
              </span>
              <span className="text-[10.5px] font-semibold">{tab.label}</span>
            </Link>
          );
        })}
      </div>
    </nav>
  );
}
