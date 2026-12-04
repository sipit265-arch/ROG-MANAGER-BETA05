#!/system/bin/sh
# Kynos88 - KernelSU / Magisk installer hook for ROG Manager AIO (HOTFIX15-R2)
SKIPUNZIP=0

ui_print "*********************************************"
ui_print "  ROG Manager AIO (KernelSU) - 8.8.1 Beta-0.5      "
ui_print "*********************************************"

ARCH=$(getprop ro.product.cpu.abi)
case "$ARCH" in
  arm64-v8a*)
    ui_print "- Arsitektur terdeteksi: $ARCH"
    ;;
  *)
    abort "! Arsitektur tidak didukung ($ARCH). Modul ini khusus arm64-v8a."
    ;;
esac

ui_print "- Mengatur hak akses dan konteks SELinux..."
set_perm_recursive "$MODPATH" 0 0 0755 0644

[ -f "$MODPATH/zygisk/arm64-v8a.so" ] && set_perm "$MODPATH/zygisk/arm64-v8a.so" 0 0 0644
if [ -f "$MODPATH/system/app/ROGToastHelper/ROGToastHelper.apk" ]; then
  set_perm "$MODPATH/system/app/ROGToastHelper/ROGToastHelper.apk" 0 0 0644
  # PackageManager scans /system/app under system_file context. KernelSU bind mounts
  # otherwise expose the source inode as adb_data_file and system_server cannot stat it.
  if command -v chcon >/dev/null 2>&1; then
    chcon -R u:object_r:system_file:s0 "$MODPATH/system/app/ROGToastHelper" 2>/dev/null || true
    _ctx=$(ls -Zd "$MODPATH/system/app/ROGToastHelper" 2>/dev/null | awk '{print $1}')
    case "$_ctx" in u:object_r:system_file:s0) ui_print "- Toast Helper SELinux context: system_file";; *) ui_print "! Toast Helper context not verified ($_ctx); PM scan must be checked after boot";; esac
  else
    ui_print "! chcon unavailable; Toast Helper context must be checked after boot"
  fi
fi

for sh_file in   "$MODPATH/customize.sh"   "$MODPATH/post-fs-data.sh"   "$MODPATH/service.sh"   "$MODPATH/uninstall.sh"   "$MODPATH"/payload/fc/*.sh   "$MODPATH"/payload/rog/*.sh; do
  [ -f "$sh_file" ] && set_perm "$sh_file" 0 0 0755
done

ui_print "- Instalasi selesai. Reboot perangkat untuk mengaktifkan modul."
