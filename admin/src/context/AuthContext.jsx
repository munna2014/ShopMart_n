import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";
import api from "../lib/axios";

const AuthContext = createContext();

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [isAuthenticated, setIsAuthenticated] = useState(false);

  const checkAuth = useCallback(async () => {
    const token = localStorage.getItem("admin_token");
    if (!token) {
      setLoading(false);
      return;
    }

    try {
      const response = await api.get("/user");
      setUser(response.data);
      setIsAuthenticated(true);
    } catch {
      localStorage.removeItem("admin_token");
      setUser(null);
      setIsAuthenticated(false);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    checkAuth();
  }, [checkAuth]);

  const login = useCallback(async (email, password) => {
    try {
      const response = await api.post("/login", { email, password });
      const { token, user: userData } = response.data;
      const hasAdminRole = userData?.roles?.some((role) => role.name === "admin");
      if (!hasAdminRole) {
        // Best-effort revoke the minted token if user is not admin
        try {
          await api.post("/logout", null, {
            headers: { Authorization: `Bearer ${token}` },
          });
        } catch {
          // Ignore revoke failure
        }
        return {
          success: false,
          error: "Access denied. Admin privileges required.",
        };
      }
      localStorage.setItem("admin_token", token);
      setUser(userData);
      setIsAuthenticated(true);
      return { success: true, user: userData };
    } catch (error) {
      const status = error.response?.status;
      const message =
        status === 401
          ? "Invalid email or password."
          : error.response?.data?.message || "Login failed";
      return {
        success: false,
        error: message,
      };
    }
  }, []);

  const logout = useCallback(async () => {
    try {
      await api.post("/logout");
    } catch {
      // Ignore logout errors; clear locally regardless.
    } finally {
      localStorage.removeItem("admin_token");
      setUser(null);
      setIsAuthenticated(false);
    }
  }, []);

  const isAdmin = useCallback(() => {
    return user?.roles?.some((role) => role.name === "admin") || false;
  }, [user]);

  const value = useMemo(
    () => ({
      user,
      loading,
      isAuthenticated,
      login,
      logout,
      checkAuth,
      isAdmin,
    }),
    [user, loading, isAuthenticated, login, logout, checkAuth, isAdmin]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return context;
}
