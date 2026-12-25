#!/usr/bin/env bash
# Secure release build — obfuscated Dart + explicit API URLs.
set -euo pipefail
cd "$(dirname "$0")/.."

API_BASE_URL="${API_BASE_URL:-https://mymadec.madec.ma:10843}"
MEDIA_BASE_URL="${MEDIA_BASE_URL:-https://mymadec.madec.ma:10843}"
ALLOW_INSECURE_HTTP="${ALLOW_INSECURE_HTTP:-false}"
TLS_PIN_SHA256="${TLS_PIN_SHA256:-}"

echo "Building secure release APK..."
echo "  API_BASE_URL=$API_BASE_URL"
echo "  MEDIA_BASE_URL=$MEDIA_BASE_URL"
echo "  ALLOW_INSECURE_HTTP=$ALLOW_INSECURE_HTTP"

flutter pub get
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/debug-info \
  --split-per-abi \
  --tree-shake-icons \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=MEDIA_BASE_URL="$MEDIA_BASE_URL" \
  --dart-define=ALLOW_INSECURE_HTTP="$ALLOW_INSECURE_HTTP" \
  --dart-define=TLS_PIN_SHA256="$TLS_PIN_SHA256"

OUT_DIR="build/app/outputs/flutter-apk"
ARM64="$OUT_DIR/app-arm64-v8a-release.apk"
UNIVERSAL="$OUT_DIR/app-release.apk"

if [[ -f "$ARM64" ]]; then
  cp "$ARM64" "$OUT_DIR/myMadec.apk"
  echo "APK (arm64, recommandé): $OUT_DIR/myMadec.apk"
else
  cp "$UNIVERSAL" "$OUT_DIR/myMadec.apk"
  echo "APK (universal): $OUT_DIR/myMadec.apk"
fi

ls -lh "$OUT_DIR"/*.apk 2>/dev/null || true
