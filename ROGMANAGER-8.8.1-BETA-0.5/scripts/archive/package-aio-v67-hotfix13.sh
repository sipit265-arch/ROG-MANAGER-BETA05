#!/data/data/com.termux/files/usr/bin/bash
# ROG MANAGER — paket jembatan AIO untuk Hotfix13 (App Profile daemon).
# Mengambil ZIP AIO V66 (module versionCode 443) sebagai basis, mengganti payload ROG
# dari source ini, menaikkan STAGE_VERSION 25 -> 26 dan menanam APK Hotfix13.
# Ini hanya jembatan sementara selama modul AIO masih memiliki runtime.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APK="${1:-/sdcard/Download/rog-manager-v89.1-hotfix13-app-profile-daemon.apk}"
BASE_AIO="${2:-/sdcard/Download/ROGMANAGER-AIO-V66-KSU-APK87-HOTFIX05-GLASS-STUDIO.zip}"
OUT="${3:-/sdcard/Download/ROGMANAGER-AIO-V67-KSU-APK95-HOTFIX13-APP-PROFILE-DAEMON.zip}"
WANT_CODE="95"
WANT_NAME="0.3.9-dev75-v89.1-hotfix13-app-profile-daemon"
MODULE_CODE="445"
MODULE_VERSION="0.4.0-aio4.8-V66-V95-HOTFIX13-APP-PROFILE-DAEMON"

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
[ "$CODE" = "$WANT_CODE" ] || { echo "Version code APK harus $WANT_CODE, terdeteksi: ${CODE:-Unknown}"; exit 1; }
[ "$NAME" = "$WANT_NAME" ] || { echo "Version name APK tidak cocok: ${NAME:-Unknown}"; exit 1; }

WORK="$(mktemp -d "${TMPDIR:-$HOME}/rog-aio-v67.XXXXXX")"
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

# Naikkan penanda staging; staging per-file atomik, config/riwayat tidak ditimpa, backup dibuat dulu.
if grep -q '^STAGE_VERSION=25$' "$WORK/service.sh"; then
  sed -i 's/^STAGE_VERSION=25$/STAGE_VERSION=26/' "$WORK/service.sh"
elif ! grep -q '^STAGE_VERSION=26$' "$WORK/service.sh"; then
  echo "STAGE_VERSION basis tidak dikenal; batalkan tanpa mengemas"; exit 1
fi
grep -q '^STAGE_VERSION=26$' "$WORK/service.sh" || { echo "AIO service staging failed dinaikkan ke 26"; exit 1; }
# Samakan tes staging bawaan dengan nilai yang benar-benar dihasilkan paket ini.
sed -i -E 's/ (24|25)$/ 26/; s/aio-stage-(24|25)-/aio-stage-26-/; s/ (438|443)$/ '"$MODULE_CODE"'/' "$WORK/tests/stage-test.sh"

cp -f "$APK" "$WORK/rog-manager.apk"
printf '%s\n' "$WANT_CODE" > "$WORK/rog-manager.versionCode"
chmod 0644 "$WORK/rog-manager.versionCode"

SRC_PAYLOAD="$ROOT/app/src/main/assets/payload/rog"
[ -d "$SRC_PAYLOAD" ] || { echo "Source payload ROG tidak ditemukan: $SRC_PAYLOAD"; exit 1; }
for f in util.sh backend.sh game_lib.sh gamed.sh gamed.pre-shim.sh mode.sh spoof.sh preset.sh tuning.sh tuning_common.sh tuning_engine.sh toast_install.sh customize.sh service.sh module.prop NOTICE.txt; do
  [ -s "$SRC_PAYLOAD/$f" ] || { echo "Payload source missing: $f"; exit 1; }
  sh -n "$SRC_PAYLOAD/$f" || { echo "Sintaks shell payload source failed: $f"; exit 1; }
  cp -f "$SRC_PAYLOAD/$f" "$WORK/payload/rog/$f"
done
grep -q 'BEGIN gamed supervision' "$WORK/payload/rog/service.sh" || { echo "service.sh payload bukan versi Hotfix13"; exit 1; }
grep -q 'GAMED_LOCKDIR="\$DATA/.gamed.lock"' "$WORK/payload/rog/service.sh" || { echo "service.sh payload memakai path lock yang salah"; exit 1; }

sed -i "s/^version=.*/version=$MODULE_VERSION/" "$WORK/module.prop"
sed -i "s/^versionCode=.*/versionCode=$MODULE_CODE/" "$WORK/module.prop"
sed -i 's/^description=.*/description=All-in-one gaming, battery, charging, and device management module for KernelSU./' "$WORK/module.prop"

# Jalankan tes staging bawaan terhadap isi paket sebelum dikemas.
( cd "$WORK" && sh tests/stage-test.sh > "$WORK/.stage-test.out" 2>&1 ) || { cat "$WORK/.stage-test.out"; echo "Tes staging AIO failed; paket dibatalkan"; exit 1; }
tail -n 1 "$WORK/.stage-test.out"
rm -f "$WORK/.stage-test.out"

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
(cd "$WORK" && zip -qr -1 "$OUT" .)
unzip -tq "$OUT" || { echo "AIO ZIP failed validasi"; exit 1; }
echo "AIO ZIP BERHASIL: $OUT"
[ "$(unzip -p "$OUT" rog-manager.versionCode | tr -d '\r\n')" = "$WANT_CODE" ] || { echo "Marker APK di ZIP salah"; exit 1; }
[ "$(unzip -p "$OUT" module.prop | sed -n 's/^versionCode=//p' | head -n 1)" = "$MODULE_CODE" ] || { echo "Module versionCode salah"; exit 1; }
[ "$(unzip -p "$OUT" rog-manager.apk | sha256sum | awk '{print $1}')" = "$(sha256sum "$APK" | awk '{print $1}')" ] || { echo "APK dalam AIO tidak identik dengan APK input"; exit 1; }
echo "APK package=$PKG versionCode=$CODE versionName=$NAME"
unzip -p "$OUT" module.prop
sha256sum "$OUT"
