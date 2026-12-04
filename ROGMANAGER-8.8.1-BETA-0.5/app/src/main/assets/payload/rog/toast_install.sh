#!/system/bin/sh

# Resolve standard applets through the module-local BusyBox/Toybox symlink path.
_ROG_SCRIPT_DIR=${0%/*}
[ "$_ROG_SCRIPT_DIR" = "$0" ] && _ROG_SCRIPT_DIR=.
. "$_ROG_SCRIPT_DIR/util.sh"
# Kynos88 - systemless Toast Helper setup; do not install a /data/app duplicate.
MODDIR="$(dirname "$0")"
. "$MODDIR/game_lib.sh"
game_ensure_data
PKG="com.kynos88.rogtoast"
# FIX22: log di lokasi tetap agar selalu bisa dibaca, tidak bergantung pada lokasi skrip pemanggil.
LOG="/data/adb/rogbattery/toast_install.log"
log() { mkdir -p "$DATA" 2>/dev/null; echo "$(date '+%m-%d %H:%M:%S' 2>/dev/null) $*" >> "$LOG" 2>/dev/null; }
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 1; done
log "START toast_install (pid $$, boot_completed=1)"
sleep 3
MODROOT="${ROG_MODROOT:-/data/adb/modules/rog_manager_aio}"
BUNDLED="$MODROOT/system/app/ROGToastHelper/ROGToastHelper.apk"
if [ ! -f "$BUNDLED" ]; then log "ERROR: bundled system APK missing: $BUNDLED"; exit 1; fi
# Never uninstall a user-installed/update copy automatically. A data-app may be a
# deliberate update or a recovery copy; replacing it requires an explicit migration.
APKPATH="$(pm path "$PKG" 2>/dev/null | head -n 1 | sed 's/^package://')"
case "$APKPATH" in
  /data/app/*)
    log "Existing data-app/update copy detected; preserving it: $APKPATH"
    log "Bundled systemless helper will not be force-migrated over a different signer/version"
    exit 0
    ;;
esac
if [ -z "$APKPATH" ]; then
  log "ERROR: PackageManager cannot see bundled Toast Helper. Verify module mount and reboot."
  exit 1
fi
# Keep the package and ToastReceiver enabled. Resolve the actual launcher component(s)
# from PackageManager instead of assuming the class is exactly .MainActivity.
pm enable "$PKG" >/dev/null 2>&1
LAUNCHERS="$(cmd package query-activities --components --user 0 \
  -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$PKG" 2>/dev/null \
  | grep -Eo "$PKG/[A-Za-z0-9_.$]+" | sort -u)"
if [ -z "$LAUNCHERS" ]; then
  # Older Android package-manager shells may not expose query-activities. Try the
  # known legacy activity only after confirming it is declared by this package.
  if dumpsys package "$PKG" 2>/dev/null | grep -Fq "$PKG.MainActivity"; then
    LAUNCHERS="$PKG/$PKG.MainActivity"
  fi
fi
HIDDEN=0
if [ -n "$LAUNCHERS" ]; then
  for COMPONENT in $LAUNCHERS; do
    OUT="$(pm disable-user --user 0 "$COMPONENT" 2>&1)"
    log "Launcher component disable: $COMPONENT => ${OUT:-no output}"
    STATE="$(cmd package get-component-enabled-setting --user 0 "$COMPONENT" 2>/dev/null | tr -d '\r')"
    case "$STATE" in 2|disabled|DISABLED) HIDDEN=$((HIDDEN + 1)); log "Verified launcher hidden: $COMPONENT state=$STATE";;
      *) log "WARNING: launcher hide not verified: $COMPONENT state=${STATE:-unknown}";; esac
  done
else
  log "WARNING: no MAIN/LAUNCHER component resolved for $PKG; package left enabled"
fi
# Explicitly confirm the package itself and toast receiver were not disabled.
PKG_STATE="$(cmd package get-package-enabled-setting --user 0 "$PKG" 2>/dev/null | tr -d '\r')"
log "Toast package enabled-state=$PKG_STATE; launcher_components_hidden=$HIDDEN"
# FIX21: izin overlay wajib aktif. Coba ulang sampai terverifikasi (saat boot PM kadang belum siap).
grant_overlay() {
    i=0
    while [ "$i" -lt 10 ]; do
        appops set "$PKG" SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1
        if appops get "$PKG" SYSTEM_ALERT_WINDOW 2>/dev/null | grep -q 'allow'; then
            log "Overlay SYSTEM_ALERT_WINDOW allow terverifikasi (percobaan $((i + 1)))"
            return 0
        fi
        i=$((i + 1)); sleep 2
    done
    log "ERROR: overlay permission was not verified after 10 attempts"
    return 1
}
grant_overlay
log "Toast Helper active from systemless module APK: $APKPATH; package remains enabled"
exit 0
