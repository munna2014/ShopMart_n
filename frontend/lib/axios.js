import axios from "axios";

const resolveApiBaseUrl = () => {
  // 1. Explicit env var — works on both server (SSR) and browser
  if (process.env.NEXT_PUBLIC_API_URL) {
    return process.env.NEXT_PUBLIC_API_URL;
  }
  // 2. Browser only: derive from current hostname so mobile access works
  if (typeof window !== "undefined" && window.location?.hostname) {
    return `${window.location.protocol}//${window.location.hostname}:8001/api`;
  }
  // 3. SSR fallback
  return "http://localhost:8001/api";
};

const api = axios.create({
  baseURL: resolveApiBaseUrl(),
  headers: {
    "X-Requested-With": "XMLHttpRequest",
    Accept: "application/json",
  },
});

api.interceptors.request.use((config) => {
  // Always re-resolve on the browser so hostname changes work
  if (typeof window !== "undefined") {
    config.baseURL = resolveApiBaseUrl();
    const token = localStorage.getItem("token");
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});

api.interceptors.response.use(
  (response) => response,
  (error) => {
    const status = error.response?.status;
    const requestUrl = error.config?.url || "";
    const isAuthRequest = [
      "/login",
      "/register",
      "/verify-otp",
      "/resend-otp",
      "/forgot-password",
      "/verify-reset-otp",
      "/reset-password",
    ].some((path) => requestUrl.includes(path));
    if (status === 401 && !isAuthRequest && typeof window !== "undefined") {
      localStorage.removeItem("token");
      const pathname = window.location.pathname || "";
      const isProtectedRoute = pathname.startsWith("/components/customer");
      if (isProtectedRoute) {
        window.location.href = "/login";
      }
    }
    return Promise.reject(error);
  }
);

export default api;
