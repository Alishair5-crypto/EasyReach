import type { Metadata } from "next";
import Link from "next/link";
import "./globals.css";
import "./design-system.css";
import "./marketing.css";

export const metadata: Metadata = {
  title: {
    default: "EasyReach — AI Sales Workforce",
    template: "%s · EasyReach",
  },
  description:
    "Connect your customer channels and business data to deliver a fast, trustworthy AI sales experience.",
  applicationName: "EasyReach",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}<footer className="developer-footer"><span>Developed by Muhammad Shahzad</span><span>Need Help? <Link href="https://wa.me/923046093592" target="_blank" rel="noopener noreferrer">WhatsApp: 03046093592</Link></span></footer></body>
    </html>
  );
}
