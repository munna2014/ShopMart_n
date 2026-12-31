"use client";

import { AuthProvider } from "@/lib/AuthContext";
import { ToastProvider } from "@/components/ToastContext";

export default function ClientProviders({ children }) {
  return (
    <AuthProvider>
      <ToastProvider>{children}</ToastProvider>
    </AuthProvider>
  );
}
