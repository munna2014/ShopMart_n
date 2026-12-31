"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import api from "@/lib/axios";
import PasswordInput from "@/components/PasswordInput";

export default function Register() {
  const router = useRouter();
  const [formData, setFormData] = useState({
    name: "",
    email: "",
    password: "",
    password_confirmation: "",
  });
  const [loading, setLoading] = useState(false);
  const [errors, setErrors] = useState({});
  const [pendingEmail, setPendingEmail] = useState("");
  const [pendingMessage, setPendingMessage] = useState("");
  const [pendingResendLoading, setPendingResendLoading] = useState(false);

  const validateForm = () => {
    const newErrors = {};
    if (!formData.name.trim()) newErrors.name = ["Name is required"];
    if (!formData.email.trim()) newErrors.email = ["Email is required"];
    else if (!/\S+@\S+\.\S+/.test(formData.email)) newErrors.email = ["Email is invalid"];
    if (!formData.password) newErrors.password = ["Password is required"];
    else if (formData.password.length < 4) newErrors.password = ["Password must be at least 4 characters"];
    if (formData.password !== formData.password_confirmation)
      newErrors.password_confirmation = ["Passwords do not match"];
    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleChange = (e) => setFormData({ ...formData, [e.target.id]: e.target.value });

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setErrors({});
    setPendingEmail("");
    setPendingMessage("");
    if (!validateForm()) { setLoading(false); return; }
    try {
      const response = await api.post("/register", formData);
      if (response.status === 201 || response.status === 200) {
        if (typeof window !== "undefined") {
          if (response.data?.email_sent === false) sessionStorage.setItem("otp_email_failed", "1");
          else sessionStorage.removeItem("otp_email_failed");
        }
        router.push(`/verify-otp?email=${encodeURIComponent(formData.email)}`);
      }
    } catch (error) {
      if (error.response && error.response.status === 422) {
        const responseErrors = error.response.data.errors || {};
        const fallbackMessage = error.response.data?.message || "";
        if (Object.keys(responseErrors).length === 0 && fallbackMessage) {
          if (fallbackMessage.toLowerCase().includes("email")) responseErrors.email = [fallbackMessage];
          else responseErrors.general = [fallbackMessage];
        }
        setErrors(responseErrors);
        const emailMessage = responseErrors.email?.[0] || fallbackMessage || "";
        if (emailMessage.toLowerCase().includes("pending verification")) {
          setPendingEmail(formData.email.trim());
          setPendingMessage(emailMessage);
        }
      } else {
        setErrors({ general: ["Something went wrong. Please try again."] });
      }
      console.warn("Register Error:", error);
    } finally {
      setLoading(false);
    }
  };

  const handlePendingResend = async () => {
    if (!pendingEmail) return;
    setPendingResendLoading(true);
    try {
      const response = await api.post("/resend-otp", { email: pendingEmail });
      if (typeof window !== "undefined") {
        if (response.data?.email_sent === false) sessionStorage.setItem("otp_email_failed", "1");
        else sessionStorage.removeItem("otp_email_failed");
      }
      router.push(`/verify-otp?email=${encodeURIComponent(pendingEmail)}`);
    } catch (error) {
      alert(error.response?.data?.message || "Failed to resend OTP.");
    } finally {
      setPendingResendLoading(false);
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

            <Link href="/login"
              className="px-4 py-2 text-sm font-semibold rounded-xl text-white transition-all hover:shadow-lg hover:shadow-purple-200 hover:scale-105"
              style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
              Sign In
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
            <div className="absolute -bottom-20 -left-20 w-56 h-56 rounded-full bg-white/10 blur-3xl pointer-events-none" />
            <div className="absolute -top-16 -right-16 w-48 h-48 rounded-full bg-white/10 blur-2xl pointer-events-none" />

            <div className="relative">
              <span className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 border border-white/20 text-xs font-semibold text-white/90 mb-6">
                <span className="w-1.5 h-1.5 rounded-full bg-white animate-pulse" />
                Join ShopMart
              </span>
              <h2 className="text-3xl font-black tracking-tight leading-tight mb-4">
                Start shopping smarter today.
              </h2>
              <p className="text-sm text-white/90 leading-relaxed">
                Create your free account to unlock faster checkout, order tracking, coupons, and loyalty rewards.
              </p>
            </div>

            <div className="relative space-y-4 pt-8 border-t border-white/20 text-xs text-white/90">
              {[
                { path: "M5 13l4 4L19 7", label: "Instant email OTP verification" },
                { path: "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M12 3v12m0 0l-4-4m4 4l4-4", label: "Save addresses & wishlists effortlessly" },
                { path: "M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z M7 7h.01", label: "Member-only discounts & early deals" },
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
          <div className="lg:col-span-7 p-6 sm:p-10">
            <div className="mb-7">
              <h1 className="text-2xl sm:text-3xl font-black tracking-tight text-zinc-950 mb-1.5">Create account</h1>
              <p className="text-sm text-zinc-500">Fill in your details below to get started.</p>
            </div>

            <form onSubmit={handleSubmit} className="space-y-4">
              {errors?.general && (
                <div className="p-3.5 bg-rose-50 border border-rose-200 rounded-xl text-rose-700 text-sm font-medium">
                  {errors.general[0]}
                </div>
              )}

              {/* Full name */}
              <div className="space-y-1.5">
                <label htmlFor="name" className="text-sm font-semibold text-zinc-700 block">Full name</label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-3.5 flex items-center text-zinc-400 pointer-events-none">
                    <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" strokeLinecap="round" />
                      <circle cx="12" cy="7" r="4" />
                    </svg>
                  </span>
                  <input
                    id="name" type="text" value={formData.name} onChange={handleChange} required
                    placeholder="John Doe"
                    className={`w-full pl-10 pr-4 py-2.5 bg-zinc-50 border rounded-xl text-sm text-zinc-900 placeholder-zinc-400 focus:bg-white focus:ring-2 outline-none transition-all ${
                      errors?.name
                        ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                        : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                    }`}
                  />
                </div>
                {errors?.name && <p className="text-xs text-rose-600 font-medium">{errors.name[0]}</p>}
              </div>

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
                    value={formData.email} onChange={handleChange} required
                    placeholder="you@example.com"
                    className={`w-full pl-10 pr-4 py-2.5 bg-zinc-50 border rounded-xl text-sm text-zinc-900 placeholder-zinc-400 focus:bg-white focus:ring-2 outline-none transition-all ${
                      errors?.email
                        ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                        : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                    }`}
                  />
                </div>
                {errors?.email && <p className="text-xs text-rose-600 font-medium">{errors.email[0]}</p>}

                {pendingEmail && (
                  <div className="mt-2.5 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-900">
                    <p className="font-medium">{pendingMessage}</p>
                    <div className="mt-2.5 flex flex-wrap gap-2">
                      <button type="button"
                        onClick={() => router.push(`/verify-otp?email=${encodeURIComponent(pendingEmail)}`)}
                        className="px-3.5 py-1.5 rounded-lg text-white text-xs font-semibold transition-all hover:scale-105"
                        style={{ background: "linear-gradient(135deg, #7c3aed, #db2777)" }}>
                        Verify Now
                      </button>
                      <button type="button" onClick={handlePendingResend} disabled={pendingResendLoading}
                        className="px-3.5 py-1.5 rounded-lg border border-amber-300 bg-white text-amber-900 text-xs font-semibold hover:bg-amber-100/60 transition-colors disabled:opacity-60">
                        {pendingResendLoading ? "Sending…" : "Resend Code"}
                      </button>
                    </div>
                  </div>
                )}
              </div>

              {/* Passwords */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div className="space-y-1.5">
                  <label htmlFor="password" className="text-sm font-semibold text-zinc-700 block">Password</label>
                  <PasswordInput
                    id="password" name="password" value={formData.password} onChange={handleChange} required
                    className={`px-4 py-2.5 bg-zinc-50 border rounded-xl text-sm focus:bg-white focus:ring-2 transition-all ${
                      errors?.password
                        ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                        : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                    }`}
                    placeholder="Min. 8 characters"
                    error={errors?.password?.[0]}
                  />
                </div>
                <div className="space-y-1.5">
                  <label htmlFor="password_confirmation" className="text-sm font-semibold text-zinc-700 block">Confirm password</label>
                  <PasswordInput
                    id="password_confirmation" name="password_confirmation"
                    value={formData.password_confirmation} onChange={handleChange} required
                    className={`px-4 py-2.5 bg-zinc-50 border rounded-xl text-sm focus:bg-white focus:ring-2 transition-all ${
                      errors?.password_confirmation
                        ? "border-rose-300 focus:border-rose-500 focus:ring-rose-500/20"
                        : "border-zinc-200 focus:border-purple-500 focus:ring-purple-500/20"
                    }`}
                    placeholder="Repeat password"
                    error={errors?.password_confirmation?.[0]}
                  />
                </div>
              </div>

              <button
                type="submit" disabled={loading}
                className="w-full flex items-center justify-center gap-2 py-3 px-4 mt-2 rounded-xl text-sm font-bold text-white transition-all hover:shadow-lg hover:shadow-purple-200 hover:scale-[1.01] disabled:opacity-50 disabled:cursor-not-allowed"
                style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
              >
                {loading && (
                  <svg className="animate-spin h-4 w-4 text-white" viewBox="0 0 24 24" fill="none">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
                  </svg>
                )}
                {loading ? "Creating Account…" : "Create Account"}
              </button>
            </form>

            <p className="mt-6 text-center text-sm text-zinc-500">
              Already have an account?{" "}
              <Link href="/login" className="font-bold text-purple-600 hover:text-pink-600 transition-colors">
                Sign in
              </Link>
            </p>
          </div>

        </div>
      </div>
    </div>
  );
}
