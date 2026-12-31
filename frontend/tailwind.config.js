/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: "class",
  content: [
    "./pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        background: "var(--background)",
        foreground: "var(--foreground)",
        brand: {
          purple: "#7c3aed",
          pink:   "#db2777",
          orange: "#f97316",
        },
      },
      backgroundImage: {
        "brand-gradient": "linear-gradient(135deg, #7c3aed, #db2777, #f97316)",
        "brand-gradient-r": "linear-gradient(to right, #7c3aed, #db2777, #f97316)",
        "hero-gradient": "linear-gradient(135deg, #faf5ff 0%, #fdf2f8 50%, #fff7ed 100%)",
      },
      keyframes: {
        blob: {
          "0%, 100%": { transform: "translate(0, 0) scale(1)" },
          "33%":        { transform: "translate(30px, -50px) scale(1.1)" },
          "66%":        { transform: "translate(-20px, 20px) scale(0.9)" },
        },
        "fade-up": {
          "0%":   { opacity: 0, transform: "translateY(16px)" },
          "100%": { opacity: 1, transform: "translateY(0)" },
        },
        "scale-in": {
          "0%":   { opacity: 0, transform: "scale(0.95)" },
          "100%": { opacity: 1, transform: "scale(1)" },
        },
      },
      animation: {
        blob:       "blob 7s infinite",
        "fade-up":  "fade-up 0.4s ease-out both",
        "scale-in": "scale-in 0.3s ease-out both",
      },
    },
  },
  plugins: [
    function ({ addUtilities }) {
      addUtilities({
        ".animation-delay-100":  { "animation-delay": "100ms" },
        ".animation-delay-200":  { "animation-delay": "200ms" },
        ".animation-delay-300":  { "animation-delay": "300ms" },
        ".animation-delay-2000": { "animation-delay": "2s" },
        ".animation-delay-4000": { "animation-delay": "4s" },
      });
    },
  ],
};
