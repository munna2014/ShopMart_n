/** @type {import('next').NextConfig} */
const nextConfig = {
  reactCompiler: true,
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'shopmart-backend-dpkg.onrender.com',
      },
    ],
  },
};
export default nextConfig;
