import type { Metadata } from "next";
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
      <body>{children}</body>
    </html>
  );
}
