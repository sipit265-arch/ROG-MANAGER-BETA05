#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APK="${1:-/sdcard/Download/rog-manager-v84-v85-fixpack.apk}"
BASE_AIO="${2:-/sdcard/Download/ROG-MANAGER-AIO-V63-KSU-APK63.zip}"
OUT="${3:-/sdcard/Download/ROG-MANAGER-AIO-V64-KSU-APK84.zip}"

[ -s "$APK" ] || { echo "APK tidak ditemukan: $APK"; exit 1; }
[ -s "$BASE_AIO" ] || { echo "AIO ZIP dasar tidak ditemukan: $BASE_AIO"; exit 1; }
command -v unzip >/dev/null || { echo "unzip belum terpasang"; exit 1; }
command -v zip >/dev/null || { echo "zip belum terpasang"; exit 1; }

if command -v apksigner >/dev/null 2>&1; then
  apksigner verify "$APK" >/dev/null || { echo "Signature APK is invalid"; exit 1; }
fi
if command -v apkanalyzer >/dev/null 2>&1; then
  CODE="$(apkanalyzer manifest version-code "$APK" 2>/dev/null | tail -n 1 | tr -d '\r')"
  [ "$CODE" = "84" ] || { echo "Version code APK harus 84, terdeteksi: ${CODE:-Unknown}"; exit 1; }
fi

WORK="$(mktemp -d "$HOME/rog-aio-v64.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
unzip -q "$BASE_AIO" -d "$WORK"
[ -f "$WORK/module.prop" ] || { echo "module.prop AIO tidak ditemukan"; exit 1; }
[ -f "$WORK/rog-manager.apk" ] || { echo "rog-manager.apk AIO tidak ditemukan"; exit 1; }
cp -f "$APK" "$WORK/rog-manager.apk"
# Keep AIO runtime payload in sync with the audited APK source assets.
SRC_PAYLOAD="$ROOT/app/src/main/assets/payload/rog"
[ -d "$SRC_PAYLOAD" ] || { echo "Source payload ROG tidak ditemukan: $SRC_PAYLOAD"; exit 1; }
for f in util.sh backend.sh game_lib.sh gamed.sh gamed.pre-shim.sh; do
  [ -s "$SRC_PAYLOAD/$f" ] || { echo "Payload source missing: $f"; exit 1; }
  cp -f "$SRC_PAYLOAD/$f" "$WORK/payload/rog/$f"
done

sed -i 's/^version=.*/version=0.4.0-aio4.4-V64-V85-FIXPACK/' "$WORK/module.prop"
sed -i 's/^versionCode=.*/versionCode=440/' "$WORK/module.prop"
sed -i 's/^description=.*/description=All-in-one gaming, battery, charging, and device management module for KernelSU./' "$WORK/module.prop"

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
(cd "$WORK" && zip -qr -1 "$OUT" .)
unzip -tq "$OUT" || { echo "AIO ZIP failed validasi"; exit 1; }
echo "AIO ZIP BERHASIL: $OUT"
echo "APK versionCode: ${CODE:-verified-by-build-metadata}"
unzip -p "$OUT" module.prop
sha256sum "$OUT"
