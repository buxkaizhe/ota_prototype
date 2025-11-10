#!/bin/bash

# Generate version.json for OTA updates

set -e

DIST_DIR="/Users/kz/Documents/ota_prototype/webui/dist"

if [ ! -d "$DIST_DIR" ]; then
  echo "Error: dist directory not found. Please run 'pnpm build' first."
  exit 1
fi

cd "$DIST_DIR"

# Generate version number based on current date/time
VERSION=$(date +"%Y.%m.%d.%H%M")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")

# Find all files recursively and create JSON array
FILES=$(find . -type f ! -name "version.json" | sed 's|^\./||' | jq -R -s -c 'split("\n")[:-1]')

# Create version.json
cat > version.json <<EOF
{
  "version": "$VERSION",
  "timestamp": "$TIMESTAMP",
  "files": $FILES
}
EOF

echo "✅ Created version.json with version $VERSION"
echo "📁 Files included:"
cat version.json | jq -r '.files[]' | while read file; do
  echo "   - $file"
done
