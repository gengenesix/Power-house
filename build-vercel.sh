#!/bin/bash
# Vercel build script — installs Flutter and builds the web app.
# This is used when deploying via Vercel's native GitHub integration.
set -e

echo "==> Fetching latest stable Flutter release info..."
RELEASES=$(curl -fsSL https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json)

FLUTTER_URL=$(python3 - <<'EOF'
import sys, json, urllib.request
data = json.loads(open('/dev/stdin').read())
stable_hash = data['current_release']['stable']
base = data['base_url']
for r in data['releases']:
    if r['hash'] == stable_hash:
        print(base + '/' + r['archive'])
        break
EOF
<<< "$RELEASES")

echo "==> Downloading Flutter from: $FLUTTER_URL"
curl -fsSL "$FLUTTER_URL" -o /tmp/flutter.tar.xz

echo "==> Extracting Flutter SDK..."
mkdir -p /tmp/flutter-sdk
tar xf /tmp/flutter.tar.xz -C /tmp/flutter-sdk --strip-components=1
export PATH="$PATH:/tmp/flutter-sdk/bin"

echo "==> Configuring Flutter for web..."
flutter config --no-analytics --enable-web

echo "==> Installing dependencies..."
flutter pub get

echo "==> Building Flutter web (release)..."
flutter build web --release --base-href /

echo "==> Build complete! Output in build/web/"
