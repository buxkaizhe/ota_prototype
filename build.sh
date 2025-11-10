#!/bin/bash

# Build script for OTA WebView Hybrid App

set -e

echo "════════════════════════════════════════════════════════"
echo "  OTA WebView Hybrid App - Build Script"
echo "════════════════════════════════════════════════════════"

# 1. Build VueJS Web App
echo ""
echo "📦 Building VueJS Web App..."
cd webui
pnpm install
pnpm run build

# Create version.json
echo ""
echo "📝 Creating version.json..."
VERSION=$(date +"%Y.%m.%d.%H%M")
cat > dist/version.json <<EOF
{
  "version": "$VERSION",
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")",
  "files": [
    "index.html",
    "assets/index.css",
    "assets/index.js"
  ]
}
EOF

echo "✅ VueJS app built successfully!"
cd ..

# 2. Copy built assets to Flutter app assets folder
echo ""
echo "📋 Copying web assets to Flutter app..."
mkdir -p flutter_app/assets/webui
cp -r webui/dist/* flutter_app/assets/webui/

echo "✅ Assets copied to Flutter app!"

# 3. Copy assets to backend for OTA server
echo ""
echo "📋 Copying web assets to backend server..."
mkdir -p backend/assets
cp -r webui/dist/* backend/assets/

echo "✅ Assets copied to backend!"

# 4. Build Flutter app (optional)
echo ""
echo "🚀 Flutter app is ready!"
echo ""
echo "To build and run Flutter app:"
echo "  cd flutter_app"
echo "  flutter pub get"
echo "  flutter run"
echo ""

echo "════════════════════════════════════════════════════════"
echo "  Build Complete!"
echo "════════════════════════════════════════════════════════"
echo ""
echo "Next steps:"
echo "  1. Start backend server: cd backend && npm install && npm run dev"
echo "  2. Run Flutter app: cd flutter_app && flutter run"
echo ""
