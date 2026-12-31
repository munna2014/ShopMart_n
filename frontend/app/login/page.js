"use client";

import { useState, useEffect, Suspense } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useAuth } from "@/lib/AuthContext";
import PasswordInput from "@/components/PasswordInput";

function getSafeRedirect(rawRedirect) {
  if (!rawRedirect || typeof rawRedirect !== "string") return "/";
  const trimmed = rawRedirect.trim();
  if (!trimmed.startsWith("/") || trimmed.startsWith("//") || trimmed.includes(":\\")) return "/";
  return trimmed;
}

function LoginContent() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const { login: authLogin, isAuthenticated, isAdmin } = useAuth();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [errors, setErrors] = useState({});
  const [rememberMe, setRememberMe] = useState(false);

  useEffect(() => {
    if (isAuthenticated) {
      if (isAdmin()) {
        router.push("/components/admin");
      } else {
        const redirectTo = getSafeRedirect(searchParams.get("redirect"));
        router.push(redirectTo);
      }
    }
  }, [isAuthenticated, router, isAdmin, searchParams]);

  const validateForm = () => {
    const newErrors = {};
    if (!email.trim()) newErrors.email = ["Email is required"];
    else if (!/\S+@\S+\.\S+/.test(email)) newErrors.email = ["Email is invalid"];
    if (!password) newErrors.password = ["Password is required"];
    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setErrors({});
    if (!validateForm()) { setLoading(false); return; }
    try {
      const result = await authLogin(email, password);
      if (result.success) {
        if (result.user.roles?.some(role => role.name === "admin")) {
          router.push("/components/admin");
        } else {
          const redirectTo = getSafeRedirect(searchParams.get("redirect"));
          router.push(redirectTo);
        }
      } else {
        setErrors({ general: [result.error] });
      }
    } catch (error) {
      setErrors({ general: ["Login failed. Please try again."] });
      console.error("Login Error:", error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex flex-col relative" style={{ background: "linear-gradient(135deg, #faf5ff 0%, #fdf2f8 50%, #fff7ed 100%)" }}>

      {/* Nav */}
      <nav className="sticky top-0 z-50 bg-white/80 backdrop-blur-md border-b border-purple-100/80">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <Link href="/" className="flex items-center gap-2.5 group">
              <div className="w-9 h-9 rounded-xl flex items-center justify-center shadow-sm transition-transform group-hover:scale-105"
                style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
                <svg className="w-5 h-5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M6 2L3 6V20c0 1.1.9 2 2 2h14a2 2 0 002-2V6l-3-4H6zM3 6h18" strokeLinecap="round" strokeLinejoin="round" />
                </svg>
              </div>
              <span className="text-lg font-black brand-gradient-text">ShopMart</span>
            </Link>

            <div className="hidden md:flex items-center gap-7 text-sm font-medium text-zinc-600">
              <Link href="/#categories" className="hover:text-purple-600 transition-colors">Categories</Link>
              <Link href="/products"    className="hover:text-purple-600 transition-colors">Products</Link>
              <Link href="/components/about" className="hover:text-purple-600 transition-colors">About</Link>
            </div>

            <Link href="/register"
              className="px-4 py-2 text-sm font-semibold rounded-xl text-white transition-all hover:shadow-lg hover:shadow-purple-200 hover:scale-105"
              style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
              Sign Up
            </Link>
          </div>
        </div>
      </nav>

      {/* Auth Card */}
      <div className="flex-1 flex items-center justify-center px-3 sm:px-4 py-6 sm:py-12">
        <div className="w-full max-w-4xl grid grid-cols-1 lg:grid-cols-12 rounded-2xl sm:rounded-3xl overflow-hidden bg-white border border-purple-100 shadow-xl shadow-purple-100/40">

          {/* Left Brand Panel */}
          <div className="hidden lg:flex lg:col-span-5 flex-col justify-between p-10 text-white relative overflow-hidden"
            style={{ background: "linear-gradient(145deg, #7c3aed 0%, #db2777 60%, #f97316 100%)" }}>
            <div className="absolute -top-20 -right-20 w-56 h-56 rounded-full bg-white/10 blur-3xl pointer-events-none" />
            <div className="absolute -bottom-16 -left-16 w-48 h-48 rounded-full bg-white/10 blur-2xl pointer-events-none" />

            <div className="relative">
              <span className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 border border-white/20 text-xs font-semibold text-white/90 mb-6">
                <span className="w-1.5 h-1.5 rounded-full bg-white animate-pulse" />
                Trusted Marketplace
              </span>
              <h2 className="text-3xl font-black tracking-tight leading-tight mb-4">
                Welcome back to ShopMart.
              </h2>
              <p className="text-sm text-white/90 leading-relaxed">
                Track orders, redeem loyalty rewards, apply exclusive coupons, and check out faster.
              </p>
            </div>

            <div className="relative space-y-4 pt-8 border-t border-white/20 text-xs text-white/90">
              {[
                {
                  path: "M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z",
                  label: "Protected payments & encrypted accounts",
                },
                {
                  path: "M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4",
                  label: "Real-time shipment tracking & updates",
                },
                {
                  path: "M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14 2 9.27l6.91-1.01L12 2z",
                  label: "Earn 5% back in loyalty points",
                },
              ].map((item, i) => (
                <div key={i} className="flex items-center gap-3">
                  <div className="w-8 h-8 rounded-lg bg-white/15 flex items-center justify-center shrink-0">
                    <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d={item.path} strokeLinecap="round" strokeLinejoin="round" />
                    </svg>
                  </div>
                  <span>{item.label}</span>
                </div>
              ))}
            </div>
          </div>

          {/* Right Form Panel */}
          <div className="lg:col-span-7 p-6 sm:p-12">
            <div className="mb-8">
              <h1 className="text-2xl sm:text-3xl font-black tracking-tight text-zinc-950 mb-1.5">Sign in</h1>
              <p className="text-sm text-zinc-500">Enter your email and password to access your account.</p>
            </div>

            <form onSubmit={handleSubmit} className="space-y-5">
              {errors?.general && (
                <div className="p-3.5 bg-rose-50 border border-rose-200 rounded-xl text-rose-700 text-sm font-medium flex items-center gap-2.5">
                  <svg className="w-4 h-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <circle cx="12" cy="12" r="10" /><path d="M12 8v4m0 4h.01" strokeLinecap="round" />
                  </svg>
                  <span>{errors.general[0]}</span>
                </div>
              )}

              {/* Email */}
              <div className="space-y-1.5">
                <label htmlFor="email" className="text-sm font-semibold text-zinc-700 block">Email address</label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-3.5 flex items-center text-zinc-400 pointer-events-none">
                    <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <rect x="2" y="4" width="20" height="16" rx="2" />
                      <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
                    </svg>
                  </span>
                  <input
                    id="email" type="email" autoComplete="email"
                    value={email} onChange={(e) => setEmail(e.target.value)} required
                    placeholder="you@example.com"
                    className={`w-full pl-10 pr-4 py-3 bg-zinc-50 border rounded-xl text-sm text-zinc-900 placeholder-zinc-400 focus:bg-white focus:ring-2 outline-none transition-all ${
                      errors?.email
                        ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                        : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                    }`}
                  />
                </div>
                {errors?.email && <p className="text-xs text-rose-600 font-medium">{errors.email[0]}</p>}
              </div>

              {/* Password */}
              <div className="space-y-1.5">
                <div className="flex items-center justify-between">
                  <label htmlFor="password" className="text-sm font-semibold text-zinc-700 block">Password</label>
                  <Link href="/forgot-password" className="text-xs font-semibold text-purple-600 hover:text-pink-600 transition-colors">
                    Forgot password?
                  </Link>
                </div>
                <PasswordInput
                  id="password" value={password}
                  onChange={(e) => setPassword(e.target.value)} required
                  className={`px-4 py-3 bg-zinc-50 border rounded-xl text-sm focus:bg-white focus:ring-2 transition-all ${
                    errors?.password
                      ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                      : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                  }`}
                  placeholder="Enter your password"
                  error={errors?.password?.[0]}
                />
              </div>

              {/* Remember me */}
              <div className="flex items-center gap-2 pt-1">
                <input
                  id="remember-me" type="checkbox"
                  checked={rememberMe} onChange={(e) => setRememberMe(e.target.checked)}
                  className="w-4 h-4 rounded border-zinc-300 text-purple-600 focus:ring-purple-500"
                />
                <label htmlFor="remember-me" className="text-sm text-zinc-600 cursor-pointer select-none">
                  Keep me signed in
                </label>
              </div>

              <button
                type="submit" disabled={loading}
                className="w-full flex items-center justify-center gap-2 py-3 px-4 rounded-xl text-sm font-bold text-white transition-all hover:shadow-lg hover:shadow-purple-200 hover:scale-[1.01] disabled:opacity-50 disabled:cursor-not-allowed"
                style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
              >
                {loading && (
                  <svg className="animate-spin h-4 w-4 text-white" viewBox="0 0 24 24" fill="none">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
                  </svg>
                )}
                {loading ? "Signing in…" : "Sign in"}
              </button>
            </form>

            <p className="mt-7 text-center text-sm text-zinc-500">
              New to ShopMart?{" "}
              <Link href="/register" className="font-bold text-purple-600 hover:text-pink-600 transition-colors">
                Create an account
              </Link>
            </p>
          </div>

        </div>
      </div>
    </div>
  );
}

export default function Login() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center" style={{ background: "linear-gradient(135deg, #faf5ff, #fdf2f8, #fff7ed)" }}>
          <div className="animate-spin rounded-full h-10 w-10 border-b-2 border-purple-600" />
        </div>
      }
    >
      <LoginContent />
    </Suspense>
  );
}
