import type { Metadata } from "next";
import type { ReactNode } from "react";
import { Inter, Space_Grotesk, JetBrains_Mono } from "next/font/google";
import { profile } from "@/data/profile";
import "./globals.css";

const inter = Inter({ subsets: ["latin"], variable: "--font-body", display: "swap" });
const space = Space_Grotesk({ subsets: ["latin"], variable: "--font-display", display: "swap" });
const mono = JetBrains_Mono({ subsets: ["latin"], variable: "--font-mono", display: "swap" });

export const metadata: Metadata = {
  title: `${profile.displayName} — Backend Engineer & Product Builder`,
  description: "I build thoughtful digital products through engineering, architecture, and purposeful design.",
  openGraph: { title: `${profile.displayName} — The Digital Architect`, description: "Backend engineering, software architecture, and practical digital products.", type: "website" },
  icons: { icon: "/favicon.svg" },
};

export default function RootLayout({ children }: Readonly<{ children: ReactNode }>) {
  return <html lang="en" className={`${inter.variable} ${space.variable} ${mono.variable}`}><body>{children}</body></html>;
}
