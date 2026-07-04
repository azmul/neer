/** Typed client for the Gin backend (/api/v1) — mirrors NeerRepository. */

import type {
  Appointment,
  Article,
  AuthResponse,
  CallSession,
  ChatResponse,
  Clinic,
  ClinicsResponse,
  DailyLog,
  Doctor,
  JourneyStep,
  LabTest,
  MedicationReminder,
  MedicationsResponse,
  OTPResponse,
  Package,
  Prescription,
  QuizQuestion,
  ReportFile,
  ReportsResponse,
  TimeSlot,
  Today,
  UserProfile,
} from "./types";

const BASE =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:8080";
const PREFIX = "/api/v1";

const TOKEN_KEY = "neer_token";
const PHONE_KEY = "neer_phone";

export class ApiError extends Error {
  constructor(
    public readonly path: string,
    public readonly status: number,
  ) {
    super(`API ${path} → HTTP ${status}`);
  }
}

/** Session storage (browser-only; guarded for SSR). */
export const session = {
  token(): string | null {
    if (typeof window === "undefined") return null;
    return localStorage.getItem(TOKEN_KEY);
  },
  phone(): string | null {
    if (typeof window === "undefined") return null;
    return localStorage.getItem(PHONE_KEY);
  },
  save(token: string, phone: string) {
    localStorage.setItem(TOKEN_KEY, token);
    localStorage.setItem(PHONE_KEY, phone);
  },
  clear() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(PHONE_KEY);
  },
};

/** Registered by the auth provider; invoked on any 401 (stale session). */
let onUnauthorized: (() => void) | null = null;
export function setOnUnauthorized(fn: () => void) {
  onUnauthorized = fn;
}

async function request<T>(
  path: string,
  init: RequestInit = {},
  auth = true,
): Promise<T> {
  const headers: Record<string, string> = {
    ...(init.body instanceof FormData
      ? {}
      : { "Content-Type": "application/json" }),
    ...(init.headers as Record<string, string>),
  };
  const token = session.token();
  if (auth && token) headers.Authorization = `Bearer ${token}`;

  const res = await fetch(`${BASE}${PREFIX}${path}`, { ...init, headers });
  if (res.status === 401 && auth) onUnauthorized?.();
  if (!res.ok) throw new ApiError(path, res.status);
  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}

const get = <T>(path: string) => request<T>(path);
const post = <T>(path: string, body?: unknown) =>
  request<T>(path, {
    method: "POST",
    body: body === undefined ? "{}" : JSON.stringify(body),
  });
const del = (path: string) => request<void>(path, { method: "DELETE" });

export const api = {
  // ── Auth (public) ─────────────────────────────────────────────
  requestOtp: (phone: string) =>
    request<OTPResponse>(
      "/auth/request-otp",
      { method: "POST", body: JSON.stringify({ phone }) },
      false,
    ),
  verifyOtp: (phone: string, code: string) =>
    request<AuthResponse>(
      "/auth/verify-otp",
      { method: "POST", body: JSON.stringify({ phone, code }) },
      false,
    ),

  // ── Catalog ───────────────────────────────────────────────────
  doctors: () => get<Doctor[]>("/doctors"),
  slots: () => get<TimeSlot[]>("/slots"),
  packages: () => get<Package[]>("/packages"),
  journey: () => get<JourneyStep[]>("/journey"),
  articles: () => get<Article[]>("/articles"),
  article: (id: string) => get<Article>(`/articles/${id}`),
  tests: () => get<LabTest[]>("/tests"),
  clinics: () => get<ClinicsResponse>("/clinics"),
  quiz: () => get<QuizQuestion[]>("/quiz"),

  // ── Per-user records ──────────────────────────────────────────
  reports: () => get<ReportsResponse>("/reports"),
  uploadReport: (file: File, title: string) => {
    const form = new FormData();
    form.append("file", file);
    form.append("title", title);
    return request<ReportFile>("/reports", { method: "POST", body: form });
  },
  /** Fetches a report's file as a blob (endpoint needs the auth header). */
  reportFileBlob: async (fileUrl: string): Promise<Blob> => {
    const res = await fetch(`${BASE}${PREFIX}${fileUrl}`, {
      headers: { Authorization: `Bearer ${session.token() ?? ""}` },
    });
    if (!res.ok) throw new ApiError(fileUrl, res.status);
    return res.blob();
  },
  prescription: () => get<Prescription>("/prescription"),
  profile: () => get<UserProfile>("/profile"),

  // ── Chat ──────────────────────────────────────────────────────
  chat: () => get<ChatResponse>("/chat"),
  chatReply: (text: string, turn: number) =>
    post<{ text: string; time: string }>("/chat/reply", { text, turn }),

  // ── Appointments + video call ─────────────────────────────────
  appointments: () => get<Appointment[]>("/appointments"),
  book: (doctorId: string, slotId: string, mode = "video") =>
    post<Appointment>("/appointments", { doctorId, slotId, mode }),
  cancelAppointment: (id: string) => del(`/appointments/${id}`),
  startCall: (appointmentId: string) =>
    post<CallSession>(`/appointments/${appointmentId}/call`),

  // ── Daily logs ────────────────────────────────────────────────
  dailyLogs: () => get<DailyLog[]>("/logs"),
  createDailyLog: (log: {
    date: string;
    mood: string;
    symptoms: string[];
    note: string;
  }) => post<DailyLog>("/logs", log),

  // ── Medications + today ───────────────────────────────────────
  medications: () => get<MedicationsResponse>("/medications"),
  markDoseTaken: (id: string) =>
    post<MedicationReminder>(`/medications/${id}/taken`),
  today: () => get<Today>("/today"),
};

export type { Clinic };
