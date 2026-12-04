#!/system/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MAIN="$ROOT/app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"
LOC="$ROOT/app/src/main/java/com/kynos88/rogbattery/UiLocalization.kt"
FC="$ROOT/app/src/main/assets/payload/fc/backend.sh"
fail=0
check() { grep -Fq "$2" "$1" && echo "PASS $3" || { echo "FAIL $3"; fail=$((fail+1)); }; }
check "$MAIN" 'Show battery percentage in notification' 'notification phrase is English'
check "$MAIN" 'Reset statistics when plugged in' 'plugged-in phrase is English'
check "$MAIN" 'REQUESTED CURRENT' 'requested current label is present'
check "$LOC" 'private val exact = mapOf(' 'legacy backend localization map is present'
for v in 1000 2000 3000 4000 5000 6000; do check "$FC" "$v" "backend target $v mA"; done
check "$FC" 'Requested current set to ${MA} mA and read back successfully' 'backend success response is English'
check "$FC" 'Charge Limit enabled: stop at $CST%, resume at $CRS%.' 'charge limit response is English'
check "$FC" 'Charge Limit disabled.' 'charge limit off response is English'
check "$FC" 'Node restoration is incomplete' 'restore error response is English'
check "$MAIN" 'Requested current set to (\\d+) mA and read back successfully' 'app parser matches English backend response'
if [ "$fail" -ne 0 ]; then echo "RESULT FAIL=$fail"; exit 1; fi
echo 'RESULT PASS=15 FAIL=0'
