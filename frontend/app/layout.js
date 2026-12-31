import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";
import ClientProviders from "@/components/ClientProviders";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata = {
  title: "ShopMart — Modern Everyday Essentials",
  description:
    "Discover curated products, fast delivery, transparent pricing, and effortless checkout on ShopMart.",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body
        className={`${geistSans.variable} ${geistMono.variable} font-sans antialiased bg-[#fafafa] text-zinc-900 min-h-screen relative overflow-x-hidden selection:bg-emerald-600 selection:text-white`}
        suppressHydrationWarning
      >
        <div className="fixed inset-0 -z-10 pointer-events-none storefront-ambient" />

        <div className="app-wrapper flex flex-col min-h-screen">
          <ClientProviders>
            <main className="flex-grow">{children}</main>
          </ClientProviders>
        </div>
      </body>
    </html>
  );
}
