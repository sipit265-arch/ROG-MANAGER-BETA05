#!/data/data/com.termux/files/usr/bin/bash
# Package synchronized HF15-R2 AIO from the supplied KernelSU AIO ZIP and a freshly built APK.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APK="${1:?Usage: bash scripts/package-aio-hf15-r2.sh <hf15-r2.apk> <base-aio.zip> <output.zip>}"
BASE="${2:?Missing base AIO ZIP}"
OUT="${3:?Missing output ZIP}"
WANT_PKG=com.kynos88.rog
WANT_CODE=891
WANT_NAME="8.8.1 Beta-0.5"
MODULE_CODE=460
MODULE_VERSION="8.8.1 Beta-0.5"
command -v unzip >/dev/null && command -v zip >/dev/null || { echo 'Install unzip and zip first'; exit 1; }
[ -s "$APK" ] && [ -s "$BASE" ] || { echo 'APK/base ZIP missing'; exit 1; }
if command -v apkanalyzer >/dev/null 2>&1; then
  PKG=$(apkanalyzer manifest application-id "$APK" | tail -n1 | tr -d '\r')
  CODE=$(apkanalyzer manifest version-code "$APK" | tail -n1 | tr -d '\r')
  NAME=$(apkanalyzer manifest version-name "$APK" | tail -n1 | tr -d '\r')
elif command -v aapt >/dev/null 2>&1; then
  B=$(aapt dump badging "$APK" | head -n1)
  PKG=$(printf '%s\n' "$B" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
  CODE=$(printf '%s\n' "$B" | sed -n "s/.*versionCode='\([^']*\)'.*/\1/p")
  NAME=$(printf '%s\n' "$B" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p")
else
  echo 'apkanalyzer or aapt required'; exit 1
fi
[ "$PKG" = "$WANT_PKG" ] && [ "$CODE" = "$WANT_CODE" ] && [ "$NAME" = "$WANT_NAME" ] || {
  echo "APK metadata mismatch: $PKG / $CODE / $NAME"; exit 1;
}
if command -v apksigner >/dev/null 2>&1; then apksigner verify "$APK" >/dev/null; else echo 'WARNING: apksigner unavailable; signature not checked'; fi
TMPROOT=$(mktemp -d "${TMPDIR:-$HOME}/rog-aio-hf15-r2.XXXXXX")
trap 'rm -rf "$TMPROOT"' EXIT
unzip -q "$BASE" -d "$TMPROOT"
if [ -f "$TMPROOT/rog_manager_aio/module.prop" ]; then
  WORK="$TMPROOT/rog_manager_aio"
elif [ -f "$TMPROOT/module.prop" ]; then
  WORK="$TMPROOT"
else
  echo 'Wrong base AIO: module.prop not found'; exit 1
fi
[ -f "$WORK/module.prop" ] && grep -q '^id=rog_manager_aio$' "$WORK/module.prop" || { echo 'Wrong base AIO'; exit 1; }
# Copy canonical source payloads. Never touch persistent config/history.
SRC="$ROOT/app/src/main/assets/payload"
for f in util.sh backend.sh game_lib.sh gamed.sh gamed.pre-shim.sh mode.sh spoof.sh preset.sh tuning.sh tuning_common.sh tuning_engine.sh toast_install.sh customize.sh service.sh module.prop NOTICE.txt; do
  [ -s "$SRC/rog/$f" ] || { echo "Missing source ROG payload: $f"; exit 1; }
  sh -n "$SRC/rog/$f"
  cp -f "$SRC/rog/$f" "$WORK/payload/rog/$f"
done
for f in backend.sh service.sh integrity.sha256; do
  [ -s "$SRC/fc/$f" ] || { echo "Missing source FC payload: $f"; exit 1; }
  sh -n "$SRC/fc/$f"
  cp -f "$SRC/fc/$f" "$WORK/payload/fc/$f"
done
# Regenerate and verify the manifest from the exact payload copied above.
(cd "$WORK/payload/fc" && sha256sum backend.sh service.sh > integrity.sha256 && sha256sum -c integrity.sha256)
# Apply reviewed AIO service/metadata/test templates from this source release.
TEMPLATE="$ROOT/aio-hf15-r2-template"
for f in customize.sh service.sh module.prop stage-test.sh uninstall-static-test.sh README-ID.txt PAYLOAD-DECISION.md uninstall.sh fc-recovery.sh post-fs-data.sh; do
  [ -s "$TEMPLATE/$f" ] || { echo "Missing AIO template: $f"; exit 1; }
done
cp -f "$TEMPLATE/customize.sh" "$WORK/customize.sh"
cp -f "$TEMPLATE/service.sh" "$WORK/service.sh"
cp -f "$TEMPLATE/module.prop" "$WORK/module.prop"
cp -f "$TEMPLATE/stage-test.sh" "$WORK/tests/stage-test.sh"
cp -f "$TEMPLATE/uninstall-static-test.sh" "$WORK/tests/uninstall-static-test.sh"
cp -f "$TEMPLATE/README-ID.txt" "$WORK/README-ID.txt"
cp -f "$TEMPLATE/PAYLOAD-DECISION.md" "$WORK/PAYLOAD-DECISION.md"
cp -f "$TEMPLATE/uninstall.sh" "$WORK/uninstall.sh"
cp -f "$TEMPLATE/fc-recovery.sh" "$WORK/fc-recovery.sh"
cp -f "$TEMPLATE/post-fs-data.sh" "$WORK/post-fs-data.sh"
sh -n "$WORK/fc-recovery.sh"
sh -n "$WORK/post-fs-data.sh"
# Remove duplicate root vendor/ if present and replace 0-byte thermal daemon stubs
if [ -d "$WORK/vendor" ]; then
  mkdir -p "$WORK/system/vendor"
  cp -rn "$WORK/vendor/." "$WORK/system/vendor/" || true
  rm -rf "$WORK/vendor"
fi
for _bin in mi_thermald thermal_factory; do
  _tb="$WORK/system/vendor/bin/$_bin"
  if [ -e "$_tb" ] && [ ! -s "$_tb" ]; then
    printf '#!/system/bin/sh\ntrap '''exit 0''' TERM INT HUP\nwhile :; do\n  /system/bin/sleep 86400 &\n  wait $!\ndone\n' > "$_tb"
    chmod 0755 "$_tb"
  fi
done
printf '%s\n' "$WANT_CODE" > "$WORK/rog-manager.versionCode"
cp -f "$APK" "$WORK/rog-manager.apk"
[ -s "$ROOT/vendor/prebuilt/ROGToastHelper.apk" ] || { echo "Missing source prebuilt ROGToastHelper.apk"; exit 1; }
cp -f "$ROOT/vendor/prebuilt/ROGToastHelper.apk" "$WORK/system/app/ROGToastHelper/ROGToastHelper.apk"
# BUILD-MANIFEST is generated from the exact final artifacts, never inherited from a base ZIP.
APK_SHA=$(sha256sum "$WORK/rog-manager.apk" | cut -d' ' -f1)
MODULE_SHA=$(sha256sum "$WORK/module.prop" | cut -d' ' -f1)
ROG_SHA=$(sha256sum "$WORK/payload/rog/service.sh" | cut -d' ' -f1)
FC_SHA=$(sha256sum "$WORK/payload/fc/backend.sh" | cut -d' ' -f1)
FC_SERVICE_SHA=$(sha256sum "$WORK/payload/fc/service.sh" | cut -d' ' -f1)
STAGE=$(sed -n 's/^STAGE_VERSION=//p' "$WORK/service.sh" | head -n1)
{
  echo "ROG MANAGER AIO BUILD MANIFEST"
  echo "APK_PACKAGE=$PKG"
  echo "APK_VERSION_NAME=$NAME"
  echo "APK_VERSION_CODE=$CODE"
  echo "APK_SHA256=$APK_SHA"
  echo "AIO_MODULE_ID=$(sed -n 's/^id=//p' "$WORK/module.prop" | head -n1)"
  echo "AIO_MODULE_VERSION=$(sed -n 's/^version=//p' "$WORK/module.prop" | head -n1)"
  echo "AIO_MODULE_VERSION_CODE=$(sed -n 's/^versionCode=//p' "$WORK/module.prop" | head -n1)"
  echo "AIO_MODULE_PROP_SHA256=$MODULE_SHA"
  echo "RUNTIME_STAGE_VERSION=$STAGE"
  echo "ROG_SERVICE_SHA256=$ROG_SHA"
  echo "FC_BACKEND_SHA256=$FC_SHA"
  echo "FC_SERVICE_SHA256=$FC_SERVICE_SHA"
  echo "GENERATED_UTC=$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
} > "$WORK/BUILD-MANIFEST.txt"
{ echo "[FILE_SHA256]"; find "$WORK" -type f ! -name BUILD-MANIFEST.txt -print | sort | while IFS= read -r _f; do (cd "$WORK" && sha256sum "${_f#"$WORK"/}"); done; } >> "$WORK/BUILD-MANIFEST.txt"
( cd "$WORK" && sh tests/stage-test.sh )
# Ensure packaged APK contains the exact same HF15-R2 backend and current integrity manifest.
APK_FC=$(unzip -p "$APK" assets/payload/fc/backend.sh | sha256sum | cut -d' ' -f1)
SRC_FC=$(sha256sum "$SRC/fc/backend.sh" | cut -d' ' -f1)
[ "$APK_FC" = "$SRC_FC" ] || { echo 'APK FC backend differs from source; rebuild APK from this source tree'; exit 1; }
APK_MANIFEST=$(unzip -p "$APK" assets/payload/fc/integrity.sha256 | sha256sum | cut -d' ' -f1)
SRC_MANIFEST=$(sha256sum "$SRC/fc/integrity.sha256" | cut -d' ' -f1)
[ "$APK_MANIFEST" = "$SRC_MANIFEST" ] || { echo 'APK FC integrity manifest differs from source; rebuild APK'; exit 1; }
APK_FC_SERVICE=$(unzip -p "$APK" assets/payload/fc/service.sh | sha256sum | cut -d' ' -f1)
SRC_FC_SERVICE=$(sha256sum "$SRC/fc/service.sh" | cut -d' ' -f1)
[ "$APK_FC_SERVICE" = "$SRC_FC_SERVICE" ] || { echo 'APK FC service differs from source; rebuild APK'; exit 1; }
APK_INSTALL_VERSION=$(unzip -p "$APK" assets/payload/install-root.sh | sed -n 's/^VERSION=//p' | head -n 1)
[ "$APK_INSTALL_VERSION" = "29" ] || { echo 'APK standalone installer payload version is not 29; rebuild APK'; exit 1; }
# Enforce byte-for-byte identity for every app payload asset, including config, toast helper setup and FC files.
while IFS= read -r _src_file; do
  _rel="${_src_file#"$SRC/"}"
  APK_HASH=$(unzip -p "$APK" "assets/payload/$_rel" | sha256sum | cut -d' ' -f1)
  SRC_HASH=$(sha256sum "$_src_file" | cut -d' ' -f1)
  [ "$APK_HASH" = "$SRC_HASH" ] || { echo "APK payload differs from source: $_rel; rebuild APK from this source tree"; exit 1; }
done < <(find "$SRC" -type f -print | sort)
[ "$(grep '^VERSION=' "$SRC/install-root.sh" | cut -d= -f2)" = "29" ] || { echo 'Standalone install-root payload version is not 29'; exit 1; }
grep -q 'PAYLOAD_VERSION = "29"' "$ROOT/app/src/main/java/com/kynos88/rogbattery/RootEngineInstaller.kt" || { echo 'Kotlin standalone payload marker is not 29'; exit 1; }
mkdir -p "$(dirname "$OUT")"
OUT="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
rm -f "$OUT"
(cd "$WORK" && zip -qr -X "$OUT" .)
unzip -tq "$OUT"
[ "$(unzip -p "$OUT" module.prop | sed -n 's/^versionCode=//p')" = "$MODULE_CODE" ]
[ "$(unzip -p "$OUT" rog-manager.versionCode | tr -d '\r\n')" = "$WANT_CODE" ]
[ "$(unzip -p "$OUT" module.prop | sed -n 's/^version=//p')" = "$MODULE_VERSION" ]
echo "AIO 8.8.1 Beta-0.5 READY: $OUT"
sha256sum "$OUT"
