#!/bin/bash
# Start Next.js frontend with Turbopack
# Usage: ./dev-frontend.sh

set -e

echo "⚛️  Starting Next.js frontend..."
echo "📍 Frontend will be available at http://localhost:3000"
echo "🔥 Hot reload enabled with Turbopack"
echo ""

cd frontend && npm run dev

# Next.js dev features:
# - Fast Refresh: automatic updates on save
# - Turbopack: ultra-fast bundler (already configured)
# - TypeScript type checking in real-time
