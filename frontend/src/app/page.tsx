"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";

import { useAuth } from "@/lib/auth";
import { Loader } from "@/components/ui";

/** Entry: route to the app when signed in, otherwise to login. */
export default function Index() {
  const { status } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (status === "authenticated") router.replace("/welcome");
    if (status === "unauthenticated") router.replace("/login");
  }, [status, router]);

  return (
    <div className="flex min-h-dvh items-center justify-center">
      <Loader />
    </div>
  );
}
