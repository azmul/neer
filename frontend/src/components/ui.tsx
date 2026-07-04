"use client";

/** Shared design-system pieces — web counterparts of mobile's widgets/. */

import { type ReactNode } from "react";
import { type UseQueryResult } from "@tanstack/react-query";

export function SectionLabel({ children }: { children: ReactNode }) {
  return (
    <div className="text-[11px] font-bold uppercase tracking-[2px] text-sage">
      {children}
    </div>
  );
}

export function ScreenTitle({ children }: { children: ReactNode }) {
  return (
    <h1 className="font-display text-[22px] leading-snug text-pine-deep">
      {children}
    </h1>
  );
}

export function Muted({
  children,
  center = false,
  size = "text-[12.5px]",
}: {
  children: ReactNode;
  center?: boolean;
  size?: string;
}) {
  return (
    <p className={`${size} leading-relaxed text-ink-soft ${center ? "text-center" : ""}`}>
      {children}
    </p>
  );
}

export function Card({
  children,
  className = "",
  onClick,
}: {
  children: ReactNode;
  className?: string;
  onClick?: () => void;
}) {
  const base = `rounded-[18px] border border-line bg-white p-4 ${className}`;
  if (!onClick) return <div className={base}>{children}</div>;
  return (
    <button type="button" onClick={onClick} className={`${base} block w-full text-left transition active:scale-[0.98]`}>
      {children}
    </button>
  );
}

type ButtonVariant = "primary" | "alt" | "ghost";

export function Button({
  children,
  onClick,
  variant = "primary",
  disabled = false,
  type = "button",
  className = "",
}: {
  children: ReactNode;
  onClick?: () => void;
  variant?: ButtonVariant;
  disabled?: boolean;
  type?: "button" | "submit";
  className?: string;
}) {
  const styles: Record<ButtonVariant, string> = {
    primary: "bg-pine text-white",
    alt: "bg-apricot text-apricot-ink",
    ghost: "border border-line bg-white text-pine",
  };
  return (
    <button
      type={type}
      onClick={onClick}
      disabled={disabled}
      className={`w-full rounded-[15px] px-4 py-3.5 text-[14px] font-semibold transition active:scale-[0.98] disabled:opacity-45 ${styles[variant]} ${className}`}
    >
      {children}
    </button>
  );
}

export function Pill({
  leading,
  label,
  warm = false,
}: {
  leading?: string;
  label: string;
  warm?: boolean;
}) {
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 text-[11.5px] font-semibold ${
        warm ? "bg-apricot-soft text-warm" : "bg-sage-soft text-pine"
      }`}
    >
      {leading && <span>{leading}</span>}
      {label}
    </span>
  );
}

export function ReassureBanner({
  emoji,
  children,
}: {
  emoji: string;
  children: ReactNode;
}) {
  return (
    <div className="flex items-start gap-2.5 rounded-[13px] bg-sage-soft/60 p-3.5">
      <span className="text-[17px]">{emoji}</span>
      <p className="text-[12.5px] leading-relaxed text-pine-deep">{children}</p>
    </div>
  );
}

export function Loader() {
  return (
    <div className="flex justify-center p-10">
      <div className="h-8 w-8 animate-spin rounded-full border-2 border-sage border-t-transparent" />
    </div>
  );
}

export function ErrorBox({ onRetry }: { onRetry?: () => void }) {
  return (
    <div className="p-7 text-center">
      <p className="text-[14px] font-semibold text-pine-deep">
        কিছু একটা সমস্যা হয়েছে।
      </p>
      <p className="mt-1 text-[12.5px] text-ink-soft">
        একটু পরে আবার চেষ্টা করুন।
      </p>
      {onRetry && (
        <button
          type="button"
          onClick={onRetry}
          className="mt-3 text-[13px] font-semibold text-pine underline"
        >
          আবার চেষ্টা করুন
        </button>
      )}
    </div>
  );
}

/** Renders a react-query result with the shared loading/error states —
 *  web counterpart of mobile's AsyncValueView. */
export function QueryView<T>({
  query,
  children,
}: {
  query: UseQueryResult<T>;
  children: (data: T) => ReactNode;
}) {
  if (query.isPending) return <Loader />;
  if (query.isError) return <ErrorBox onRetry={() => query.refetch()} />;
  return <>{children(query.data)}</>;
}

export function PaymentRow({
  label,
  amount,
}: {
  label: string;
  amount: string;
}) {
  return (
    <div className="flex items-center justify-between rounded-[15px] border border-line bg-white px-4 py-3.5">
      <div>
        <div className="text-[13px] font-semibold text-pine-deep">{label}</div>
        <div className="text-[11px] text-ink-soft">bKash · Nagad</div>
      </div>
      <div className="font-display text-[19px] text-pine-deep">{amount}</div>
    </div>
  );
}

export function Toggle({
  value,
  onChange,
}: {
  value: boolean;
  onChange: (v: boolean) => void;
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={value}
      onClick={() => onChange(!value)}
      className={`relative h-[26px] w-[46px] rounded-full transition ${value ? "bg-pine" : "bg-line"}`}
    >
      <span
        className={`absolute top-[3px] h-[20px] w-[20px] rounded-full bg-white transition-all ${
          value ? "left-[23px]" : "left-[3px]"
        }`}
      />
    </button>
  );
}

export function GradientHeader({
  children,
  className = "",
  rounded = false,
}: {
  children: ReactNode;
  className?: string;
  rounded?: boolean;
}) {
  return (
    <div
      className={`grad-header px-6 pb-8 pt-12 ${rounded ? "rounded-b-[26px]" : ""} ${className}`}
    >
      {children}
    </div>
  );
}
