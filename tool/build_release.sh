#!/usr/bin/env bash
# Usage: BASE_URL=https://... PINS=<spki hashes> [ZOLAN_KEYSTORE_PATH, ZOLAN_KEYSTORE_PASSWORD, ZOLAN_KEY_ALIAS, ZOLAN_KEY_PASSWORD] bash tool/build_release.sh appbundle|apk|ipa

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TARGET="${1:-}"
case "$TARGET" in
  appbundle | apk | ipa) ;;
  *)
    echo "error: first argument must be appbundle, apk or ipa" >&2
    exit 64
    ;;
esac

die() {
  echo "error: $1" >&2
  exit 1
}

require_env() {
  local name
  local missing=""
  for name in "$@"; do
    if [ -z "${!name:-}" ]; then missing="$missing $name"; fi
  done
  [ -z "$missing" ] || die "missing environment variables:$missing"
}

require_env BASE_URL PINS

case "$BASE_URL" in
  https://*) ;;
  *) die "BASE_URL must start with https://" ;;
esac
case "$BASE_URL" in
  *replace-with*) die "BASE_URL is still a placeholder" ;;
esac
case "${USE_MOCKS:-false}" in
  false) ;;
  *) die "USE_MOCKS must not be set for a release build" ;;
esac

if [ "$TARGET" != ipa ]; then
  require_env ZOLAN_KEYSTORE_PATH ZOLAN_KEYSTORE_PASSWORD ZOLAN_KEY_ALIAS ZOLAN_KEY_PASSWORD
  [ -f "$ZOLAN_KEYSTORE_PATH" ] || die "ZOLAN_KEYSTORE_PATH does not point to a file"
fi

bash tool/security_check.sh

SYMBOLS_DIR="build/symbols"
ARCHIVE_DIR="build/symbols-archive"
rm -rf "$SYMBOLS_DIR"
mkdir -p "$SYMBOLS_DIR" "$ARCHIVE_DIR"

flutter build "$TARGET" --release \
  --obfuscate \
  --split-debug-info="$SYMBOLS_DIR" \
  --dart-define=APP_ENV="${APP_ENV:-prod}" \
  --dart-define=BASE_URL="$BASE_URL" \
  --dart-define=PINS="$PINS" \
  --dart-define=USE_MOCKS=false

VERSION="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -1 | tr '+' '-')"
ARCHIVE="$ARCHIVE_DIR/symbols-$TARGET-${VERSION:-unknown}-$(date -u +%Y%m%dT%H%M%SZ).tar.gz"
tar -czf "$ARCHIVE" -C "$SYMBOLS_DIR" .
echo "symbols archived at $ARCHIVE"
echo "upload the archive to the crash reporting and release store before shipping"
