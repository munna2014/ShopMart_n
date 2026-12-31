"use client";

import Link from "next/link";
import { useState, useEffect, Suspense } from "react";
import { useSearchParams } from "next/navigation";
import { useAuth } from "@/lib/AuthContext";
import api from "@/lib/axios";
import { addGuestItem, getGuestCart, updateGuestItem } from "@/lib/guestCart";
import { getPricing } from "@/lib/pricing";
import DiscountCountdown from "@/components/DiscountCountdown";
import ProductImage from "@/components/ProductImage";

function ProductsPageContent() {
  const { user, isAuthenticated } = useAuth();
  const searchParams = useSearchParams();
  const [products, setProducts] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('');
  const [minPrice, setMinPrice] = useState('');
  const [maxPrice, setMaxPrice] = useState('');
  const [filteredProducts, setFilteredProducts] = useState([]);
  const [currentPage, setCurrentPage] = useState(1);
  const [pageSize, setPageSize] = useState(12);
  const [showSuggestions, setShowSuggestions] = useState(false);
  const [searchSuggestions, setSearchSuggestions] = useState([]);
  const [searchSuggestionsLoading, setSearchSuggestionsLoading] = useState(false);
  const [addingToCart, setAddingToCart] = useState({});
  const [cartItems, setCartItems] = useState([]);

  useEffect(() => {
    const query = searchParams.get("search");
    if (query) {
      setSearchTerm(query);
    }
  }, [searchParams]);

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

  // Fetch products and categories
  useEffect(() => {
    const fetchData = async () => {
      try {
        // Show cached data immediately while revalidating from API
        const productsCache = localStorage.getItem("products_page_cache");
        const categoriesCache = localStorage.getItem("products_categories_cache");
        let hasCachedProducts = false;

        if (productsCache) {
          try {
            const parsed = JSON.parse(productsCache);
            if (Array.isArray(parsed.data) && parsed.data.length > 0) {
              setProducts(parsed.data);
              hasCachedProducts = true;
            }
          } catch (e) {
            console.error("Failed to parse cached products:", e);
          }
        }

        if (categoriesCache) {
          try {
            const parsed = JSON.parse(categoriesCache);
            if (Array.isArray(parsed.data) && parsed.data.length > 0) {
              setCategories(parsed.data);
            }
          } catch (e) {
            console.error("Failed to parse cached categories:", e);
          }
        }

        setLoading(!hasCachedProducts);

        const [productsRes, categoriesRes] = await Promise.all([
          api.get('/home/featured-products?limit=200'),
          api.get('/categories'),
        ]);

        const productsData = productsRes.data.products || [];
        setProducts(productsData);
        localStorage.setItem("products_page_cache", JSON.stringify({
          data: productsData,
          cached_at: new Date().toISOString()
        }));

        const categoriesData = categoriesRes.data.categories || [];
        setCategories(categoriesData);
        localStorage.setItem("products_categories_cache", JSON.stringify({
          data: categoriesData,
          cached_at: new Date().toISOString()
        }));
      } catch (error) {
        console.error('Error fetching data:', error);
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  // Filter and sort products
  useEffect(() => {
    let filtered = [...products];

    // Filter by search term
    if (searchTerm) {
      filtered = filtered.filter(product =>
        product.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        product.description?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        product.category?.toLowerCase().includes(searchTerm.toLowerCase())
      );
    }

    // Filter by category
    if (selectedCategory) {
      filtered = filtered.filter(product => product.category === selectedCategory);
    }

    // Filter by price range
    if (minPrice !== '') {
      const min = parseFloat(minPrice);
      if (!isNaN(min)) {
        filtered = filtered.filter(product => {
          const pricing = getPricing(product);
          return pricing.discountedPrice >= min;
        });
      }
    }

    if (maxPrice !== '') {
      const max = parseFloat(maxPrice);
      if (!isNaN(max)) {
        filtered = filtered.filter(product => {
          const pricing = getPricing(product);
          return pricing.discountedPrice <= max;
        });
      }
    }

    // Sort products by name (A-Z)
    filtered.sort((a, b) => a.name.localeCompare(b.name));

    setFilteredProducts(filtered);
  }, [products, searchTerm, selectedCategory, minPrice, maxPrice]);

  useEffect(() => {
    setCurrentPage(1);
  }, [searchTerm, selectedCategory, minPrice, maxPrice]);

  useEffect(() => {
    const trimmed = searchTerm.trim();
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
  }, [searchTerm]);

  useEffect(() => {
    const totalPages = Math.max(1, Math.ceil(filteredProducts.length / pageSize));
    if (currentPage > totalPages) {
      setCurrentPage(totalPages);
    }
  }, [filteredProducts, pageSize, currentPage]);

  const handleAddToCart = async (product) => {
    if (product.inStock === false || (product.stock || 0) <= 0) {
      return;
    }

    setAddingToCart((prev) => ({ ...prev, [product.id]: true }));
    try {
      if (!isAuthenticated) {
        const pricing = getPricing(product);
        const updated = addGuestItem(
          {
            id: product.id,
            name: product.name,
            price: pricing.discountedPrice,
            image: product.image || product.image_url,
          },
          1
        );
        setCartItems(updated);
      } else {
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
        await api.post("/cart/items", { product_id: product.id, quantity: 1 });
      }
    } catch (error) {
      console.error("Error adding to cart:", error);
      alert(error.response?.data?.message || "Failed to add item to cart.");
      if (isAuthenticated) {
        fetchCart();
      }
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

  const cartCount = cartItems.reduce(
    (sum, item) => sum + (item.quantity || 0),
    0
  );
  const totalPages = Math.max(1, Math.ceil(filteredProducts.length / pageSize));
  const pageStart = filteredProducts.length === 0
    ? 0
    : (currentPage - 1) * pageSize + 1;
  const pageEnd = Math.min(filteredProducts.length, currentPage * pageSize);
  const paginatedProducts = filteredProducts.slice(pageStart - 1, pageEnd);
  const pageWindow = 2;
  const startPage = Math.max(1, currentPage - pageWindow);
  const endPage = Math.min(totalPages, currentPage + pageWindow);
  const pageNumbers = Array.from(
    { length: endPage - startPage + 1 },
    (_, index) => startPage + index
  );
  const trimmedSearch = searchTerm.trim();

  return (
    <div className="min-h-screen overflow-x-hidden">
      {/* Navigation */}
      <nav className="sticky top-0 z-40 bg-white/90 backdrop-blur-md border-b border-purple-100/80">
        <div className="max-w-7xl mx-auto px-3 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between gap-2 h-14 sm:h-16">
            {/* Logo */}
            <Link href="/" className="flex items-center gap-2 sm:gap-2.5 group shrink-0">
              <div className="w-8 h-8 sm:w-9 sm:h-9 rounded-xl flex items-center justify-center shadow-sm transition-transform group-hover:scale-105"
                style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
                <svg
                  className="w-4 h-4 sm:w-5 sm:h-5 text-white"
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
              <span className="text-base sm:text-lg font-black tracking-tight brand-gradient-text">
                ShopMart
              </span>            </Link>

            {/* Navigation Links */}
            <div className="hidden md:flex items-center gap-6 text-sm">
              <Link href="/" className="text-zinc-600 hover:text-purple-600 font-medium transition-colors">
                Home
              </Link>
              <Link href="/products" className="font-bold text-purple-700">
                Products
              </Link>
              {isAuthenticated && (
                <Link href="/components/customer" className="text-zinc-600 hover:text-purple-600 font-medium transition-colors">
                  Profile
                </Link>
              )}
            </div>

            {/* Auth Buttons */}
            <div className="flex items-center gap-2 sm:gap-3 min-w-0">
              {isAuthenticated ? (
                <Link
                  href="/components/customer"
                  className="text-xs sm:text-sm font-medium text-zinc-700 truncate max-w-[130px] sm:max-w-[200px] px-2.5 py-1.5 rounded-lg bg-zinc-100 hover:bg-zinc-200 transition-colors"
                >
                  {user?.full_name || "Account"}
                </Link>
              ) : (
                <>
                  <Link
                    href="/login"
                    className="px-2.5 sm:px-3.5 py-1.5 text-xs sm:text-sm text-zinc-700 font-semibold hover:text-purple-600 transition-colors whitespace-nowrap"
                  >
                    Sign In
                  </Link>
                  <Link
                    href="/register"
                    className="px-3 sm:px-4 py-1.5 text-xs sm:text-sm text-white rounded-xl font-semibold hover:shadow-lg hover:shadow-purple-200 transition-all whitespace-nowrap"
                    style={{ background: "linear-gradient(135deg, #7c3aed, #db2777)" }}
                  >
                    Sign Up
                  </Link>
                </>
              )}
            </div>
          </div>
        </div>
      </nav>

      {/* Page Header */}
      <div className="border-b border-purple-100/60" style={{ background: "linear-gradient(135deg, #faf5ff 0%, #fdf2f8 50%, #fff7ed 100%)" }}>
        <div className="max-w-7xl mx-auto px-3 sm:px-6 lg:px-8 py-5 sm:py-8">
          <h1 className="text-xl sm:text-3xl font-black tracking-tight text-zinc-950 mb-1">All Products</h1>
          <p className="text-xs sm:text-base text-zinc-600">Discover our complete collection of quality products</p>
        </div>
      </div>

      {/* Filters and Search */}
      <div className="max-w-7xl mx-auto px-3 sm:px-6 lg:px-8 py-4 sm:py-6">
        <div className="bg-white rounded-2xl shadow-xs border border-purple-100 p-3.5 sm:p-6 mb-5 sm:mb-8">
          <div className="grid grid-cols-1 lg:grid-cols-4 gap-4">
            {/* Search */}
            <div className="lg:col-span-2">
              <label className="block text-sm font-semibold text-zinc-800 mb-2">
                Search Products
              </label>
              <div className="relative">
                <input
                  type="text"
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  onFocus={() => setShowSuggestions(true)}
                  onBlur={() => {
                    setTimeout(() => setShowSuggestions(false), 150);
                  }}
                  placeholder="Search by name, description, or category..."
                  className="w-full pl-10 pr-4 py-2.5 border border-purple-100 rounded-lg focus:ring-2 focus:ring-purple-400 focus:border-transparent outline-none text-sm text-zinc-900 placeholder-zinc-400"
                />
                <svg
                  className="absolute left-3 top-2.5 h-5 w-5 text-zinc-400"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <circle cx="11" cy="11" r="8" />
                  <path d="m21 21-4.35-4.35" />
                </svg>
                {showSuggestions && trimmedSearch.length >= 1 && (
                  <div className="absolute z-20 mt-2 w-full bg-white border border-purple-100 rounded-lg shadow-lg overflow-hidden divide-y divide-purple-50">
                    {searchSuggestionsLoading ? (
                      <div className="px-4 py-2.5 text-xs text-zinc-600">
                        Searching...
                      </div>
                    ) : searchSuggestions.length > 0 ? (
                      searchSuggestions.map((product) => (
                        <button
                          key={product.id}
                          type="button"
                          onClick={() => {
                            setSearchTerm(product.name);
                            setShowSuggestions(false);
                          }}
                          className="w-full flex items-center gap-3 text-left px-4 py-2.5 text-sm text-zinc-700 hover:bg-purple-50 transition-colors group"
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
                      <div className="px-4 py-2.5 text-xs text-zinc-600">
                        No products found.
                      </div>
                    )}
                  </div>
                )}
              </div>
            </div>

            {/* Category Filter */}
            <div>
              <label className="block text-sm font-semibold text-zinc-800 mb-2">
                Category
              </label>
              <select
                value={selectedCategory}
                onChange={(e) => setSelectedCategory(e.target.value)}
                className="w-full px-3 py-2.5 border border-purple-100 rounded-lg focus:ring-2 focus:ring-purple-400 focus:border-transparent outline-none text-sm text-zinc-800"
              >
                <option value="">All Categories</option>
                {categories.map((category) => (
                  <option key={category.id} value={category.name}>
                    {category.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Price Filter */}
            <div>
              <label className="block text-sm font-semibold text-zinc-800 mb-2">
                Price Range
              </label>
              <div className="flex flex-wrap items-center justify-center gap-2">
                <input
                  type="number"
                  value={minPrice}
                  onChange={(e) => setMinPrice(e.target.value)}
                  placeholder="Min"
                  min="0"
                  className="w-full px-3 py-2.5 border border-purple-100 rounded-lg focus:ring-2 focus:ring-purple-400 focus:border-transparent outline-none text-sm text-zinc-800"
                />
                <span className="text-zinc-500 font-bold">—</span>
                <input
                  type="number"
                  value={maxPrice}
                  onChange={(e) => setMaxPrice(e.target.value)}
                  placeholder="Max"
                  min="0"
                  className="w-full px-3 py-2.5 border border-purple-100 rounded-lg focus:ring-2 focus:ring-purple-400 focus:border-transparent outline-none text-sm text-zinc-800"
                />
              </div>
            </div>
          </div>

          {/* Results Count */}
          <div className="mt-4 pt-4 border-t border-purple-50">
            <p className="text-xs sm:text-sm text-zinc-700 font-medium">
              Showing {pageStart} to {pageEnd} of {filteredProducts.length} products
              {searchTerm && ` for "${searchTerm}"`}
              {selectedCategory && ` in "${selectedCategory}"`}
              {(minPrice || maxPrice) && ` | Price: ${minPrice || '0'} - ${maxPrice || '∞'}`}
            </p>
          </div>
        </div>

        {/* Products Grid */}
        {loading ? (
          <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 sm:gap-5">
            {Array.from({ length: 8 }).map((_, index) => (
              <div key={index} className="bg-white rounded-lg shadow-sm border animate-pulse">
                <div className="aspect-[4/3] bg-gray-200"></div>
                <div className="p-4">
                  <div className="h-4 bg-gray-200 rounded mb-2"></div>
                  <div className="h-4 bg-gray-200 rounded w-3/4 mb-3"></div>
                  <div className="h-6 bg-gray-200 rounded w-1/2 mb-4"></div>
                  <div className="h-10 bg-gray-200 rounded"></div>
                </div>
              </div>
            ))}
          </div>
        ) : filteredProducts.length === 0 ? (
          <div className="text-center py-12">
            <div className="text-zinc-700">
              <svg
                className="w-16 h-16 mx-auto mb-4 text-zinc-400"
                viewBox="0 0 24 24"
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
              <h3 className="text-xl font-bold text-zinc-900 mb-2">No products found</h3>
              <p className="text-zinc-600 mb-4">
                {searchTerm || selectedCategory
                  ? "Try adjusting your search or filter criteria"
                  : "No products are available at the moment"}
              </p>
              {(searchTerm || selectedCategory || minPrice || maxPrice) && (
                <button
                  onClick={() => {
                    setSearchTerm('');
                    setSelectedCategory('');
                    setMinPrice('');
                    setMaxPrice('');
                  }}
                  className="px-4 py-2 text-white rounded-lg hover:opacity-90 transition-colors"
                  style={{ background: "linear-gradient(135deg, #7c3aed, #db2777)" }}
                >
                  Clear Filters
                </button>
              )}
            </div>
          </div>
        ) : (
          <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 sm:gap-5">
            {paginatedProducts.map((product) => {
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
                  key={product.id}
                  className="relative group bg-white rounded-2xl border border-zinc-200/80 shadow-sm hover:shadow-lg hover:border-zinc-300 transition-all duration-300 hover:-translate-y-1 flex flex-col h-full overflow-hidden"
                >
                {product.badge && (
                  <div
                    className={`absolute top-3 left-3 ${
                      product.badgeColor || "bg-zinc-950"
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
                </Link>

                <div className="p-2.5 sm:p-4 flex flex-col flex-grow min-w-0">
                  {product.category && (
                    <span className="text-[10px] sm:text-[11px] text-purple-600 font-semibold uppercase tracking-wider mb-0.5 truncate">
                      {product.category}
                    </span>
                  )}
                  
                  <Link
                    href={`/customer_product_details/${product.id}`}
                    className="text-xs sm:text-base font-semibold text-zinc-950 mb-1 sm:mb-1.5 line-clamp-2 sm:line-clamp-1 hover:text-purple-700 transition-colors block leading-snug"
                  >
                    {product.name}
                  </Link>

                  <p className="hidden sm:block text-sm text-zinc-600 mb-3 line-clamp-2 min-h-[40px]">
                    {product.description || "No description available"}
                  </p>

                  <div className="flex items-center gap-1 mb-2 sm:mb-3">
                    <div className="flex text-amber-400 text-[11px] sm:text-sm">
                      {"\u2605".repeat(ratingValue)}
                      {"\u2606".repeat(5 - ratingValue)}
                    </div>
                    <span className="text-[10px] sm:text-xs text-zinc-600">
                      ({reviewCount})
                    </span>
                  </div>

                  <div className="mt-auto">
                    <div className="flex items-center gap-1 sm:gap-2 mb-1.5 sm:mb-2 flex-wrap">
                      <span className="text-sm sm:text-xl font-bold tracking-tight text-zinc-950">
                        ${pricing.discountedPrice.toFixed(2)}
                      </span>
                      {showDiscount ? (
                        <span className="text-[10px] sm:text-xs text-zinc-500 line-through">
                          ${pricing.basePrice.toFixed(2)}
                        </span>
                      ) : null}
                      {showDiscount ? (
                        <span className="text-[10px] sm:text-xs font-semibold text-rose-600 bg-rose-50 px-1 sm:px-1.5 py-0.5 rounded">
                          -{pricing.discountPercent}%
                        </span>
                      ) : null}
                    </div>
                    <div className="min-h-[20px] sm:h-8 mb-1.5 sm:mb-2 overflow-hidden">
                      {showDiscount && product.discount_ends_at ? (
                        <DiscountCountdown endDate={product.discount_ends_at} />
                      ) : null}
                    </div>
                    <div className="flex items-center justify-between mb-2 sm:mb-3">
                      <span className="text-[10px] sm:text-xs font-semibold text-zinc-600">
                        {availableStock > 0 ? `${availableStock} in stock` : 'Out of stock'}
                      </span>
                    </div>

                    {cartItem ? (
                      <div className="flex items-center justify-between gap-1.5 sm:gap-3">
                        <button
                          onClick={() =>
                            updateCartQuantity(product.id, cartQuantity - 1)
                          }
                          className="w-8 h-8 sm:w-10 sm:h-10 bg-zinc-100 text-zinc-700 rounded-full flex items-center justify-center hover:bg-zinc-200 text-sm"
                        >
                          -
                        </button>
                        <span className="text-xs sm:text-sm font-semibold text-zinc-900">
                          {cartQuantity}
                        </span>
                        <button
                          onClick={() =>
                            updateCartQuantity(product.id, cartQuantity + 1)
                          }
                          disabled={atStockLimit}
                          className={`w-8 h-8 sm:w-10 sm:h-10 rounded-full flex items-center justify-center text-sm ${
                            atStockLimit
                              ? "bg-zinc-200 text-zinc-400 cursor-not-allowed"
                              : "text-white hover:opacity-90"
                          }`}
                          style={!atStockLimit ? { background: "linear-gradient(135deg, #7c3aed, #db2777)" } : {}}
                        >
                          +
                        </button>
                      </div>
                    ) : (
                      <button
                        onClick={() => handleAddToCart(product)}
                        className={`w-full py-2 rounded-xl text-xs sm:text-sm font-bold transition-all ${
                          product.inStock !== false && !addingToCart[product.id]
                            ? 'text-white hover:shadow-lg hover:shadow-purple-200'
                            : 'bg-zinc-200 text-zinc-500 cursor-not-allowed'
                        }`}
                        style={product.inStock !== false && !addingToCart[product.id] ? { background: "linear-gradient(135deg, #7c3aed, #db2777)" } : {}}
                        disabled={product.inStock === false || addingToCart[product.id]}
                      >
                        {product.inStock !== false
                          ? addingToCart[product.id]
                            ? 'Adding...'
                            : 'Add to Cart'
                          : 'Out of Stock'}
                      </button>
                    )}
                  </div>
                </div>
                </div>
              );
            })}
          </div>
        )}

        {!loading && filteredProducts.length > pageSize && (
          <div className="flex flex-col sm:flex-row items-center justify-between gap-4 mt-8">
            <div className="text-sm text-zinc-700 font-medium">
              Page {currentPage} of {totalPages}
            </div>
            <div className="flex flex-wrap items-center justify-center gap-2">
              <label className="text-sm text-zinc-700 font-medium flex items-center gap-2">
                Per page
                <select
                  value={pageSize}
                  onChange={(e) => setPageSize(Number(e.target.value))}
                  className="border border-purple-100 rounded-md px-2 py-1 text-sm text-zinc-800"
                >
                  {[8, 12, 16, 24].map((size) => (
                    <option key={size} value={size}>
                      {size}
                    </option>
                  ))}
                </select>
              </label>
              <div className="flex items-center gap-1">
                <button
                  type="button"
                  onClick={() => setCurrentPage((prev) => Math.max(1, prev - 1))}
                  disabled={currentPage <= 1}
                  className="px-3 py-1 text-sm border border-purple-100 rounded-md text-zinc-700 disabled:opacity-40"
                >
                  Previous
                </button>
                {pageNumbers.map((page) => (
                  <button
                    key={page}
                    type="button"
                    onClick={() => setCurrentPage(page)}
                    className={`px-3 py-1 text-sm border rounded-md font-semibold ${
                      page === currentPage
                        ? "text-white border-transparent"
                        : "border-gray-300 text-gray-700"
                    }`}
                    style={page === currentPage ? { background: "linear-gradient(135deg, #7c3aed, #db2777)" } : {}}
                  >
                    {page}
                  </button>
                ))}
                <button
                  type="button"
                  onClick={() =>
                    setCurrentPage((prev) => Math.min(totalPages, prev + 1))
                  }
                  disabled={currentPage >= totalPages}
                  className="px-3 py-1 text-sm border border-purple-100 rounded-md text-zinc-700 disabled:opacity-40"
                >
                  Next
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Footer */}
      <footer className="bg-zinc-950 text-white py-12 px-4 sm:px-6 lg:px-8 mt-16">
        <div className="max-w-7xl mx-auto text-center">
          <div className="flex items-center justify-center gap-3 mb-4">
            <div className="w-8 h-8 rounded-lg flex items-center justify-center"
              style={{ background: "linear-gradient(135deg, #7c3aed, #db2777, #f97316)" }}>
              <svg
                className="w-5 h-5 text-white"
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
            <span className="text-xl font-black text-white">ShopMart</span>
          </div>
          <p className="text-zinc-400 mb-4">
            Your trusted destination for quality products at unbeatable prices.
          </p>
          <div className="flex items-center justify-center gap-6">
            <Link href="/" className="text-zinc-400 hover:text-white transition-colors">
              Home
            </Link>
            <Link href="/products" className="text-zinc-400 hover:text-white transition-colors">
              Products
            </Link>
            <Link href="/components/about" className="text-zinc-400 hover:text-white transition-colors">
              About
            </Link>
          </div>
          <div className="mt-8 pt-8 border-t border-zinc-800">
            <p className="text-zinc-400">
              &copy; 2024 ShopMart. All rights reserved.
            </p>
          </div>
        </div>
      </footer>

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

export default function ProductsPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center bg-gray-50">
          <div className="animate-spin rounded-full h-10 w-10 border-b-2 border-emerald-600"></div>
        </div>
      }
    >
      <ProductsPageContent />
    </Suspense>
  );
}




