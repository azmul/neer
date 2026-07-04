"use client";

import { RequireAuth } from "@/lib/auth";

/** Everything under this group requires a signed-in session. */
export default function AppLayout({ children }: { children: React.ReactNode }) {
  return <RequireAuth>{children}</RequireAuth>;
}
