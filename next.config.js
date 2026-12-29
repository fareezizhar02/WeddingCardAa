/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // The Flutter card for Ayie & Iza, built into public/ayie-iza.
  async rewrites() {
    return [{ source: '/ayie-iza', destination: '/ayie-iza/index.html' }]
  },
}

module.exports = nextConfig
