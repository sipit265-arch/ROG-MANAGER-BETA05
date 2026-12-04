#!/bin/sh
# Patch17 adaptive FCC regression tests. Fake sysfs only; NOT a device test.
set -eu
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
export FAKE="$W/fake"
P="$FAKE/sys/class/power_supply"; Q="$FAKE/sys/class/qcom-battery"; D="$FAKE/data/rogbattery/fc"
mkdir -p "$P/battery" "$P/main" "$P/usb" "$Q" "$D"
sed 's#/sys/class/power_supply#$FAKE/sys/class/power_supply#g; s#/sys/class/qcom-battery#$FAKE/sys/class/qcom-battery#g; s#/data/adb/rogbattery/fc#$FAKE/data/rogbattery/fc#g' "$ROOT/app/src/main/assets/payload/fc/backend.sh" > "$W/backend.sh"
sh -n "$W/backend.sh"
echo 8000000 > "$P/battery/constant_charge_current_max"
echo 9000000 > "$P/main/constant_charge_current_max"
echo 1 > "$P/battery/battery_charging_enabled"; echo 0 > "$P/battery/input_suspend"
echo 0 > "$P/battery/temp"; echo 50 > "$P/battery/capacity"
echo 0 > "$P/battery/current_now"; echo 4000000 > "$P/battery/voltage_now"; echo Charging > "$P/battery/status"
echo 1 > "$P/usb/present"; echo 1 > "$P/usb/online"
mkdir -p "$P/bms"; echo 450 > "$P/bms/temp_warm"
echo 1000000 > "$Q/restrict_cur"; echo 0 > "$Q/restrict_chg"
cd "$W"
PASS=0; FAIL=0
ok(){ if [ "$2" = "$3" ]; then echo "PASS $1"; PASS=$((PASS+1)); else echo "FAIL $1 expected=[$3] got=[$2]"; FAIL=$((FAIL+1)); fi; }
# QCOM preferred; only QCOM pair changes, no battery/main/USB mass writes.
sh backend.sh charge on:6000 >/dev/null
ok qcom_cur "$(cat "$Q/restrict_cur")" 6000000
ok qcom_vote "$(cat "$Q/restrict_chg")" 1
ok qcom_backend "$(cat "$D/cap.active")" qcom
ok battery_untouched "$(cat "$P/battery/constant_charge_current_max")" 8000000
ok main_untouched "$(cat "$P/main/constant_charge_current_max")" 9000000
ok qcom_journal "$(wc -l < "$D/qcom_cur.journal" | tr -d ' ')" 1
# Regression: Android /system/bin/sh parameter expansion with a literal pipe
# does not reliably strip the first field; field_get(cut) must report ownership.
AP_QCOM=$(sh backend.sh applied 2>/dev/null)
echo "$AP_QCOM" | grep -q 'cap_owned=1' && A=1 || A=0
ok qcom_owned_from_both_journals "$A" 1
echo "$AP_QCOM" | grep -q 'cur_state=APPLIED' && A=APPLIED || A=BAD
ok qcom_verified_state "$A" APPLIED
echo "$AP_QCOM" | grep -q 'applied_mA=6000' && A=6000 || A=BAD
ok qcom_applied_readback "$A" 6000
# UI exposes 1A; backend must accept the same requested-current range.
sh backend.sh charge on:1000 >/dev/null
ok requested_current_1a_accepted "$(cat "$Q/restrict_cur")" 1000000
sh backend.sh charge off >/dev/null

# Smart FC is retired (backend returns UNSUPPORTED); the command must be refused and must not touch QCOM.
BEFORE_CUR=$(cat "$Q/restrict_cur")
SR=$(sh backend.sh smart on 2>/dev/null || true)
ok smart_retired "$(printf '%s' "$SR" | grep -c 'UNSUPPORTED')" 1
ok smart_no_write "$(cat "$Q/restrict_cur")" "$BEFORE_CUR"
# QCOM path through the supported charge command (valid range 1000-6000 mA): 4000 mA target, then off restores the original value.
sh backend.sh charge on:4000 >/dev/null
ok qcom_target_cur "$(cat "$Q/restrict_cur")" 4000000
ok qcom_target_vote "$(cat "$Q/restrict_chg")" 1
sh backend.sh charge off >/dev/null
# Restore goes to the exact live value captured before ROG first wrote the node.
ok qcom_restore_cur "$(cat "$Q/restrict_cur")" 1000000
ok qcom_restore_vote "$(cat "$Q/restrict_chg")" 0
ok journal_removed "$([ ! -s "$D/qcom_cur.journal" ] && echo yes || echo no)" yes
# Fallback: QCOM pair absent -> exactly one battery FCC node; no USB ICL writes.
rm -rf "$Q"; sh backend.sh charge on:3000 >/dev/null
ok fallback_active "$(cat "$D/cap.active")" "$P/battery/constant_charge_current_max"
ok fallback_target "$(cat "$P/battery/constant_charge_current_max")" 3000000
ok usb_icl_untouched "$(cat "$P/usb/current_max" 2>/dev/null || echo absent)" absent
sh backend.sh charge def >/dev/null
# Restore goes to the exact live value captured before ROG first wrote the node.
ok fallback_restore "$(cat "$P/battery/constant_charge_current_max")" 8000000
# PREEXISTING must not be claimed as owned, but report actual readback.
echo 4000000 > "$P/battery/constant_charge_current_max"
sh backend.sh charge on:4000 >/dev/null
AP=$(sh backend.sh applied 2>/dev/null)
echo "$AP" | grep -q 'cur_state=PREEXISTING' && A=PREEXISTING || A=BAD
ok preexisting_state "$A" PREEXISTING
echo "$AP" | grep -q 'applied_mA=4000' && A=4000 || A=BAD
ok preexisting_readback "$A" 4000
# External change is never overwritten during release.
sh backend.sh charge def >/dev/null
echo 8000000 > "$P/battery/constant_charge_current_max"
sh backend.sh charge on:3000 >/dev/null
echo 5500000 > "$P/battery/constant_charge_current_max"
sh backend.sh charge off >/dev/null
ok external_change_preserved "$(cat "$P/battery/constant_charge_current_max")" 5500000
# Restore failure retains journal and returns error; no false OK.
echo 8000000 > "$P/battery/constant_charge_current_max"
sh backend.sh charge on:3000 >/dev/null
rm -f "$P/battery/constant_charge_current_max"; mkdir "$P/battery/constant_charge_current_max"
OUT=$(sh backend.sh charge off 2>&1 || true)
echo "$OUT" | grep -q '^ERR|' && A=ERR || A=BAD
ok restore_error_report "$A" ERR
ok restore_journal_kept "$([ -s "$D/cap.journal" ] && echo yes || echo no)" yes
# Charge Limit HOLD/RELEASE still operates independently of FCC.
rm -rf "$P/battery/constant_charge_current_max"; echo 8000000 > "$P/battery/constant_charge_current_max"
sh backend.sh climit 1:80:70 >/dev/null
echo 85 > "$P/battery/capacity"; sh backend.sh tick >/dev/null
ok climit_hold "$(cat "$P/battery/battery_charging_enabled")" 0
echo 70 > "$P/battery/capacity"; sh backend.sh tick >/dev/null
ok climit_release "$(cat "$P/battery/battery_charging_enabled")" 1
# Charge Limit must not mistake Not charging under an owned HOLD for unplug.
echo 80 > "$P/battery/capacity"
echo Charging > "$P/battery/status"
echo 1 > "$P/usb/present"; echo 1 > "$P/usb/online"
sh backend.sh climit 1:80:70 >/dev/null
sh backend.sh tick >/dev/null
ok hold_owned_before_restart "$(cat "$D/hold" 2>/dev/null)" ce
# A HOLD commonly changes Android battery status to Not charging; absent USB flags are ambiguous.
echo Not\ charging > "$P/battery/status"
echo 0 > "$P/usb/present"; echo 0 > "$P/usb/online"
sh backend.sh tick >/dev/null
ok hold_preserved_not_charging "$(cat "$P/battery/battery_charging_enabled")" 0
# Daemon reapply must preserve limit reason and owned HOLD.
sh backend.sh reapply >/dev/null
ok hold_preserved_restart "$(cat "$P/battery/battery_charging_enabled")" 0
ok reason_preserved_restart "$(test -f "$D/reasons/limit" && echo yes || echo no)" yes
# A real unplug is accepted only after three consecutive Discharging ticks.
echo Discharging > "$P/battery/status"
sh backend.sh tick >/dev/null
ok hold_after_unplug_tick1 "$(cat "$P/battery/battery_charging_enabled")" 0
sh backend.sh tick >/dev/null
ok hold_after_unplug_tick2 "$(cat "$P/battery/battery_charging_enabled")" 0
sh backend.sh tick >/dev/null
ok hold_released_after_unplug "$(cat "$P/battery/battery_charging_enabled")" 1
ok reason_cleared_after_unplug "$(test -f "$D/reasons/limit" && echo yes || echo no)" no
# Corrupt numeric thresholds must fall back to safe defaults without shell arithmetic errors.
echo 'limit_stop=abc' >> "$D/config"
OUT=$(sh backend.sh tick 2>&1 || true)
echo "$OUT" | grep -q 'Illegal number' && A=bad || A=ok
ok corrupt_limit_config_no_arithmetic_error "$A" ok

# Custom thermal FCC control is retired (backend returns UNSUPPORTED); hardware/kernel protection stays in charge.
BEFORE_TH=$(cat "$P/battery/constant_charge_current_max")
TH=$(sh backend.sh thermal 0:40:2000 2>/dev/null || true)
ok thermal_retired "$(printf '%s' "$TH" | grep -c 'UNSUPPORTED')" 1
ok thermal_no_write "$(cat "$P/battery/constant_charge_current_max")" "$BEFORE_TH"

# One-time migration must force legacy cur_on=1 OFF before applying any saved preset.
sed -i '/^cur_on=/d; /^limit=/d; /^fc_policy_version=/d; /^limit_on=/d' "$D/config"
{
    echo 'cur_on=1'
    echo 'limit=3000'
    echo 'limit_on=0'
    echo 'thermal_on=1'
    echo 'smart_on=1'
} >> "$D/config"
BEFORE_MIGRATION=$(cat "$P/battery/constant_charge_current_max")
sh backend.sh reapply >/dev/null
ok legacy_policy_forced_off "$(grep -m1 '^cur_on=' "$D/config" | cut -d= -f2)" 0
ok policy_version_migrated "$(grep -m1 '^fc_policy_version=' "$D/config" | cut -d= -f2)" 2
ok legacy_preset_not_applied "$(cat "$P/battery/constant_charge_current_max")" "$BEFORE_MIGRATION"
sh backend.sh charge on:1000 >/dev/null
ok independent_thermal_flag_preserved "$(grep -m1 '^thermal_on=' "$D/config" | cut -d= -f2)" 1
ok independent_smart_flag_preserved "$(grep -m1 '^smart_on=' "$D/config" | cut -d= -f2)" 1
sh backend.sh charge off >/dev/null
printf '\nRESULT PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
