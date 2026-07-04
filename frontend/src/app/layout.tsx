import type { Metadata } from "next";
import { Hind_Siliguri, Tiro_Bangla } from "next/font/google";
import "./globals.css";

import { Providers } from "@/components/providers";

const tiro = Tiro_Bangla({
  weight: "400",
  subsets: ["bengali"],
  variable: "--font-tiro",
});

const hind = Hind_Siliguri({
  weight: ["300", "400", "500", "600", "700"],
  subsets: ["bengali"],
  variable: "--font-hind",
});

export const metadata: Metadata = {
  title: "নীড় — গোপনে, আপনার পাশে",
  description:
    "নীড় — a privacy-first fertility-care companion for Bangladeshi couples.",
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="bn" className={`${tiro.variable} ${hind.variable} antialiased`}>
      <body>
        <Providers>
          <div className="app-column">{children}</div>
        </Providers>
      </body>
    </html>
  );
}
