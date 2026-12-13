import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = {
  title: "CHM-SFD | نظام إدارة الشكاوى",
  description: "منصة إدارة الشكاوى ومتابعة الصناديق والأنشطة الميدانية"
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="ar" dir="rtl"><body>{children}</body></html>;
}
