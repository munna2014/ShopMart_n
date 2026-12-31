import { useEffect, useState } from "react";

function resolveImageUrl(rawSrc) {
  if (!rawSrc || typeof rawSrc !== "string") return rawSrc;
  if (typeof window === "undefined") return rawSrc;
  const host = window.location.hostname;
  if (rawSrc.startsWith("/storage/")) {
    return `${window.location.protocol}//${host}:8001${rawSrc}`;
  }
  return rawSrc.replace(
    /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?(\/storage\/)/i,
    `${window.location.protocol}//${host}$2$3`
  );
}

const AdminProductImage = ({ 
  src, 
  alt, 
  className = "", 
  fallbackSrc = "/images/default-product.svg",
  onError = null 
}) => {
  const [currentSrc, setCurrentSrc] = useState(() => resolveImageUrl(src));
  const [hasError, setHasError] = useState(false);

  useEffect(() => {
    setCurrentSrc(resolveImageUrl(src));
    setHasError(false);
  }, [src]);

  const handleError = (e) => {
    if (!hasError && currentSrc !== fallbackSrc) {
      console.warn(`Admin: Failed to load image: ${currentSrc}`);
      setHasError(true);
      setCurrentSrc(fallbackSrc);
    }
    
    if (onError) {
      onError(e);
    }
  };

  const handleLoad = () => {
    // Reset error state if image loads successfully
    if (hasError && currentSrc === src) {
      setHasError(false);
    }
  };

  return (
    <img
      src={currentSrc || fallbackSrc}
      alt={alt}
      className={className}
      onError={handleError}
      onLoad={handleLoad}
      loading="lazy"
    />
  );
};

export default AdminProductImage;