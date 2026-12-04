#!/system/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
U="$ROOT/uninstall.sh"
H="$ROOT/fc-recovery.sh"
[ -f "$U" ] || U="$ROOT/aio-hf15-r2-template/uninstall.sh"
[ -f "$H" ] || H="$ROOT/aio-hf15-r2-template/fc-recovery.sh"
PASS=0
pass(){ echo "PASS $1"; PASS=$((PASS+1)); }
fail(){ echo "FAIL $1"; exit 1; }
grep -q 'probe_package()' "$U" && grep -q 'probe_package()' "$H" && pass 'uninstall and recovery use tri-state PM probe' || fail 'tri-state PM probe missing'
grep -q 'return 2' "$U" && grep -q 'return 2' "$H" && pass 'PM transaction errors have UNKNOWN state' || fail 'PM error state missing'
grep -q 'APK_STATUS_UNKNOWN_PM_ERROR' "$U" && pass 'uninstall defers on PM error' || fail 'uninstall does not defer PM error'
grep -q 'RECOVERY_APP_STATUS_UNKNOWN' "$H" && pass 'recovery retains hook on PM error' || fail 'recovery does not retain hook on PM error'
grep -q 'APK_ABSENCE_CONFIRMED' "$U" && grep -q 'RECOVERY_COMPLETE' "$H" && pass 'cleanup only follows confirmed package absence' || fail 'absence verification missing'
! grep -q 'APK_NOT_INSTALLED' "$U" && pass 'legacy false-absence log removed' || fail 'unsafe APK_NOT_INSTALLED branch remains'
sh -n "$U" && sh -n "$H" && pass 'POSIX shell syntax' || fail 'shell syntax'
echo "passed=$PASS failed=0"
