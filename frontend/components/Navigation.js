"use client";

import Link from "next/link";
import { useAuth } from "@/lib/AuthContext";
import { useRouter } from "next/navigation";

export default function Navigation() {
  const { isAuthenticated, user, logout, isAdmin } = useAuth();
  const router = useRouter();

  const handleLogout = async () => {
    try {
      await logout();
      router.push("/");
      window.location.href = "/";
    } catch (error) {
      console.error("Logout process error:", error);
      localStorage.removeItem("token");
      window.location.href = "/";
    }
  };

  return (
    <nav className="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-md border-b border-purple-100 shadow-sm shadow-purple-100/40">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-20">

          {/* Logo */}
          <Link href="/" className="flex items-center gap-3 group">
            <div className="w-12 h-12 rounded-xl flex items-center justify-center shadow-lg group-hover:shadow-xl transition-all group-hover:scale-105"
              style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
              <svg className="w-7 h-7 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M6 2L3 6V20c0 1.1.9 2 2 2h14a2 2 0 002-2V6l-3-4H6zM3 6h18" strokeLinecap="round" strokeLinejoin="round" />
              </svg>
            </div>
            <span className="text-2xl font-black brand-gradient-text">ShopMart</span>          </Link>

          {/* Desktop Navigation */}
          <div className="hidden md:flex items-center gap-8">
            <Link href="/#categories" className="text-gray-600 hover:text-purple-600 font-semibold transition-colors">
              Categories
            </Link>
            <Link href="/#featured" className="text-gray-600 hover:text-purple-600 font-semibold transition-colors">
              Products
            </Link>
            <Link href="/components/about" className="text-gray-600 hover:text-purple-600 font-semibold transition-colors">
              About
            </Link>
          </div>

          {/* Right Side — Auth Actions */}
          <div className="flex items-center gap-4">
            {isAuthenticated ? (
              <div className="flex items-center gap-4">
                <span className="text-gray-700 font-medium">
                  Welcome, {user?.full_name || user?.name}
                </span>

                {isAdmin() ? (
                  <Link href="/components/admin"
                    className="px-4 py-2 font-semibold text-purple-700 hover:text-pink-600 transition-colors">
                    Admin Dashboard
                  </Link>
                ) : (
                  <Link href="/components/customer"
                    className="px-4 py-2 font-semibold text-purple-700 hover:text-pink-600 transition-colors">
                    My Account
                  </Link>
                )}

                <button onClick={handleLogout}
                  className="px-6 py-2.5 bg-gradient-to-r from-rose-500 to-pink-600 text-white rounded-xl font-semibold hover:shadow-lg hover:shadow-pink-200 hover:scale-105 transition-all">
                  Sign Out
                </button>
              </div>
            ) : (
              <>
                <Link href="/login"
                  className="px-4 py-2 text-gray-700 hover:text-purple-600 font-semibold transition-colors">
                  Sign In
                </Link>
                <Link href="/register"
                  className="px-6 py-2.5 text-white rounded-xl font-semibold hover:shadow-lg hover:shadow-purple-300 hover:scale-105 transition-all"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
                  Sign Up
                </Link>
              </>
            )}
          </div>

        </div>
      </div>
    </nav>
  );
}
