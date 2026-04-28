#!/bin/bash
# Vercel build script — installs Flutter SDK and builds the web app.
# Runs as root on Vercel, so we fix git safe-directory and suppress warnings.
set -e

FLUTTER_PINNED="3.38.1"
RELEASES_URL="https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json"
RELEASES_FILE="/tmp/flutter_releases.json"

# ── Fix git "dubious ownership" error (Vercel runs builds as root) ────────────
git config --global --add safe.directory '*'

echo "==> Fetching Flutter release info..."
if curl -fsSL --max-time 30 "$RELEASES_URL" -o "$RELEASES_FILE" 2>/dev/null && [ -s "$RELEASES_FILE" ]; then
  FLUTTER_URL=$(python3 - "$RELEASES_FILE" <<'PYEOF'
import json, sys
try:
    with open(sys.argv[1]) as f:
        data = json.load(f)
    stable_hash = data['current_release']['stable']
    base = data['base_url']
    for r in data['releases']:
        if r['hash'] == stable_hash:
            print(base + '/' + r['archive'])
            break
except Exception:
    pass
PYEOF
)
fi

if [ -z "$FLUTTER_URL" ]; then
  echo "==> Dynamic lookup failed — using pinned Flutter ${FLUTTER_PINNED}..."
  FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_PINNED}-stable.tar.xz"
fi

echo "==> Downloading Flutter from: $FLUTTER_URL"
curl -fsSL "$FLUTTER_URL" -o /tmp/flutter.tar.xz

echo "==> Extracting Flutter SDK..."
mkdir -p /tmp/flutter-sdk
tar xf /tmp/flutter.tar.xz -C /tmp/flutter-sdk --strip-components=1
export PATH="$PATH:/tmp/flutter-sdk/bin"

# Suppress Flutter root warning and analytics
export FLUTTER_SUPPRESS_ANALYTICS=true

echo "==> Configuring Flutter..."
flutter config --no-analytics --enable-web

echo "==> Installing dependencies..."
flutter pub get

echo "==> Building Flutter web (release)..."
flutter build web --release --base-href /

echo "==> Done! Output in build/web/"
