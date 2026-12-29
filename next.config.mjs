/** @type {import('next').NextConfig} */
const nextConfig = {
  serverExternalPackages: ['mssql'],
  experimental: {
    agentFeedback: false,
    agentUpgrade: false,
  },
  cacheComponents: true,
  partialPrefetching: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;