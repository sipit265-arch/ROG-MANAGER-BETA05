#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APK="${1:-/sdcard/Download/rog-manager-v89.1-hotfix09-fps-hud.apk}"
BASE_AIO="${2:-/sdcard/Download/ROGMANAGER-AIO-V66-KSU-APK87-HOTFIX05-GLASS-STUDIO.zip}"
OUT="${3:-/sdcard/Download/ROGMANAGER-AIO-V66-KSU-APK91-HOTFIX09-FPS-HUD.zip}"

[ -s "$APK" ] || { echo "APK tidak ditemukan: $APK"; exit 1; }
[ -s "$BASE_AIO" ] || { echo "AIO ZIP dasar tidak ditemukan: $BASE_AIO"; exit 1; }
command -v unzip >/dev/null || { echo "unzip belum terpasang"; exit 1; }
command -v zip >/dev/null || { echo "zip belum terpasang"; exit 1; }

# Fail closed: never package an APK whose package/version cannot be independently read.
if command -v apksigner >/dev/null 2>&1; then
  apksigner verify "$APK" >/dev/null || { echo "Signature APK is invalid"; exit 1; }
else
  echo "PERINGATAN: apksigner is unavailable; signature APK belum diverifikasi"
fi
if command -v apkanalyzer >/dev/null 2>&1; then
  PKG="$(apkanalyzer manifest application-id "$APK" 2>/dev/null | tail -n 1 | tr -d '\r')"
  CODE="$(apkanalyzer manifest version-code "$APK" 2>/dev/null | tail -n 1 | tr -d '\r')"
  NAME="$(apkanalyzer manifest version-name "$APK" 2>/dev/null | tail -n 1 | tr -d '\r')"
elif command -v aapt >/dev/null 2>&1; then
  BADGING="$(aapt dump badging "$APK" 2>/dev/null | head -n 1)"
  PKG="$(printf '%s\n' "$BADGING" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")"
  CODE="$(printf '%s\n' "$BADGING" | sed -n "s/.*versionCode='\([^']*\)'.*/\1/p")"
  NAME="$(printf '%s\n' "$BADGING" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p")"
else
  echo "apkanalyzer atau aapt wajib tersedia untuk memvalidasi metadata APK"; exit 1
fi
[ "$PKG" = "com.kynos88.rogbattery" ] || { echo "Package APK salah: ${PKG:-Unknown}"; exit 1; }
[ "$CODE" = "91" ] || { echo "Version code APK harus 91, terdeteksi: ${CODE:-Unknown}"; exit 1; }
[ "$NAME" = "0.3.9-dev71-v89.1-hotfix09-fps-hud" ] || { echo "Version name APK tidak cocok: ${NAME:-Unknown}"; exit 1; }

WORK="$(mktemp -d "$HOME/rog-aio-v66.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
unzip -q "$BASE_AIO" -d "$WORK"
[ -f "$WORK/module.prop" ] || { echo "module.prop AIO tidak ditemukan"; exit 1; }
[ -f "$WORK/rog-manager.apk" ] || { echo "rog-manager.apk AIO tidak ditemukan"; exit 1; }
grep -q '^id=rog_manager_aio$' "$WORK/module.prop" || { echo "ZIP dasar bukan modul ROG MANAGER AIO"; exit 1; }
BASE_MODULE_CODE="$(sed -n 's/^versionCode=//p' "$WORK/module.prop" | head -n 1)"
[ "$BASE_MODULE_CODE" = "443" ] || { echo "Basis AIO harus V66 code 443 (AIO v4.6): ${BASE_MODULE_CODE:-Unknown}"; exit 1; }
BASE_APK_CODE="$(cat "$WORK/rog-manager.versionCode" 2>/dev/null | tr -d '\r\n')"
[ "$BASE_APK_CODE" = "87" ] || { echo "Marker APK basis V66 harus 87: ${BASE_APK_CODE:-Unknown}"; exit 1; }
[ -d "$WORK/payload/rog" ] || { echo "Payload ROG pada ZIP dasar tidak lengkap"; exit 1; }
# Raise the runtime staging marker in the known V66 base archive; staging is atomic
# and user config/history remain excluded by the existing service stage list.
if grep -q '^STAGE_VERSION=25$' "$WORK/service.sh"; then
  sed -i 's/^STAGE_VERSION=25$/STAGE_VERSION=26/' "$WORK/service.sh"
elif ! grep -q '^STAGE_VERSION=26$' "$WORK/service.sh"; then
  echo "STAGE_VERSION basis tidak dikenal; batalkan tanpa mengemas"; exit 1
fi
grep -q '^STAGE_VERSION=26$' "$WORK/service.sh" || { echo "AIO service staging failed dinaikkan ke 26"; exit 1; }
# Keep the bundled staging audit aligned with the emitted module version.
sed -i -E 's/ (24|25)$/ 26/; s/aio-stage-(24|25)-/aio-stage-26-/; s/ 443$/ 444/' "$WORK/tests/stage-test.sh"
cp -f "$APK" "$WORK/rog-manager.apk"
# Set the bundled marker to the APK version independently verified above.
printf '91\n' > "$WORK/rog-manager.versionCode"
chmod 0644 "$WORK/rog-manager.versionCode"
SRC_PAYLOAD="$ROOT/app/src/main/assets/payload/rog"
[ -d "$SRC_PAYLOAD" ] || { echo "Source payload ROG tidak ditemukan: $SRC_PAYLOAD"; exit 1; }
for f in util.sh backend.sh game_lib.sh gamed.sh gamed.pre-shim.sh mode.sh spoof.sh preset.sh tuning.sh tuning_common.sh tuning_engine.sh toast_install.sh customize.sh service.sh module.prop NOTICE.txt; do
  [ -s "$SRC_PAYLOAD/$f" ] || { echo "Payload source missing: $f"; exit 1; }
  sh -n "$SRC_PAYLOAD/$f" || { echo "Sintaks shell payload source failed: $f"; exit 1; }
  cp -f "$SRC_PAYLOAD/$f" "$WORK/payload/rog/$f"
done

sed -i 's/^version=.*/version=0.4.0-aio4.7-V66-V91-HOTFIX09-FPS-HUD/' "$WORK/module.prop"
sed -i 's/^versionCode=.*/versionCode=444/' "$WORK/module.prop"
sed -i 's/^description=.*/description=All-in-one gaming, battery, charging, and device management module for KernelSU./' "$WORK/module.prop"

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
(cd "$WORK" && zip -qr -1 "$OUT" .)
unzip -tq "$OUT" || { echo "AIO ZIP failed validasi"; exit 1; }
echo "AIO ZIP BERHASIL: $OUT"
PACKAGED_CODE="$(unzip -p "$OUT" rog-manager.versionCode | tr -d '\r\n')"
[ "$PACKAGED_CODE" = "91" ] || { echo "Marker APK di ZIP salah: $PACKAGED_CODE"; exit 1; }
PACKAGED_MODULE_CODE="$(unzip -p "$OUT" module.prop | sed -n 's/^versionCode=//p' | head -n 1)"
[ "$PACKAGED_MODULE_CODE" = "444" ] || { echo "Module versionCode salah: $PACKAGED_MODULE_CODE"; exit 1; }
[ "$(unzip -p "$OUT" rog-manager.apk | sha256sum | awk '{print $1}')" = "$(sha256sum "$APK" | awk '{print $1}')" ] || { echo "APK dalam AIO tidak identik dengan APK input"; exit 1; }
echo "APK package=$PKG versionCode=$CODE versionName=$NAME"
unzip -p "$OUT" module.prop
sha256sum "$OUT"
