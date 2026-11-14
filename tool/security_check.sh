#!/usr/bin/env bash
# Usage: bash tool/security_check.sh   (ZL_ROOT=<dir> to scan another tree, ZL_STATIC_ONLY=1 to skip the tool based checks)

set -u

ROOT="${ZL_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
ALLOWLIST="$ROOT/tool/security_allowlist.txt"
STATIC_ONLY="${ZL_STATIC_ONLY:-0}"
STRICT_TOOLS="${ZL_STRICT_TOOLS:-${CI:-0}}"
FAILED=0

cd "$ROOT" || exit 2

fail() {
  echo "FAIL  $1"
  [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/      /'
  FAILED=1
}

pass() {
  echo "ok    $1"
}

skip() {
  echo "skip  $1"
}

allowed_paths() {
  awk -v id="$1" '$1 == id { print $2 }' "$ALLOWLIST" 2>/dev/null
}

apply_allowlist() {
  local id="$1" allowed line path
  allowed="$(allowed_paths "$id")"
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    path="${line%%:*}"
    if [ -n "$allowed" ] && printf '%s\n' "$allowed" | grep -qxF -- "$path"; then
      continue
    fi
    printf '%s\n' "$line"
  done
}

exclude_paths() {
  local pattern="$1"
  grep -vE "$pattern" || true
}

check() {
  local name="$1" matches="$2"
  if [ -n "$matches" ]; then
    fail "$name" "$matches"
  else
    pass "$name"
  fi
}

search() {
  grep -rnE --include='*.dart' "$1" "${@:2}" 2>/dev/null || true
}

check_allowlist_reasons() {
  local bad
  bad="$(awk 'NF > 0 && $0 !~ /^#/ && NF < 3 { print "line " NR ": " $0 }' "$ALLOWLIST" 2>/dev/null)"
  check "allowlist entries carry a reason" "$bad"
}

check_analyzer() {
  if [ "$STATIC_ONLY" = 1 ]; then skip "flutter analyze --fatal-infos (static only)"; return; fi
  if flutter analyze --fatal-infos >/tmp/zl_analyze.out 2>&1; then
    pass "flutter analyze --fatal-infos"
  else
    fail "flutter analyze --fatal-infos" "$(tail -20 /tmp/zl_analyze.out)"
  fi
  rm -f /tmp/zl_analyze.out
}

check_pinned_flutter() {
  if [ "$STATIC_ONLY" = 1 ]; then skip "pinned Flutter version (static only)"; return; fi
  local pinned actual
  pinned="$(sed -n 's/.*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' .fvmrc 2>/dev/null | head -1)"
  if [ -z "$pinned" ]; then fail "pinned Flutter version" ".fvmrc missing or has no flutter entry"; return; fi
  actual="$(flutter --version --machine 2>/dev/null | sed -n 's/.*"frameworkVersion"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
  if [ "$pinned" = "$actual" ]; then
    pass "pinned Flutter version ($pinned)"
  else
    fail "pinned Flutter version" "pinned $pinned, running ${actual:-unknown}"
  fi
}

check_locked_dependencies() {
  if [ "$STATIC_ONLY" = 1 ]; then skip "flutter pub get --enforce-lockfile (static only)"; return; fi
  if flutter pub get --enforce-lockfile >/tmp/zl_pub.out 2>&1; then
    pass "flutter pub get --enforce-lockfile"
  else
    fail "flutter pub get --enforce-lockfile" "$(tail -10 /tmp/zl_pub.out)"
  fi
  rm -f /tmp/zl_pub.out
}

run_external_tool() {
  local label="$1" binary="$2"
  shift 2
  if [ "$STATIC_ONLY" = 1 ]; then skip "$label (static only)"; return; fi
  if ! command -v "$binary" >/dev/null 2>&1; then
    if [ "$STRICT_TOOLS" = 0 ]; then skip "$label ($binary not installed, required in CI)"; else fail "$label" "$binary is not installed"; fi
    return
  fi
  if "$binary" "$@" >/tmp/zl_tool.out 2>&1; then
    pass "$label"
  else
    fail "$label" "$(tail -30 /tmp/zl_tool.out)"
  fi
  rm -f /tmp/zl_tool.out
}

check_secrets() {
  if [ "$STATIC_ONLY" = 1 ]; then skip "gitleaks (static only)"; return; fi
  if ! command -v gitleaks >/dev/null 2>&1; then
    if [ "$STRICT_TOOLS" = 0 ]; then skip "gitleaks (not installed, required in CI)"; else fail "gitleaks" "gitleaks is not installed"; fi
    return
  fi
  local scan ignore result=0
  scan="$(mktemp -d)"
  ignore="$(mktemp)"
  awk -v dir="$scan" '$1 == "gitleaks" { print dir "/" $2 }' "$ALLOWLIST" 2>/dev/null >"$ignore"
  if git rev-parse --git-dir >/dev/null 2>&1; then
    git ls-files -co --exclude-standard -z | xargs -0 -I{} sh -c 'mkdir -p "$1/$(dirname "$2")" && cp "$2" "$1/$2" 2>/dev/null' _ "$scan" {}
  else
    cp -R . "$scan"
  fi
  gitleaks detect --no-git --no-banner --no-color -v -s "$scan" --gitleaks-ignore-path "$ignore" >/tmp/zl_gitleaks.out 2>&1 || result=$?
  if [ "$result" = 0 ]; then
    pass "gitleaks"
  else
    fail "gitleaks" "$(tail -30 /tmp/zl_gitleaks.out)"
  fi
  rm -rf "$scan" "$ignore" /tmp/zl_gitleaks.out
}

check_allowlist_reasons
check_analyzer
check_pinned_flutter

check "no print or debugPrint outside lib/core/log" \
  "$(search '(^|[^A-Za-z0-9_.])(print|debugPrint)\(' lib | exclude_paths '^lib/core/log/')"

check "clipboard only through ZlClipboard" \
  "$(search '(^|[^A-Za-z0-9_])Clipboard\.(setData|getData)' lib | exclude_paths '^lib/core/security/zl_clipboard\.dart:')"

check "secure storage only inside lib/core/security" \
  "$(search 'FlutterSecureStorage\(' lib | exclude_paths '^lib/core/security/')"

check "biometrics only through ZlBiometrics" \
  "$(search 'LocalAuthentication\(' lib | exclude_paths '^lib/core/security/zl_biometrics\.dart:')"

check "GetStorage and storage writes only inside lib/core/security" \
  "$(search '(GetStorage\(|[Bb]ox\.write\(|[Ss]torage\.write\()' lib | exclude_paths '^lib/core/security/' | apply_allowlist storage-write)"

check "temp and document directories only inside lib/core/security" \
  "$(search '(getTemporaryDirectory|getApplicationDocumentsDirectory|getApplicationSupportDirectory)' lib | exclude_paths '^lib/core/security/')"

check "no raw TextField in lib/view" \
  "$(search '(^|[^A-Za-z0-9_])TextField\(' lib/view | apply_allowlist raw-textfield)"

check "money routes only through ZlMoneyNav" \
  "$(search 'PaymentRoutes\.(recipientOf|payment)\b|WalletRoutes\.(convert|addMoney)\b|getAccountOf' lib/view lib/controller | exclude_paths '^lib/view/payment/' | apply_allowlist money-route)"

check "no cleartext http" \
  "$(grep -rnE 'http://' lib android/app/src/main ios/Runner 2>/dev/null | grep -vE 'schemas\.android\.com|www\.apple\.com/DTDs|xmlns' || true)"

check "no cleartext traffic exceptions" \
  "$(grep -rnE 'usesCleartextTraffic="true"|NSAllowsArbitraryLoads' android/app/src/main ios/Runner 2>/dev/null || true)"

check "no double amounts in data or services" \
  "$(search 'double amount' lib/core/data lib/core/services)"

if grep -q -- '--obfuscate' tool/build_release.sh 2>/dev/null && grep -q -- '--split-debug-info' tool/build_release.sh 2>/dev/null; then
  pass "release script obfuscates and splits debug info"
else
  fail "release script obfuscates and splits debug info" "tool/build_release.sh must pass --obfuscate and --split-debug-info"
fi

if grep -q 'android:allowBackup="false"' android/app/src/main/AndroidManifest.xml 2>/dev/null; then
  pass "backups off"
else
  fail "backups off" "android/app/src/main/AndroidManifest.xml must set android:allowBackup=\"false\""
fi

check_locked_dependencies
run_external_tool "osv-scanner" osv-scanner --lockfile=pubspec.lock
check_secrets

if [ "$FAILED" = 0 ]; then
  echo "security checks passed"
else
  echo "security checks failed"
fi
exit "$FAILED"
