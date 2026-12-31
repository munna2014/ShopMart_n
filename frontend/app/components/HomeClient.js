"use client";

import Link from "next/link";
import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/AuthContext";
import api from "@/lib/axios";
import { getPricing } from "@/lib/pricing";
import DiscountCountdown from "@/components/DiscountCountdown";
import ProductImage from "@/components/ProductImage";
import NotificationDropdown from "@/components/NotificationDropdown";
import {
  addGuestItem,
  getGuestCart,
  getGuestCartCount,
  updateGuestItem,
} from "@/lib/guestCart";

export default function HomeClient() {
  const router = useRouter();
  const { logout, isAuthenticated, user, loading } = useAuth();
  const [currentImageSet, setCurrentImageSet] = useState(0);
  const [mounted, setMounted] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [notificationDropdownOpen, setNotificationDropdownOpen] = useState(false);
  const [notifications, setNotifications] = useState([]);
  const [unreadNotifications, setUnreadNotifications] = useState(0);
  const [notificationsLoading, setNotificationsLoading] = useState(false);
  const [notificationsLoaded, setNotificationsLoaded] = useState(false);
  const [hasToken, setHasToken] = useState(false);
  const notificationsCacheKey = user?.id
    ? `customer_notifications_${user.id}`
    : null;
  
  // State for real data
  const [stats, setStats] = useState({
    total_products: 0,
    total_customers: 0,
    total_orders: 0,
  });
  const [categories, setCategories] = useState([]);
  const [featuredProducts, setFeaturedProducts] = useState([]);
  const [dataLoading, setDataLoading] = useState(true);
  const [statsReady, setStatsReady] = useState(false);
  const [addingToCart, setAddingToCart] = useState({});
  const [cartItems, setCartItems] = useState([]);
  const [showSearchSuggestions, setShowSearchSuggestions] = useState(false);
  const [searchSuggestions, setSearchSuggestions] = useState([]);
  const [searchSuggestionsLoading, setSearchSuggestionsLoading] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  // Image sets for rotation
  const imageSets = [
    [
      "https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1483985988355-763728e1935b?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=400&h=400&fit=crop",
    ],
    [
      "https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1491553895911-0055eca6402d?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1560343090-f0409e92791a?w=400&h=400&fit=crop",
    ],
    [
      "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1511556532299-8f662fc26c06?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=400&h=400&fit=crop",
      "https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400&h=400&fit=crop",
    ],
  ];

  // Fetch home page data (always revalidate from API so counts/products stay live)
  const fetchHomeData = async () => {
    try {
      const [statsRes, categoriesRes, productsRes] = await Promise.all([
        api.get('/home/stats'),
        api.get('/home/categories'),
        api.get('/home/featured-products'),
      ]);

      const nextStats = statsRes.data || { total_products: 0, total_customers: 0, total_orders: 0 };
      setStats(nextStats);
      setStatsReady(true);
      if (typeof window !== "undefined") {
        localStorage.setItem("home_stats_cache", JSON.stringify({
          ...nextStats,
          cached_at: new Date().toISOString()
        }));
      }

      const categoriesData = categoriesRes.data.categories || [];
      setCategories(categoriesData);
      localStorage.setItem("home_categories_cache", JSON.stringify({
        data: categoriesData,
        cached_at: new Date().toISOString()
      }));

      const productsData = productsRes.data.products || [];
      setFeaturedProducts(productsData);
      localStorage.setItem("home_featured_products_cache", JSON.stringify({
        data: productsData,
        cached_at: new Date().toISOString()
      }));
    } catch (error) {
      console.error('Error fetching home data:', error);
    } finally {
      setDataLoading(false);
    }
  };

  useEffect(() => {
    setMounted(true);
    if (typeof window !== "undefined") {
      // Load stats from cache
      const cachedStats = localStorage.getItem("home_stats_cache");
      const token = localStorage.getItem("token");
      setHasToken(Boolean(token));
      
      if (cachedStats) {
        try {
          const parsed = JSON.parse(cachedStats);
          // Immediately set stats from cache for instant display
          setStats(parsed);
          setStatsReady(true);
        } catch (error) {
          console.error("Failed to parse cached stats:", error);
        }
      }
      
      // Load categories from cache
      const cachedCategories = localStorage.getItem("home_categories_cache");
      if (cachedCategories) {
        try {
          const parsed = JSON.parse(cachedCategories);
          setCategories(parsed.data || []);
          console.log("Categories loaded immediately from cache:", parsed.data?.length);
        } catch (error) {
          console.error("Failed to parse cached categories:", error);
        }
      }
      
      // Load featured products from cache
      const cachedProducts = localStorage.getItem("home_featured_products_cache");
      if (cachedProducts) {
        try {
          const parsed = JSON.parse(cachedProducts);
          setFeaturedProducts(parsed.data || []);
          console.log("Featured products loaded immediately from cache:", parsed.data?.length);
        } catch (error) {
          console.error("Failed to parse cached featured products:", error);
        }
      }
      
      // If we have all cached data, set loading to false
      if (cachedStats && cachedCategories && cachedProducts) {
        setDataLoading(false);
      }
    }
    // Fetch fresh data in background
    fetchHomeData();
  }, []);

  useEffect(() => {
    if (typeof window === "undefined" || !notificationsCacheKey) {
      return;
    }

    const cached = localStorage.getItem(notificationsCacheKey);
    if (!cached) {
      return;
    }

    try {
      const parsed = JSON.parse(cached);
      if (Array.isArray(parsed.notifications)) {
        setNotifications(parsed.notifications);
      }
      if (typeof parsed.unread_count === "number") {
        setUnreadNotifications(parsed.unread_count);
      }
    } catch (error) {
      console.error("Failed to parse cached notifications:", error);
    }
  }, [notificationsCacheKey]);

  const fetchNotifications = async ({ force = false } = {}) => {
    if (notificationsLoading || (!force && notificationsLoaded)) {
      return;
    }
    try {
      setNotificationsLoading(true);
      const response = await api.get("/notifications");
      const nextNotifications = response.data.notifications || [];
      const nextUnreadCount = response.data.unread_count || 0;
      setNotifications(nextNotifications);
      setUnreadNotifications(nextUnreadCount);
      setNotificationsLoaded(true);

      if (typeof window !== "undefined" && notificationsCacheKey) {
        localStorage.setItem(
          notificationsCacheKey,
          JSON.stringify({
            notifications: nextNotifications,
            unread_count: nextUnreadCount,
            cached_at: new Date().toISOString(),
          })
        );
      }
    } catch (error) {
      console.error("Error fetching notifications:", error);
      setNotifications([]);
      setUnreadNotifications(0);
    } finally {
      setNotificationsLoading(false);
    }
  };

  useEffect(() => {
    if (hasToken) {
      fetchNotifications();
    }
  }, [hasToken]);

  useEffect(() => {
    if (loading) {
      return;
    }
    if (isAuthenticated) {
      setHasToken(true);
      fetchNotifications();
    } else {
      setHasToken(false);
      setUnreadNotifications(0);
    }
  }, [loading, isAuthenticated]);

  const showCustomerNav = isAuthenticated || (loading && hasToken);

  // Rotate images every 3 seconds
  useEffect(() => {
    const interval = setInterval(() => {
      setCurrentImageSet((prev) => (prev + 1) % imageSets.length);
    }, 3000);
    return () => clearInterval(interval);
  }, []);

  const handleSignOut = async () => {
    try {
      console.log("Home page: Starting logout process...");
      await logout();
      console.log("Home page: Logout completed successfully");
      // No need to redirect since we're already on home page
      // The AuthContext will update isAuthenticated state automatically
    } catch (error) {
      console.error("Home page: Logout process error:", error);
      // Force logout even if there's an error
      localStorage.removeItem("token");
      // Force page refresh as fallback
      window.location.reload();
    }
  };

  const handleNotificationClick = async (notification) => {
    if (!notification) {
      return;
    }

    if (!notification.is_read) {
      try {
        await api.patch(`/notifications/${notification.id}/read`);
        setNotifications((prev) =>
          prev.map((item) =>
            item.id === notification.id
              ? { ...item, is_read: true, read_at: new Date().toISOString() }
              : item
          )
        );
        setUnreadNotifications((prev) => Math.max(prev - 1, 0));
      } catch (error) {
        console.error("Error marking notification as read:", error);
      }
    }

    // Navigate to customer page with appropriate tab
    if (notification.order_id) {
      router.push("/components/customer?tab=orders");
    } else {
      router.push("/components/customer?tab=notifications");
    }
  };

  const handleSearchSubmit = (event) => {
    event.preventDefault();
    const trimmed = searchQuery.trim();
    const target = trimmed ? `/products?search=${encodeURIComponent(trimmed)}` : "/products";
    router.push(target);
  };

  useEffect(() => {
    const trimmed = searchQuery.trim();
    if (trimmed.length < 1) {
      setSearchSuggestions([]);
      setSearchSuggestionsLoading(false);
      return;
    }

    let active = true;
    const timeout = setTimeout(async () => {
      try {
        setSearchSuggestionsLoading(true);
        const response = await api.get('/products/suggestions', {
          params: {
            q: trimmed,
            limit: 6,
          },
        });
        if (!active) return;
        setSearchSuggestions(response.data.suggestions || []);
      } catch (error) {
        if (active) {
          setSearchSuggestions([]);
        }
      } finally {
        if (active) {
          setSearchSuggestionsLoading(false);
        }
      }
    }, 200);

    return () => {
      active = false;
      clearTimeout(timeout);
    };
  }, [searchQuery]);

  const fetchCart = async () => {
    try {
      const response = await api.get("/cart");
      const items = response.data.cart?.items || [];
      const mapped = items.map((item) => ({
        id: item.product_id,
        quantity: item.quantity,
      }));
      setCartItems(mapped);
    } catch (error) {
      console.error("Error fetching cart:", error);
      setCartItems([]);
    }
  };

  useEffect(() => {
    if (isAuthenticated) {
      fetchCart();
    } else {
      setCartItems(getGuestCart());
    }
  }, [isAuthenticated]);

  const handleAddToCart = async (product) => {
    if (product.inStock === false || (product.stock || 0) <= 0) {
      return;
    }

    setAddingToCart((prev) => ({ ...prev, [product.id]: true }));
    if (!isAuthenticated) {
      const updated = addGuestItem(product, 1);
      setCartItems(updated);
      setAddingToCart((prev) => ({ ...prev, [product.id]: false }));
      return;
    }

    setCartItems((prev) => {
      const existing = prev.find((item) => item.id === product.id);
      if (existing) {
        return prev.map((item) =>
          item.id === product.id
            ? { ...item, quantity: item.quantity + 1 }
            : item
        );
      }
      return [...prev, { id: product.id, quantity: 1 }];
    });
    try {
      await api.post("/cart/items", { product_id: product.id, quantity: 1 });
    } catch (error) {
      console.error("Error adding to cart:", error);
      alert(error.response?.data?.message || "Failed to add item to cart.");
      fetchCart();
    } finally {
      setAddingToCart((prev) => ({ ...prev, [product.id]: false }));
    }
  };

  const updateCartQuantity = async (productId, nextQuantity) => {
    setCartItems((prev) => {
      if (nextQuantity <= 0) {
        return prev.filter((item) => item.id !== productId);
      }
      return prev.map((item) =>
        item.id === productId ? { ...item, quantity: nextQuantity } : item
      );
    });

    if (!isAuthenticated) {
      const updated = updateGuestItem(productId, nextQuantity);
      setCartItems(updated);
      return;
    }

    try {
      if (nextQuantity <= 0) {
        await api.delete(`/cart/items/${productId}`);
      } else {
        await api.patch(`/cart/items/${productId}`, {
          quantity: nextQuantity,
        });
      }
    } catch (error) {
      console.error("Error updating cart:", error);
      alert(error.response?.data?.message || "Failed to update cart.");
      fetchCart();
    }
  };

  const cartCount = isAuthenticated
    ? cartItems.reduce((sum, item) => sum + (item.quantity || 0), 0)
    : getGuestCartCount();
  const trimmedSearchQuery = searchQuery.trim();

  if (!mounted) return null;

  return (
    <div className="min-h-screen overflow-x-hidden">
      {/* Navigation */}
      <nav className="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-md border-b border-purple-100 shadow-sm shadow-purple-100/40">
        <div className="max-w-7xl mx-auto px-3 sm:px-4 lg:px-8">
          <div className="flex items-center justify-between gap-2 h-14 sm:h-16 md:h-20">
            {/* Logo */}
            <Link href="/" className="flex items-center gap-2 sm:gap-3 group flex-shrink-0">
              <div className="w-8 h-8 sm:w-10 sm:h-10 md:w-12 md:h-12 rounded-lg sm:rounded-xl flex items-center justify-center shadow-lg group-hover:shadow-xl transition-all group-hover:scale-105"
                style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
                <svg
                  className="w-5 h-5 sm:w-6 sm:h-6 md:w-7 md:h-7 text-white"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <path
                    d="M6 2L3 6V20c0 1.1.9 2 2 2h14a2 2 0 002-2V6l-3-4H6zM3 6h18"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                </svg>
              </div>
              <span className="text-base sm:text-xl md:text-2xl font-black brand-gradient-text">
                ShopMart
              </span>            </Link>

            {/* Desktop Navigation - Centered */}
            <div className="hidden lg:flex items-center justify-center flex-1">
              <div className="flex items-center gap-6 xl:gap-8">
                <a
                  href="#categories"
                  className="text-sm xl:text-base text-gray-600 hover:text-purple-600 font-semibold transition-colors"
                >
                  Categories
                </a>
                <a
                  href="#featured"
                  className="text-sm xl:text-base text-gray-600 hover:text-purple-600 font-semibold transition-colors"
                >
                  Products
                </a>
                <a
                  href="/components/about"
                  className="text-sm xl:text-base text-gray-600 hover:text-purple-600 font-semibold transition-colors"
                >
                  About
                </a>
              </div>
            </div>

            {/* Right Side - Search and Auth */}
            <div className="flex items-center gap-1 sm:gap-2 flex-shrink-0">
              {/* Desktop Search */}
              <form
                onSubmit={handleSearchSubmit}
                className="hidden lg:flex items-center gap-2 w-48 xl:w-72"
              >
                <div className="flex-1 relative">
                  <svg
                    className="w-4 h-4 text-zinc-400 absolute left-3 top-1/2 -translate-y-1/2"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                  >
                    <path
                      d="M21 21l-4.35-4.35M11 19a8 8 0 100-16 8 8 0 000 16z"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    />
                  </svg>
                  <input
                    type="text"
                    value={searchQuery}
                    onChange={(event) => setSearchQuery(event.target.value)}
                    onFocus={() => setShowSearchSuggestions(true)}
                    onBlur={() => {
                      setTimeout(() => setShowSearchSuggestions(false), 150);
                    }}
                    placeholder="Search products..."
                    className="w-full pl-9 pr-3 py-1.5 text-sm border border-purple-100 rounded-lg focus:ring-2 focus:ring-purple-400 focus:border-purple-400 outline-none text-gray-900 placeholder-gray-400"
                  />
                  {showSearchSuggestions && trimmedSearchQuery.length >= 1 && (
                    <div className="absolute z-20 mt-2 w-full bg-white border border-purple-100 rounded-lg shadow-lg overflow-hidden divide-y divide-purple-50">
                      {searchSuggestionsLoading ? (
                        <div className="px-3 py-2 text-xs text-zinc-600">
                          Searching...
                        </div>
                      ) : searchSuggestions.length > 0 ? (
                        searchSuggestions.map((product) => (
                          <button
                            key={product.id}
                            type="button"
                            onClick={() => {
                              setSearchQuery(product.name);
                              setShowSearchSuggestions(false);
                              router.push(
                                `/products?search=${encodeURIComponent(product.name)}`
                              );
                            }}
                            className="w-full flex items-center gap-3 text-left px-3 py-2 text-sm text-zinc-700 hover:bg-purple-50 transition-colors group"
                          >
                            <ProductImage
                              src={product.image_url || product.image}
                              alt={product.name}
                              className="w-8 h-8 rounded-md object-cover border border-purple-100 bg-zinc-100"
                            />
                            <span className="font-semibold text-zinc-900">
                              {product.name}
                            </span>
                            <span className="ml-auto text-zinc-400 group-hover:text-purple-500 transition-colors">
                              <svg
                                className="w-4 h-4"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                strokeWidth="2"
                                strokeLinecap="round"
                                strokeLinejoin="round"
                                aria-hidden="true"
                              >
                                <path d="M7 17L17 7M7 7h10v10" />
                              </svg>
                            </span>
                          </button>
                        ))
                      ) : (
                        <div className="px-3 py-2 text-xs text-zinc-600">
                          No products found.
                        </div>
                      )}
                    </div>
                  )}
                </div>
                <button
                  type="submit"
                  className="px-3 py-1.5 text-white rounded-lg text-xs font-semibold hover:opacity-90 transition-colors"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777)" }}
                >
                  Search
                </button>
              </form>

              {/* Auth Section */}
              {loading && !showCustomerNav ? null : showCustomerNav ? (
                <>
                  <div className="relative">
                    <button
                      onClick={() => {
                        setNotificationDropdownOpen((prev) => !prev);
                        setMenuOpen(false);
                      }}
                      className="relative p-1.5 sm:p-2 text-purple-600 hover:text-purple-700 transition-colors"
                      aria-label="Notifications"
                    >
                      <svg
                        className="w-5 h-5 sm:w-6 sm:h-6"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                      >
                        <path
                          d="M18 8a6 6 0 10-12 0c0 7-3 9-3 9h18s-3-2-3-9m-4.27 13a2 2 0 01-3.46 0"
                          strokeLinecap="round"
                          strokeLinejoin="round"
                        />
                      </svg>
                      {unreadNotifications > 0 && (
                        <span className="absolute -top-1 -right-1 min-w-[16px] sm:min-w-[18px] h-4 sm:h-5 px-1 rounded-full bg-rose-500 text-white text-[9px] sm:text-[10px] font-bold flex items-center justify-center">
                          {unreadNotifications > 99 ? "99+" : unreadNotifications}
                        </span>
                      )}
                    </button>
                    <NotificationDropdown
                      notifications={notifications}
                      unreadCount={unreadNotifications}
                      onNotificationClick={handleNotificationClick}
                      onSeeAll={() => router.push("/components/customer?tab=notifications")}
                      isOpen={notificationDropdownOpen}
                      onToggle={() => setNotificationDropdownOpen((prev) => !prev)}
                      onClose={() => setNotificationDropdownOpen(false)}
                    />
                  </div>
                  <div className="relative">
                    <button
                      onClick={() => {
                        setMenuOpen((prev) => !prev);
                        setNotificationDropdownOpen(false);
                      }}
                      className="p-1.5 sm:p-2 text-purple-600 hover:text-purple-700 transition-colors"
                      aria-label="Open menu"
                      aria-expanded={menuOpen}
                      aria-haspopup="menu"
                    >
                      <svg
                        className="w-5 h-5 sm:w-6 sm:h-6"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                      >
                        <path d="M4 6h16M4 12h16M4 18h16" strokeLinecap="round" strokeLinejoin="round" />
                      </svg>
                    </button>
                    {menuOpen && (
                      <div className="absolute right-0 mt-2 w-52 sm:w-60 bg-white rounded-xl shadow-lg border border-gray-100 overflow-hidden z-50">
                        <Link
                          href="/components/customer?tab=profile"
                          className="block px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          Personal Info
                        </Link>
                        <Link
                          href="/components/customer?tab=orders"
                          className="block px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          Orders
                        </Link>
                        <Link
                          href="/components/customer?tab=notifications"
                          className="flex items-center justify-between px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          <span>Notifications</span>
                          {unreadNotifications > 0 && (
                            <span className="min-w-[18px] sm:min-w-[20px] h-4 sm:h-5 px-1 rounded-full bg-rose-500 text-white text-[9px] sm:text-[10px] font-bold flex items-center justify-center">
                              {unreadNotifications > 99 ? "99+" : unreadNotifications}
                            </span>
                          )}
                        </Link>
                        <Link
                          href="/products"
                          className="block px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          Products
                        </Link>
                        <Link
                          href="/components/customer?tab=addresses"
                          className="block px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          Addresses
                        </Link>
                        <Link
                          href="/components/customer?tab=settings"
                          className="block px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-zinc-800 hover:bg-purple-50"
                          onClick={() => setMenuOpen(false)}
                        >
                          Settings
                        </Link>
                        <button
                          onClick={() => {
                            setMenuOpen(false);
                            handleSignOut();
                          }}
                          className="w-full text-left px-3 sm:px-4 py-2.5 sm:py-3 text-xs sm:text-sm font-semibold text-red-600 hover:bg-red-50"
                        >
                          Sign Out
                        </button>
                      </div>
                    )}
                  </div>
                </>
              ) : (
                <>
                  {/* Mobile Menu Button for non-authenticated users */}
                  <button
                    onClick={() => setMobileMenuOpen((prev) => !prev)}
                    className="lg:hidden p-1.5 sm:p-2 text-purple-600 hover:text-purple-700 transition-colors"
                    aria-label="Open mobile menu"
                  >
                    <svg
                      className="w-5 h-5 sm:w-6 sm:h-6"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2"
                    >
                      <path d="M4 6h16M4 12h16M4 18h16" strokeLinecap="round" strokeLinejoin="round" />
                    </svg>
                  </button>
                  
                  {/* Desktop Auth Buttons */}
                  <Link
                    href="/login"
                    className="hidden lg:block px-3 sm:px-4 lg:px-6 py-2 sm:py-2.5 text-xs sm:text-sm lg:text-base text-purple-600 font-semibold hover:text-pink-600 transition-colors"
                  >
                    Sign In
                  </Link>
                  <Link
                    href="/register"
                    className="hidden lg:block px-3 sm:px-4 lg:px-6 py-2 sm:py-2.5 text-xs sm:text-sm lg:text-base text-white rounded-lg sm:rounded-xl font-semibold hover:shadow-lg hover:shadow-purple-200 hover:scale-105 transition-all"
                    style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
                  >
                    Sign Up
                  </Link>
                </>
              )}
            </div>
          </div>
        </div>

        {/* Mobile Menu Dropdown for non-authenticated users */}
        {!showCustomerNav && mobileMenuOpen && (
          <div className="lg:hidden border-t border-purple-100 bg-white">
            <div className="px-3 py-2 space-y-1">
              <a
                href="#categories"
                onClick={() => setMobileMenuOpen(false)}
                className="block px-3 py-2.5 text-sm font-semibold text-zinc-800 hover:bg-purple-50 rounded-lg"
              >
                Categories
              </a>
              <a
                href="#featured"
                onClick={() => setMobileMenuOpen(false)}
                className="block px-3 py-2.5 text-sm font-semibold text-zinc-800 hover:bg-purple-50 rounded-lg"
              >
                Products
              </a>
              <a
                href="/components/about"
                onClick={() => setMobileMenuOpen(false)}
                className="block px-3 py-2.5 text-sm font-semibold text-zinc-800 hover:bg-purple-50 rounded-lg"
              >
                About
              </a>
              <div className="pt-2 border-t border-purple-100 space-y-2">
                <Link
                  href="/login"
                  onClick={() => setMobileMenuOpen(false)}
                  className="block px-3 py-2.5 text-sm font-semibold text-purple-600 hover:bg-purple-50 rounded-lg text-center"
                >
                  Sign In
                </Link>
                <Link
                  href="/register"
                  onClick={() => setMobileMenuOpen(false)}
                  className="block px-3 py-2.5 text-sm font-semibold text-white rounded-lg text-center hover:shadow-lg"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
                >
                  Sign Up
                </Link>
              </div>
            </div>
          </div>
        )}
      </nav>

      {/* Hero Section */}
      <section className="relative pt-20 sm:pt-28 md:pt-32 pb-10 sm:pb-20 px-4 sm:px-6 lg:px-8 border-b border-purple-100/60 overflow-hidden" style={{ background: "linear-gradient(135deg, #faf5ff 0%, #fdf2f8 50%, #fff7ed 100%)" }}>
        <div className="absolute inset-0 pointer-events-none storefront-ambient opacity-80" />
        <div className="absolute inset-0 pointer-events-none hero-grid" />

        <div className="relative max-w-7xl mx-auto">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-center">
            {/* Left Copy Column */}
            <div className="lg:col-span-7 text-left">
              <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-purple-200 bg-purple-50/80 text-purple-700 text-[11px] sm:text-xs font-semibold tracking-wide mb-4 sm:mb-6 animate-glow-pulse">
                <span className="w-1.5 h-1.5 rounded-full bg-purple-500 animate-pulse" />
                Curated Everyday Essentials
              </div>

              <h1 className="text-3xl sm:text-5xl lg:text-6xl font-black tracking-tight text-zinc-950 leading-[1.08] mb-3 sm:mb-5">
                Shop smarter.
                <span className="block brand-gradient-text">
                  Live better.
                </span>
              </h1>

              <p className="text-sm sm:text-lg text-zinc-700 max-w-xl leading-relaxed mb-6 sm:mb-8">
                Discover quality products from trusted brands with transparent pricing,
                fast delivery, and effortless checkout.
              </p>

              {/* CTA Buttons */}
              <div className="flex flex-col sm:flex-row sm:items-center gap-2.5 sm:gap-3 mb-7 sm:mb-10">
                <Link
                  href="#featured"
                  className="group w-full sm:w-auto inline-flex items-center justify-center gap-2 px-5 sm:px-6 py-3 rounded-xl text-white text-sm font-bold hover:shadow-lg hover:shadow-purple-200 hover:scale-[1.02] transition-all shadow-sm"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
                >
                  Explore Products
                  <svg
                    className="w-4 h-4 group-hover:translate-x-0.5 transition-transform"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                  >
                    <path d="M5 12H19M19 12L12 5M19 12L12 19" strokeLinecap="round" strokeLinejoin="round" />
                  </svg>
                </Link>

                <a
                  href="#categories"
                  className="w-full sm:w-auto inline-flex items-center justify-center px-5 sm:px-6 py-3 rounded-xl bg-white text-zinc-900 text-sm font-bold border border-purple-200 hover:border-purple-400 hover:bg-purple-50 transition-colors"
                >
                  Browse Categories
                </a>
              </div>

              {/* Clean Stats Row */}
              <div className="grid grid-cols-3 gap-3 sm:flex sm:flex-wrap sm:items-center sm:gap-8 pt-5 sm:pt-6 border-t border-zinc-100">
                <div>
                  <div className="text-xl sm:text-2xl font-black tracking-tight text-zinc-950">
                    {stats.total_products || "0"}
                  </div>
                  <div className="text-[11px] sm:text-xs font-semibold text-zinc-600 mt-0.5">Products</div>
                </div>
                <div className="hidden sm:block w-px h-9 bg-purple-200" />
                <div>
                  <div className="text-xl sm:text-2xl font-black tracking-tight text-zinc-950">
                    {stats.total_customers || "0"}
                  </div>
                  <div className="text-[11px] sm:text-xs font-semibold text-zinc-600 mt-0.5">Customers</div>
                </div>
                <div className="hidden sm:block w-px h-9 bg-purple-200" />
                <div>
                  <div className="text-xl sm:text-2xl font-black tracking-tight text-purple-600">
                    Free
                  </div>
                  <div className="text-[11px] sm:text-xs font-semibold text-zinc-600 mt-0.5">Shipping</div>
                </div>
              </div>
            </div>

            {/* Right Visual Showcase Column */}
            <div className="lg:col-span-5">
              <div className="relative rounded-3xl overflow-hidden border border-purple-100 bg-zinc-100 shadow-xl shadow-purple-100/40 aspect-[4/3] lg:aspect-[5/4]">
                <img
                  src={imageSets[currentImageSet][0]}
                  alt="Featured ShopMart collection"
                  className="w-full h-full object-cover transition-opacity duration-700"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-zinc-950/60 via-zinc-950/10 to-transparent" />
                <div className="absolute bottom-5 left-5 right-5 flex items-end justify-between gap-3">
                  <div>
                    <p className="text-[11px] font-bold uppercase tracking-wider text-purple-300">
                      New Arrivals
                    </p>
                    <p className="text-lg font-bold text-white">
                      Handpicked for your home & style
                    </p>
                  </div>
                  <Link
                    href="/products"
                    className="shrink-0 w-10 h-10 rounded-full bg-white text-zinc-950 flex items-center justify-center hover:bg-purple-50 transition-colors shadow"
                    aria-label="Shop all products"
                  >
                    <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M5 12H19M19 12L12 5M19 12L12 19" strokeLinecap="round" strokeLinejoin="round" />
                    </svg>
                  </Link>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Categories Section */}
      <section id="categories" className="relative py-16 sm:py-20 px-4 sm:px-6 lg:px-8 border-b border-purple-100/60 bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4 mb-10">
            <div>
              <p className="text-xs font-bold uppercase tracking-widest text-purple-600 mb-2">
                Departments
              </p>
              <h2 className="text-2xl sm:text-3xl md:text-4xl font-black tracking-tight text-zinc-950">
                Shop by Category
              </h2>
            </div>
            <Link
              href="/products"
              className="text-sm font-bold text-purple-700 hover:text-pink-600 inline-flex items-center gap-1.5 transition-colors"
            >
              View all products
              <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M5 12h14M12 5l7 7-7 7" strokeLinecap="round" strokeLinejoin="round" />
              </svg>
            </Link>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-3 gap-3 sm:gap-5">
            {dataLoading ? (
              Array.from({ length: 6 }).map((_, index) => (
                <div
                  key={index}
                  className="bg-white rounded-2xl p-6 border border-zinc-200/80"
                >
                  <div className="w-12 h-12 skeleton rounded-xl mb-5"></div>
                  <div className="h-5 skeleton rounded w-2/3 mb-2"></div>
                  <div className="h-3.5 skeleton rounded w-20"></div>
                </div>
              ))
            ) : categories.length === 0 ? (
              <div className="col-span-full text-center py-12">
                <div className="text-zinc-700">
                  <svg
                    className="w-10 h-10 mx-auto mb-3 text-zinc-400"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.75"
                  >
                    <path
                      d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    />
                  </svg>
                  <p className="text-base font-medium text-zinc-700">No categories available</p>
                  <p className="text-sm text-zinc-600">Categories will appear here once added</p>
                </div>
              </div>
            ) : (
              categories.map((category, index) => {
                const rawIcon = typeof category.icon === "string" ? category.icon.trim() : "";
                const iconIsInvalid =
                  rawIcon === "" ||
                  rawIcon === "null" ||
                  rawIcon === "undefined" ||
                  rawIcon.includes("<");
                const iconPath = iconIsInvalid
                  ? "M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
                  : rawIcon;

                const categoryPhotos = {
                  electronics:
                    "https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=900&q=80",
                  fashion:
                    "https://images.unsplash.com/photo-1445205170230-053b83016050?auto=format&fit=crop&w=900&q=80",
                  "home & living":
                    "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=900&q=80",
                  "sports & outdoors":
                    "https://images.unsplash.com/photo-1517649763962-0c623066013b?auto=format&fit=crop&w=900&q=80",
                  "beauty & health":
                    "https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=900&q=80",
                  "books & media":
                    "https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=900&q=80",
                  "kitchen & dining":
                    "https://images.unsplash.com/photo-1556910103-1c02745aae4d?auto=format&fit=crop&w=900&q=80",
                  "toys & games":
                    "https://images.unsplash.com/photo-1587654780291-39c9404d746b?auto=format&fit=crop&w=900&q=80",
                  "office & stationery":
                    "https://images.unsplash.com/photo-1593062096033-9a26b09da705?auto=format&fit=crop&w=900&q=80",
                };
                const fallbackPhotos = Object.values(categoryPhotos);
                const categoryKey = (category.name || "").trim().toLowerCase();
                const bgPhoto =
                  category.image_url ||
                  categoryPhotos[categoryKey] ||
                  fallbackPhotos[index % fallbackPhotos.length];

                return (
                  <Link
                    key={index}
                    href={`/products?category=${encodeURIComponent(category.name || "")}`}
                    className="group relative overflow-hidden rounded-2xl min-h-[140px] sm:min-h-[200px] p-4 sm:p-6 border border-zinc-200/80 shadow-sm hover:shadow-xl hover:-translate-y-0.5 transition-all duration-300 flex flex-col justify-between bg-zinc-900"
                  >
                    <img
                      src={bgPhoto}
                      alt={category.name}
                      loading="lazy"
                      className="absolute inset-0 w-full h-full object-cover transition-transform duration-700 group-hover:scale-110"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-zinc-950/85 via-zinc-950/40 to-zinc-950/20 group-hover:from-zinc-950/90 transition-colors duration-300" />

                    <div className="relative flex items-start justify-between">
                      <div className="w-9 h-9 sm:w-11 sm:h-11 rounded-xl bg-white/15 backdrop-blur-md border border-white/25 text-white flex items-center justify-center group-hover:bg-purple-500 group-hover:border-purple-400 transition-colors shadow-sm">
                        <svg
                          className="w-4 h-4 sm:w-5 sm:h-5"
                          viewBox="0 0 24 24"
                          fill="none"
                          stroke="currentColor"
                          strokeWidth="1.9"
                        >
                          <path d={iconPath} strokeLinecap="round" strokeLinejoin="round" />
                        </svg>
                      </div>
                      <span className="w-7 h-7 sm:w-9 sm:h-9 rounded-full bg-white/15 backdrop-blur-md border border-white/20 text-white flex items-center justify-center group-hover:bg-white group-hover:text-zinc-950 transition-colors">
                        <svg
                          className="w-3.5 h-3.5 sm:w-4 sm:h-4 group-hover:translate-x-0.5 transition-transform"
                          viewBox="0 0 24 24"
                          fill="none"
                          stroke="currentColor"
                          strokeWidth="2"
                        >
                          <path d="M5 12h14M12 5l7 7-7 7" strokeLinecap="round" strokeLinejoin="round" />
                        </svg>
                      </span>
                    </div>

                    <div className="relative">
                      <h3 className="text-sm sm:text-xl font-bold text-white tracking-tight mb-0.5 leading-snug drop-shadow-xs">
                        {category.name}
                      </h3>
                      <p className="text-[11px] sm:text-sm font-medium text-zinc-200">
                        {category.count || 0} items
                      </p>
                    </div>
                  </Link>
                );
              })
            )}
          </div>
        </div>
      </section>

      {/* Featured Products */}
      <section id="featured" className="py-16 sm:py-20 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4 mb-10">
            <div>
              <p className="text-xs font-bold uppercase tracking-widest text-purple-600 mb-2">
                Curated Picks
              </p>
              <h2 className="text-2xl sm:text-3xl md:text-4xl font-black tracking-tight text-zinc-950">
                Featured Products
              </h2>
            </div>
            <p className="text-sm text-zinc-600 max-w-sm">
              Hand-picked bestsellers and limited-time offers updated regularly.
            </p>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-5">
            {dataLoading ? (
              Array.from({ length: 4 }).map((_, index) => (
                <div
                  key={index}
                  className="bg-white rounded-2xl overflow-hidden border border-zinc-200/80"
                >
                  <div className="aspect-[4/3] skeleton"></div>
                  <div className="p-4">
                    <div className="h-3 skeleton rounded w-16 mb-2"></div>
                    <div className="h-4 skeleton rounded mb-2"></div>
                    <div className="h-4 skeleton rounded w-2/3 mb-4"></div>
                    <div className="h-10 skeleton rounded-xl"></div>
                  </div>
                </div>
              ))
            ) : featuredProducts.length === 0 ? (
              <div className="col-span-full text-center py-12">
                <div className="text-zinc-700">
                  <svg
                    className="w-10 h-10 mx-auto mb-4 text-zinc-400"
                    viewBox="0 0 18 18"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                  >
                    <path
                      d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    />
                  </svg>
                  <p className="text-lg font-medium">No featured products available</p>
                  <p className="text-sm">Featured products will appear here once added</p>
                </div>
              </div>
            ) : (
              featuredProducts.map((product, index) => (
              (() => {
                const cartItem = cartItems.find((item) => item.id === product.id);
                const cartQuantity = cartItem?.quantity || 0;
                const availableStock = Math.max(
                  0,
                  (product.stock || 0) - cartQuantity
                );
                const atStockLimit = availableStock === 0 && cartQuantity > 0;
                const pricing = getPricing(product);
                const showDiscount =
                  pricing.discountActive &&
                  pricing.basePrice > pricing.discountedPrice;
                const ratingValue = Math.max(
                  0,
                  Math.min(5, Math.round(Number(product.rating || 0)))
                );
                const reviewCount = Number(product.reviews || 0);

                return (
              <div
                key={index}
                className="relative group bg-white rounded-2xl overflow-hidden border border-zinc-200/80 shadow-sm hover:shadow-lg hover:border-zinc-300 transition-all duration-300 hover:-translate-y-1 flex flex-col h-full"
              >
                {product.badge && (
                  <div
                    className={`absolute top-3 left-3 ${
                      product.badgeColor || "bg-zinc-900"
                    } text-white px-2.5 py-1 rounded-full text-xs font-semibold tracking-wide z-10 shadow-sm`}
                  >
                    {product.badge}
                  </div>
                )}

                <Link
                  href={`/customer_product_details/${product.id}`}
                  className="relative aspect-[4/3] overflow-hidden block flex-shrink-0 bg-zinc-100"
                >
                  <ProductImage
                    src={product.image_url || product.image}
                    alt={product.name}
                    className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                  />
                  <div className="absolute inset-0 bg-black/0 group-hover:bg-black/5 transition-colors"></div>
                </Link>

                <div className="p-3 sm:p-4 flex flex-col flex-grow">
                  <div className="mb-1 sm:mb-2">
                    {product.category && (
                      <span className="text-[10px] sm:text-xs text-purple-600 font-medium uppercase tracking-wide">
                        {product.category}
                      </span>
                    )}
                  </div>
                  <Link
                    href={`/customer_product_details/${product.id}`}
                    className="text-sm sm:text-base md:text-lg font-bold text-gray-900 mb-1 sm:mb-2 line-clamp-2 hover:text-purple-700 transition-colors block"
                  >
                    {product.name}
                  </Link>

                  <div className="flex items-center gap-1 sm:gap-2 mb-2 sm:mb-3">
                    <div className="flex text-yellow-400 text-xs sm:text-sm">
                      {"\u2605".repeat(ratingValue)}
                      {"\u2606".repeat(5 - ratingValue)}
                    </div>
                    <span className="text-xs sm:text-sm text-zinc-600">
                      ({reviewCount})
                    </span>
                  </div>

                  <div className="mt-auto">
                    <div className="flex items-center gap-1 sm:gap-2 mb-1 sm:mb-2 flex-wrap">
                      <span className="text-lg sm:text-xl md:text-2xl font-bold text-gray-900">
                        ${pricing.discountedPrice.toFixed(2)}
                      </span>
                      {showDiscount ? (
                        <span className="text-sm sm:text-base md:text-lg text-zinc-500 line-through">
                          ${pricing.basePrice.toFixed(2)}
                        </span>
                      ) : null}
                      {showDiscount ? (
                        <span className="text-[10px] sm:text-xs font-semibold text-rose-600">
                          -{pricing.discountPercent}%
                        </span>
                      ) : null}
                    </div>
                    <div className="h-6 sm:h-8 mb-1 sm:mb-2">
                      {showDiscount && product.discount_ends_at ? (
                        <DiscountCountdown endDate={product.discount_ends_at} />
                      ) : null}
                    </div>

                    <div className="flex items-center justify-between mb-2 sm:mb-3">
                      <span className="text-xs sm:text-sm text-zinc-700">
                        {availableStock > 0
                          ? `${availableStock} in stock`
                          : 'Out of stock'}
                      </span>
                      {product.inStock === false && (
                        <span className="text-[10px] sm:text-xs bg-red-100 text-red-800 px-1.5 sm:px-2 py-0.5 sm:py-1 rounded-full">
                          Out of Stock
                        </span>
                      )}
                    </div>

                    {cartItem ? (
                      <div className="flex items-center justify-between gap-2 sm:gap-3">
                        <button
                          onClick={() =>
                            updateCartQuantity(product.id, cartQuantity - 1)
                          }
                          className="w-8 h-8 sm:w-10 sm:h-10 bg-gray-100 text-gray-600 rounded-full flex items-center justify-center hover:bg-gray-200 text-sm sm:text-base"
                        >
                          -
                        </button>
                        <span className="text-sm sm:text-base font-semibold text-gray-900">
                          {cartQuantity}
                        </span>
                        <button
                          onClick={() =>
                            updateCartQuantity(product.id, cartQuantity + 1)
                          }
                          disabled={atStockLimit}
                          className={`w-8 h-8 sm:w-10 sm:h-10 rounded-full flex items-center justify-center text-sm sm:text-base ${
                            atStockLimit
                              ? "bg-zinc-200 text-zinc-500 cursor-not-allowed"
                              : "bg-purple-600 text-white hover:bg-purple-500"
                          }`}
                        >
                          +
                        </button>
                      </div>
                    ) : (
                      <button 
                        onClick={() => handleAddToCart(product)}
                        className={`w-full py-2.5 rounded-xl text-xs sm:text-sm font-bold transition-all ${
                          product.inStock !== false && !addingToCart[product.id]
                            ? 'text-white hover:shadow-lg hover:shadow-purple-200 hover:scale-[1.01]' 
                            : 'bg-zinc-200 text-zinc-500 cursor-not-allowed'
                        }`}
                        style={product.inStock !== false && !addingToCart[product.id] ? { background: "linear-gradient(135deg, #7c3aed, #db2777)" } : {}}
                        disabled={product.inStock === false || addingToCart[product.id]}
                      >
                        {product.inStock !== false
                          ? addingToCart[product.id]
                            ? "Adding..."
                          : "Add to Cart"
                        : "Out of Stock"}
                      </button>
                    )}
                  </div>
                </div>
              </div>
                );
              })()
              ))
            )}
          </div>

          <div className="mt-12 text-center">
            <Link
              href="/products"
              className="inline-flex items-center gap-2 px-6 py-3 text-sm font-bold text-white rounded-xl hover:shadow-lg hover:shadow-purple-200 hover:scale-[1.02] transition-all"
              style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
            >
              View More Products
              <svg
                className="w-4 h-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M5 12h14M12 5l7 7-7 7" />
              </svg>
            </Link>
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="relative py-20 px-4 sm:px-6 lg:px-8 overflow-hidden">
        <div className="absolute inset-0" style={{ background: "linear-gradient(135deg, #7c3aed 0%, #db2777 55%, #f97316 100%)" }}>
          <div className="absolute top-0 left-0 w-96 h-96 bg-white/10 rounded-full filter blur-3xl"></div>
          <div className="absolute bottom-0 right-0 w-96 h-96 bg-white/10 rounded-full filter blur-3xl"></div>
        </div>

        <div className="relative max-w-4xl mx-auto text-center">
          <h2 className="text-4xl sm:text-5xl font-black text-white mb-6">
            Join Our Shopping Community
          </h2>
          <p className="text-xl text-white/90 mb-10 max-w-2xl mx-auto">
            Sign up today and get exclusive access to deals, early product
            launches, and member-only benefits
          </p>
          <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
            <Link
              href="/register"
              className="px-8 py-4 bg-white font-black rounded-xl hover:shadow-2xl hover:scale-105 transition-all text-purple-700"
            >
              Create Free Account
            </Link>
            <Link
              href="#featured"
              className="px-8 py-4 bg-white/10 backdrop-blur-sm text-white rounded-xl font-bold hover:bg-white/20 transition-all border-2 border-white/30"
            >
              Continue Shopping
            </Link>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="bg-zinc-950 text-white py-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto">
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-12 mb-12">
            <div>
              <div className="flex items-center gap-3 mb-4">
                <div className="w-10 h-10 rounded-xl flex items-center justify-center"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
                  <svg
                    className="w-6 h-6 text-white"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                  >
                    <path
                      d="M6 2L3 6V20c0 1.1.9 2 2 2h14a2 2 0 002-2V6l-3-4H6zM3 6h18"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    />
                  </svg>
                </div>
                <span className="text-2xl font-black text-white">ShopMart</span>
              </div>
              <p className="text-zinc-400">
                Your trusted destination for quality products at unbeatable
                prices.
              </p>
            </div>

            {[
              {
                title: "Shop",
                links: [
                  "All Categories",
                  "Featured Products",
                  "Special Deals",
                  "New Arrivals",
                ],
              },
              {
                title: "Support",
                links: [
                  "Help Center",
                  "Shipping Info",
                  "Returns",
                  "Contact Us",
                ],
              },
              {
                title: "Company",
                links: [
                  "About Us",
                  "Careers",
                  "Privacy Policy",
                  "Terms of Service",
                ],
              },
            ].map((column, index) => (
              <div key={index}>
                <h4 className="text-lg font-bold mb-4">{column.title}</h4>
                <ul className="space-y-2">
                  {column.links.map((link, i) => (
                    <li key={i}>
                      <a
                        href="#"
                        className="text-zinc-400 hover:text-white transition-colors"
                      >
                        {link}
                      </a>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>

          <div className="border-t border-zinc-800 pt-8 flex flex-col sm:flex-row items-center justify-between gap-4">
            <p className="text-zinc-400">
              &copy; 2026 ShopMart. All rights reserved.
            </p>
            <div className="flex items-center gap-4">
              {[
                "M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z",
                "M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z",
                "M23 3a10.9 10.9 0 01-3.14 1.53 4.48 4.48 0 00-7.86 3v1A10.66 10.66 0 013 4s-4 9 5 13a11.64 11.64 0 01-7 2c9 5 20 0 20-11.5a4.5 4.5 0 00-.08-.83A7.72 7.72 0 0023 3z",
              ].map((path, i) => (
                <a
                  key={i}
                  href={i === 0 ? "https://www.facebook.com/profile.php?id=61598481022048" : "#"}
                  target={i === 0 ? "_blank" : undefined}
                  rel={i === 0 ? "noopener noreferrer" : undefined}
                  className="w-10 h-10 bg-zinc-800 hover:bg-purple-600 rounded-lg flex items-center justify-center transition-colors"
                >
                  <svg
                    className="w-5 h-5"
                    viewBox="0 0 24 24"
                    fill="currentColor"
                  >
                    <path d={path} />
                  </svg>
                </a>
              ))}
            </div>
          </div>
        </div>
      </footer>

      <style jsx>{`
        @keyframes blob {
          0%,
          100% {
            transform: translate(0, 0) scale(1);
          }
          33% {
            transform: translate(30px, -50px) scale(1.1);
          }
          66% {
            transform: translate(-20px, 20px) scale(0.9);
          }
        }
        .animate-blob {
          animation: blob 7s infinite;
        }
        .animation-delay-2000 {
          animation-delay: 2s;
        }
        .animation-delay-3000 {
          animation-delay: 3s;
        }
        .animation-delay-4000 {
          animation-delay: 4s;
        }

        @keyframes blob-reverse {
          0%,
          100% {
            transform: translate(0, 0) scale(1);
          }
          33% {
            transform: translate(-30px, 50px) scale(0.9);
          }
          66% {
            transform: translate(20px, -20px) scale(1.1);
          }
        }

        .animate-blob-reverse {
          animation: blob-reverse 9s infinite;
        }

        @keyframes float-slow {
          0%,
          100% {
            transform: translateY(0px);
          }
          50% {
            transform: translateY(-30px);
          }
        }

        .animate-float-slow {
          animation: float-slow 10s ease-in-out infinite;
        }

        /* Shopping Icon Animations */
        @keyframes float {
          0%,
          100% {
            transform: translateY(0px);
          }
          50% {
            transform: translateY(-20px);
          }
        }

        @keyframes float-delayed {
          0%,
          100% {
            transform: translateY(0px) rotate(0deg);
          }
          50% {
            transform: translateY(-15px) rotate(5deg);
          }
        }

        @keyframes spin-slow {
          from {
            transform: rotate(0deg);
          }
          to {
            transform: rotate(360deg);
          }
        }

        @keyframes pulse-slow {
          0%,
          100% {
            opacity: 0.6;
            transform: scale(1);
          }
          50% {
            opacity: 1;
            transform: scale(1.05);
          }
        }

        @keyframes bounce-slow {
          0%,
          100% {
            transform: translateY(0);
          }
          50% {
            transform: translateY(-10px);
          }
        }

        .animate-float {
          animation: float 6s ease-in-out infinite;
        }

        .animate-float-delayed {
          animation: float-delayed 8s ease-in-out infinite;
        }

        .animate-spin-slow {
          animation: spin-slow 20s linear infinite;
        }

        .animate-pulse-slow {
          animation: pulse-slow 3s ease-in-out infinite;
        }

        .animate-bounce-slow {
          animation: bounce-slow 4s ease-in-out infinite;
        }
      `}</style>

      {cartCount > 0 && (
        <Link
          href="/components/customer/cart"
          className="fixed bottom-6 right-6 z-50 flex items-center gap-2 px-5 py-3 text-white rounded-full shadow-xl hover:shadow-2xl hover:scale-105 transition-all font-bold"
          style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}
        >
          <svg
            className="w-5 h-5"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
          >
            <path
              d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 11-4 0 2 2 0 014 0z"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
          </svg>
          Cart ({cartCount})
        </Link>
      )}
    </div>
  );
}






