#!/system/bin/sh
# Label only the bundled Toast Helper path so PackageManager can scan the systemless APK.
# No policy rules are added and no global /system/app relabel is performed.
MODDIR=${0%/*}
LOG=/data/adb/rogbattery/toast_install.log
mkdir -p /data/adb/rogbattery 2>/dev/null
log() { echo "$(date '+%m-%d %H:%M:%S' 2>/dev/null) post-fs-data: $*" >> "$LOG" 2>/dev/null; }
SRC="$MODDIR/system/app/ROGToastHelper"
MNT="/system/app/ROGToastHelper"
APK=ROGToastHelper.apk
label_one() {
  _p="$1"
  [ -e "$_p" ] || { log "not present: $_p"; return 0; }
  if command -v restorecon >/dev/null 2>&1; then
    restorecon -RF "$_p" >/dev/null 2>&1 || true
  fi
  if command -v chcon >/dev/null 2>&1; then
    chcon -R u:object_r:system_file:s0 "$_p" >/dev/null 2>&1 || true
  fi
  _ctx=$(ls -Zd "$_p" 2>/dev/null | awk '{print $1}')
  log "label path=$_p context=${_ctx:-unknown}"
  case "$_ctx" in *:system_file:*) return 0;; esac
  return 1
}
label_one "$SRC"
label_one "$SRC/$APK"
# KernelSU may expose the bind-mounted path only after module mount setup.
label_one "$MNT"
label_one "$MNT/$APK"
log "post-fs-data label attempt complete; PackageManager scan/AVC must be checked after boot"
exit 0
