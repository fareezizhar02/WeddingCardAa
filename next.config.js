/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // The Flutter card for Ayie & Iza, built into public/ayie-iza.
  async redirects() {
    return [{ source: '/', destination: '/ayie-iza', permanent: false }]
  },
  async rewrites() {
    return [
      { source: '/ayie-iza', destination: '/ayie-iza/index.html' },
      // The couple's guest list.
      { source: '/ayie-iza/responses', destination: '/ayie-iza/index.html' },
    ]
  },
}

module.exports = nextConfig
