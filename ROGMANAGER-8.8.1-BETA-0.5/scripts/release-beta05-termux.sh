#!/data/data/com.termux/files/usr/bin/bash
# Build APK 891, verify source pairing and signer continuity, then package AIO 460.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="${1:-/sdcard/Download/ROGMANAGER-AIO-KSU-8.8.1-BETA-0.4-HF15-R2.zip}"
OUTDIR="${2:-/sdcard/Download}"
LOG="$OUTDIR/ROGMANAGER-BETA-0.5-RELEASE.log"
mkdir -p "$OUTDIR"
exec > >(tee "$LOG") 2>&1
cd "$ROOT"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
APK="$ROOT/app/build/outputs/apk/debug/app-debug.apk"
OUTAPK="$OUTDIR/ROGMANAGER-8.8.1-BETA-0.5.apk"
OUTAIO="$OUTDIR/ROGMANAGER-AIO-KSU-8.8.1-BETA-0.5.zip"

for c in java gradle unzip zip apkanalyzer apksigner; do
  command -v "$c" >/dev/null 2>&1 || { echo "ERROR: missing command: $c"; exit 1; }
done
[ -d "$ANDROID_HOME/platforms/android-36" ] || { echo "ERROR: Android SDK platform 36 missing: $ANDROID_HOME"; exit 1; }
[ -s "$BASE" ] || { echo "ERROR: base AIO ZIP not found: $BASE"; exit 1; }

printf '\n[1/7] Build APK\n'
gradle --no-daemon :app:assembleDebug
[ -s "$APK" ] || { echo 'ERROR: APK not generated'; exit 1; }

printf '\n[2/7] Verify APK identity\n'
PKG="$(apkanalyzer manifest application-id "$APK" | tail -n1 | tr -d '\r')"
CODE="$(apkanalyzer manifest version-code "$APK" | tail -n1 | tr -d '\r')"
NAME="$(apkanalyzer manifest version-name "$APK" | tail -n1 | tr -d '\r')"
printf 'package=%s\nversionCode=%s\nversionName=%s\n' "$PKG" "$CODE" "$NAME"
[ "$PKG" = 'com.kynos88.rog' ] && [ "$CODE" = '891' ] && [ "$NAME" = '8.8.1 Beta-0.5' ] || { echo 'ERROR: APK metadata mismatch'; exit 1; }
apksigner verify --verbose "$APK"

printf '\n[3/7] Verify APK source payload pairing\n'
bash tests/apk-source-pairing-check.sh "$APK"

printf '\n[4/7] Verify signing certificate continuity with base AIO\n'
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
unzip -p "$BASE" rog-manager.apk > "$TMP/base.apk"
[ -s "$TMP/base.apk" ] || { echo 'ERROR: base AIO does not contain rog-manager.apk'; exit 1; }
OLD_CERT="$(apksigner verify --print-certs "$TMP/base.apk" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -n1)"
NEW_CERT="$(apksigner verify --print-certs "$APK" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -n1)"
printf 'base signer SHA256=%s\nnew signer SHA256=%s\n' "$OLD_CERT" "$NEW_CERT"
[ -n "$OLD_CERT" ] && [ "$OLD_CERT" = "$NEW_CERT" ] || { echo 'ERROR: signing certificate differs; refusing release'; exit 1; }

printf '\n[5/7] Copy APK to release directory\n'
cp -f "$APK" "$OUTAPK"

printf '\n[6/7] Package synchronized AIO 460\n'
bash scripts/package-aio-hf15-r2.sh "$OUTAPK" "$BASE" "$OUTAIO"

printf '\n[7/7] Final artifacts\n'
unzip -tq "$OUTAIO"
sha256sum "$OUTAPK" "$OUTAIO" | tee "$OUTDIR/ROGMANAGER-BETA-0.5-SHA256.txt"
printf '\nRELEASE PAIR VERIFIED\nAPK: %s\nAIO: %s\nLOG: %s\n' "$OUTAPK" "$OUTAIO" "$LOG"
if command -v termux-clipboard-set >/dev/null 2>&1; then termux-clipboard-set < "$LOG" 2>/dev/null || true; fi
