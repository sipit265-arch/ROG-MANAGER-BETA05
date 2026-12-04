#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
B="$ROOT/app/src/main/assets/payload/fc/backend.sh"
pass=0; fail=0
check(){ if eval "$2"; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; fail=$((fail+1)); fi; }
RESET=$(sed -n '/"reset_fastcharge")/,/;;/p' "$B")
check 'Fastcharging reset action exists' '[[ -n "$RESET" ]]'
check 'Fastcharging reset disables only cur_on' 'grep -q "set_conf cur_on 0" <<<"$RESET"'
check 'Fastcharging reset restores owned FCC nodes' 'grep -q "restore_stock" <<<"$RESET"'
check 'Fastcharging reset does not change Charge Limit' '! grep -Eq "limit_on|set_conf limit |reason_clear limit|REASONS.*rm" <<<"$RESET"'
check 'Fastcharging reset does not change capacity/history' '! grep -Eq "set_conf capacity|SESSION|S_SESSION" <<<"$RESET"'
check 'Fastcharging reset does not write thermal/JEITA nodes' '! grep -Eq "system_temp_level|sw_jeita|thermal_zone|thermal-engine" <<<"$RESET"'
check 'UI routes dedicated fc_reset action' 'grep -q "\"fc_reset\"" "$ROOT/app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"'
check 'UI labels reset as ROM default' 'grep -q "RESET / ROM DEFAULT" "$ROOT/app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"'
echo "BETA05 FC RESET ISOLATION: PASS=$pass FAIL=$fail"
[ "$fail" -eq 0 ]
