"use client";

/** Auth context: restores the persisted session, exposes login/logout, and
 *  logs out automatically on any 401 from the API layer. */

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";
import { useRouter } from "next/navigation";

import { session, setOnUnauthorized } from "./api";

type Status = "unknown" | "authenticated" | "unauthenticated";

type AuthState = {
  status: Status;
  phone: string | null;
  login: (token: string, phone: string) => void;
  logout: () => void;
};

const AuthContext = createContext<AuthState | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [status, setStatus] = useState<Status>("unknown");
  const [phone, setPhone] = useState<string | null>(null);

  useEffect(() => {
    // One-time session restore from localStorage — must run client-side after
    // hydration (SSR renders the "unknown" state), so an effect is the right
    // place despite the cascading-render lint heuristic.
    const token = session.token();
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setPhone(session.phone());
    setStatus(token ? "authenticated" : "unauthenticated");
  }, []);

  const login = useCallback((token: string, ph: string) => {
    session.save(token, ph);
    setPhone(ph);
    setStatus("authenticated");
  }, []);

  const logout = useCallback(() => {
    session.clear();
    setPhone(null);
    setStatus("unauthenticated");
  }, []);

  useEffect(() => {
    setOnUnauthorized(logout);
  }, [logout]);

  const value = useMemo(
    () => ({ status, phone, login, logout }),
    [status, phone, login, logout],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthState {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used inside AuthProvider");
  return ctx;
}

/** Redirects to /login when signed out; renders nothing until resolved. */
export function RequireAuth({ children }: { children: React.ReactNode }) {
  const { status } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (status === "unauthenticated") router.replace("/login");
  }, [status, router]);

  if (status !== "authenticated") {
    return (
      <div className="flex min-h-dvh items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-sage border-t-transparent" />
      </div>
    );
  }
  return <>{children}</>;
}
