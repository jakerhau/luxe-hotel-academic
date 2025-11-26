import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Temporarily disable static export to enable API routes for CORS proxy
  // output: 'export',
  trailingSlash: true,
  images: {
    unoptimized: true,
  },
  // Environment variables for client-side
  env: {
    NEXT_PUBLIC_API_BASE_URL: process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy',
  },
};

export default nextConfig;
