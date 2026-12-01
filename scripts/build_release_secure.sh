#!/usr/bin/env bash
# Secure release build: obfuscated Dart, HTTPS only, release keystore required.
#
#   API_BASE_URL=https://api.example.com MEDIA_BASE_URL=https://api.example.com \
#     ./scripts/build_release_secure.sh
#
# Optional pinning: TLS_PINNED_CA_B64="$(base64 -w0 pinned-ca-bundle.pem)"
set -euo pipefail
cd "$(dirname "$0")/.."

: "${API_BASE_URL:?Set API_BASE_URL (https://...)}"
: "${MEDIA_BASE_URL:?Set MEDIA_BASE_URL (https://...)}"
TLS_PINNED_CA_B64="${TLS_PINNED_CA_B64:-}"

for url in "$API_BASE_URL" "$MEDIA_BASE_URL"; do
  if [[ "$url" != https://* ]]; then
    echo "Refusing non-HTTPS URL: $url" >&2
    exit 1
  fi
done

if [[ ! -f android/key.properties ]]; then
  echo "android/key.properties is missing (see key.properties.example)" >&2
  exit 1
fi

echo "Building secure release APK..."
echo "  API_BASE_URL=$API_BASE_URL"
echo "  MEDIA_BASE_URL=$MEDIA_BASE_URL"

flutter pub get
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/debug-info \
  --split-per-abi \
  --tree-shake-icons \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=MEDIA_BASE_URL="$MEDIA_BASE_URL" \
  --dart-define=ALLOW_INSECURE_HTTP=false \
  --dart-define=TLS_PINNED_CA_B64="$TLS_PINNED_CA_B64"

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
