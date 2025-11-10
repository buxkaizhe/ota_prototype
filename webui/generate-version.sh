#!/bin/bash

# Generate version.json for the built webui assets

set -e

DIST_DIR="/Users/kz/Documents/ota_prototype/webui/dist"

if [ ! -d "$DIST_DIR" ]; then
  echo "Error: dist directory not found. Run 'pnpm build' first."
  exit 1
fi

cd "$DIST_DIR"

# Get all files recursively
FILES=$(find . -type f | sed 's|^\./||' | sort)

# Generate version based on timestamp
VERSION=$(date +"%Y.%m.%d.%H%M")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")

# Create JSON array of files
FILES_JSON=$(echo "$FILES" | jq -R -s -c 'split("\n") | map(select(length > 0))')

# Create version.json
cat > version.json <<EOF
{
  "version": "$VERSION",
  "timestamp": "$TIMESTAMP",
  "files": $FILES_JSON
}
EOF

echo "✅ version.json created with version $VERSION"
echo "📄 Files included:"
echo "$FILES"
