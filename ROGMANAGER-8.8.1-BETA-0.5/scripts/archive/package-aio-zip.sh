#!/data/data/com.termux/files/usr/bin/bash
# Termux: merakit ZIP AIO final = modul AIO + APK hasil build.
# Pakai:  bash scripts/package-aio-zip.sh <folder-modul-AIO> <app-debug.apk> <output.zip>
# Butuh:  pkg install aapt2 zip
set -euo pipefail
AIO="${1:?folder modul AIO}"; APK="${2:?APK hasil build}"; OUT="${3:?output zip}"
command -v aapt2 >/dev/null || { echo 'aapt2 belum ada: pkg install aapt2'; exit 1; }
command -v zip >/dev/null || { echo 'zip belum ada: pkg install zip'; exit 1; }
[ -s "$AIO/module.prop" ] || { echo "module.prop tidak ditemukan di $AIO"; exit 1; }
BADGING=$(aapt2 dump badging "$APK")
GOT=$(printf '%s\n' "$BADGING" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" | head -n 1)
PKG=$(printf '%s\n' "$BADGING" | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -n 1)
[ "$PKG" = "com.kynos88.rogbattery" ] || { echo "package APK salah: '$PKG'"; exit 1; }
printf '%s' "$GOT" | grep -Eq '^[0-9]+$' || { echo "versionCode APK is invalid: '$GOT'"; exit 1; }
STAGE=$(mktemp -d); trap 'rm -rf "$STAGE"' EXIT
cp -a "$AIO/." "$STAGE/"
cp "$APK" "$STAGE/rog-manager.apk"; chmod 0644 "$STAGE/rog-manager.apk"
# Sinkronkan marker installer dengan versionCode APK yang benar-benar dipaketkan.
printf '%s\n' "$GOT" > "$STAGE/rog-manager.versionCode"
rm -f "$OUT"
(cd "$STAGE" && zip -qr -X "$OUT" .)
echo "ZIP SIAP: $OUT (APK versionCode=$GOT)"
