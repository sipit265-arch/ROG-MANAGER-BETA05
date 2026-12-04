set -u
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT INT TERM
export FAKE="$W/fake"
P=$FAKE/sys/class/power_supply; B=$P/battery; U=$P/usb; M=$P/main; QC=$FAKE/sys/class/qcom-battery
D=$FAKE/data/rogbattery/fc; RS=$D/reasons
sed 's#/sys/class/power_supply#$FAKE/sys/class/power_supply#g; s#/sys/class/qcom-battery#$FAKE/sys/class/qcom-battery#g; s#/data/adb/rogbattery/fc#$FAKE/data/rogbattery/fc#g' "$ROOT/app/src/main/assets/payload/fc/backend.sh" > "$W/backend.sh"
cp "$ROOT/tests/fc/mock.sh" "$W/mock.sh"
cd "$W"
LEG="current_max constant_charge_current constant_charge_current_max input_current_limit input_current_max hw_current_max pd_current_max ctm_current_max sdp_current_max restrict_cur main_current_max usb_current_max fc_current_limit fast_charge_current_limit vbus_current_max screen_on_current_limit"
PASS=0; FAIL=0
ok(){ if eval "$2"; then echo "  PASS  $1"; PASS=$((PASS+1)); else echo "  FAIL  $1  [$2]"; FAIL=$((FAIL+1)); fi; }
b(){ sh backend.sh "$@" 2>/dev/null; }
tk(){ sleep 1; b tick; }
setup(){
  rm -rf $FAKE; mkdir -p $B $U $M $D $QC $P/bms
  echo 8000000 > $B/constant_charge_current_max; echo 1 > $B/battery_charging_enabled; echo 0 > $B/input_suspend
  echo 1234000 > $M/constant_charge_current_max; echo 1 > $U/present; echo 1 > $U/online
  echo 350 > $B/temp; echo 50 > $B/capacity; echo 100 > $B/cycle_count; echo 3500000 > $B/voltage_now
  echo 450 > $P/bms/temp_warm; echo Charging > $B/status; echo 3000000 > $B/current_now
  for n in $LEG; do [ -e $B/$n ] || echo 8000000 > $B/$n; [ -e $U/$n ] || echo 8000000 > $U/$n; [ -e $M/$n ] || echo 8000000 > $M/$n; done
  echo 0 > $QC/restrict_chg; echo 1000000 > $QC/restrict_cur; echo 50 > $QC/parallel_pct
}
reasons(){ ls $RS 2>/dev/null | tr '\n' ',' ; }
mock_on(){ sh mock.sh & MOCKPID=$!; sleep 1; }
mock_off(){ kill $MOCKPID 2>/dev/null; wait $MOCKPID 2>/dev/null; true; }

setup; mock_on
echo "== S1 Charge Limit HOLD / RELEASE (limit saja)"
b climit 1:80:70 >/dev/null; b tick >/dev/null
echo 85 > $B/capacity; tk >/dev/null; tk >/dev/null
ok "HOLD saat 85% (ce=0)" '[ "$(cat $B/battery_charging_enabled)" = "0" ]'
ok "alasan limit tercatat" '[ -f $RS/limit ]'
echo 72 > $B/capacity; tk >/dev/null
ok "tetap HOLD di 72% (belum resume)" '[ "$(cat $B/battery_charging_enabled)" = "0" ]'
echo 70 > $B/capacity; tk >/dev/null; tk >/dev/null
ok "RELEASE di 70% (ce=1)" '[ "$(cat $B/battery_charging_enabled)" = "1" ]'
ok "alasan limit hilang setelah release" '[ ! -f $RS/limit ]'
ok "Charge Limit HOLD tidak mengubah plafon main" '[ "$(cat $M/constant_charge_current_max)" = "1234000" ]'

echo "== S2 Charge Limit + Thermal bersamaan (koordinasi)"
b thermal 1:40:2000 >/dev/null
echo 85 > $B/capacity; echo 420 > $B/temp; tk >/dev/null; tk >/dev/null
ok "HOLD dengan dua alasan" '[ -f $RS/limit ] && [ -f $RS/thermal ] && [ "$(cat $B/battery_charging_enabled)" = "0" ]'
echo 70 > $B/capacity; tk >/dev/null; tk >/dev/null
ok "limit RELEASE tidak membatalkan thermal (ce tetap 0)" '[ "$(cat $B/battery_charging_enabled)" = "0" ] && [ -f $RS/thermal ] && [ ! -f $RS/limit ]'
echo 370 > $B/temp; tk >/dev/null; tk >/dev/null
ok "thermal selesai di 37C (<= 40-3) lalu release (ce=1)" '[ "$(cat $B/battery_charging_enabled)" = "1" ] && [ -z "$(reasons)" ]'

echo "== S3 Thermal histeresis (tidak ON/OFF berulang)"
echo 395 > $B/temp; tk >/dev/null; ok "39.5C belum aktif (<40)" '[ ! -f $RS/thermal ]'
echo 400 > $B/temp; tk >/dev/null; ok "40.0C aktif" '[ -f $RS/thermal ]'
echo 385 > $B/temp; tk >/dev/null; ok "38.5C masih aktif (histeresis)" '[ -f $RS/thermal ]'
echo 370 > $B/temp; tk >/dev/null; ok "37.0C lepas" '[ ! -f $RS/thermal ]'

echo "== S4 Unplug saat HOLD"
echo 85 > $B/capacity; echo 420 > $B/temp; tk >/dev/null; tk >/dev/null
ok "HOLD sebelum unplug" '[ "$(cat $B/battery_charging_enabled)" = "0" ]'
echo 0 > $U/present; echo 0 > $U/online; tk >/dev/null; tk >/dev/null
ok "unplug: HOLD dilepas, limit dihapus, thermal tetap" '[ "$(cat $B/battery_charging_enabled)" = "1" ] && [ ! -f $RS/limit ] && [ -f $RS/thermal ]'
echo 1 > $U/present; echo 1 > $U/online; sleep 1.5; tk >/dev/null; tk >/dev/null
ok "replug saat suhu masih panas: jeda thermal diterapkan lagi" '[ "$(cat $B/battery_charging_enabled)" = "0" ]'
echo 370 > $B/temp; echo 50 > $B/capacity; tk >/dev/null; tk >/dev/null; b thermal 0:40:2000 >/dev/null; tk >/dev/null
ok "matikan thermal & suhu normal: release" '[ "$(cat $B/battery_charging_enabled)" = "1" ] && [ -z "$(reasons)" ]'

echo "== S5 Pengaman suhu keras (tidak bisa dimatikan)"
b thermal 0:40:2000 >/dev/null
echo 460 > $B/temp; tk >/dev/null; tk >/dev/null
ok "hard pause di 46C" '[ -f $RS/hard ] && [ "$(cat $B/battery_charging_enabled)" = "0" ]'
echo 400 > $B/temp; tk >/dev/null; tk >/dev/null
ok "hard lepas di 40C (<= 42C)" '[ ! -f $RS/hard ]'
echo 370 > $B/temp; tk >/dev/null; tk >/dev/null
ok "release penuh" '[ "$(cat $B/battery_charging_enabled)" = "1" ]'

echo "== S6 Boost, 8 preset, Smart FC, charge def (jalur v1.52 multi-node)"
b charge def >/dev/null
for v in 1000 2000 3000 3500 4000 4500 5000 6000; do
  r=$(b charge on:$v); got=$(cat $B/constant_charge_current_max)
  ok "preset $v: battery/constant_charge_current_max=$((v*1000)) readback" '[ "$got" = "$((v*1000))" ]'
  ok "preset $v: restrict_chg=0 & restrict_cur=$((v*1000))" '[ "$(cat $QC/restrict_chg)" = "0" ] && [ "$(cat $QC/restrict_cur)" = "'$((v*1000))'" ]'
done
b charge def >/dev/null; ok "charge def: plafon kernel 8000000 dipulihkan" '[ "$(cat $B/constant_charge_current_max)" = "8000000" ]'
ok "charge def: restrict_chg kembali nilai awal 0 (device)" '[ "$(cat $QC/restrict_chg)" = "0" ]'
b smart on >/dev/null; ok "Smart FC ON: plafon 4500000" '[ "$(cat $B/constant_charge_current_max)" = "4500000" ]'
st=$(b applied | tr '|' '\n' | grep '^smart_state='); ok "smart_state=APPLIED (readback)" '[ "$st" = "smart_state=APPLIED" ]'
b smart off >/dev/null; ok "Smart FC OFF: plafon kernel dipulihkan" '[ "$(cat $B/constant_charge_current_max)" = "8000000" ]'
b smart on >/dev/null; b charge on:6000 >/dev/null
ok "charge manual mematikan Smart FC" '[ "$(grep ^smart_on= $D/config | cut -d= -f2)" = "0" ]'
b charge def >/dev/null
ok "main kembali ke nilai awal 1234000 setelah charge def (dipulihkan lewat jurnal)" '[ "$(cat $M/constant_charge_current_max)" = "1234000" ]'

echo "== S7a Penolakan total: semua node plafon ditolak -> ERR, bukan APPLIED"
mkdir -p $D; printf '#!/bin/sh\nsleep 900\n' > $D/service.sh; sh $D/service.sh & DP=$!; sleep 0.5
ST_=$(sed 's/.*) //' /proc/$DP/stat | cut -d' ' -f20); echo "$DP $ST_" > $D/daemon.pid
for base in $B $U $M; do for n in $LEG; do rm -f $base/$n; mkdir -p $base/$n; done; done
rm -f $QC/restrict_cur $QC/restrict_chg $QC/restrict_chg; mkdir -p $QC/restrict_cur $QC/restrict_chg $QC/restrict_chg
out=$(b charge on:4000); ok "semua node ditolak -> ERR (bukan OK)" 'echo "$out" | grep -q "^ERR|"'
ap=$(b applied); ok "cur_state tidak APPLIED" '! echo "$ap" | grep -q "cur_state=APPLIED"'
ok "not found cap.active (not found klaim plafon)" '[ ! -f $D/cap.active ]'
for base in $B $U $M; do for n in $LEG; do rmdir $base/$n 2>/dev/null; rm -rf $base/$n; echo 8000000 > $base/$n; done; done
rm -rf $QC/restrict_cur $QC/restrict_chg $QC/restrict_chg
echo 0 > $QC/restrict_chg; echo 1000000 > $QC/restrict_cur; echo 50 > $QC/parallel_pct
rm -f $D/cap_denylist $D/cap_denied; b charge def >/dev/null

echo "== S7b Penolakan parsial: satu node ditolak, node lain tetap OK (tanpa klaim total)"
rm -f $B/current_max; mkdir -p $B/current_max
out=$(b charge on:4000)
ok "plafon parsial: hasil OK (node lain berhasil)" 'echo "$out" | grep -q "^OK|"'
ok "node yang ditolak masuk denylist" 'grep -qx "$B/current_max" $D/cap_denylist'
ok "node lain tetap 4000000 (readback)" '[ "$(cat $B/constant_charge_current_max)" = "4000000" ]'
ok "nodes_ok > 0 dan nodes_total > nodes_ok" 'st=$(b applied); no=$(echo "$st" | tr "|" "\n" | grep "^nodes_ok=" | cut -d= -f2); nt=$(echo "$st" | tr "|" "\n" | grep "^nodes_total=" | cut -d= -f2); [ "$no" -gt 0 ] && [ "$nt" -gt "$no" ]'
rm -rf $B/current_max; echo 8000000 > $B/current_max; rm -f $D/cap_denylist; b charge def >/dev/null

echo "== S7d Readback kalah balapan (pihak lain menimpa): tidak masuk denylist, sukses setelah pihak lain berhenti"
rm -f $D/cap_denylist $D/cap_denied; b charge def >/dev/null
( while true; do for n in $LEG; do [ -f $B/$n ] && echo 7000000 > $B/$n; done; sleep 0.01; done ) & CPID=$!
out=$(b charge on:4000)
kill $CPID 2>/dev/null; wait $CPID 2>/dev/null
ok "node yang kalah balapan TIDAK masuk denylist (readback bukan penolakan permanen)" '! grep -qx "$B/constant_charge_current_max" $D/cap_denylist 2>/dev/null'
ok "node yang kalah balapan TIDAK masuk denylist (current_max)" '! grep -qx "$B/current_max" $D/cap_denylist 2>/dev/null'
b charge def >/dev/null; rm -f $D/cap_denylist $D/cap_denied
out=$(b charge on:4000)
ok "setelah pihak lain berhenti, aksi berikutnya OK" 'echo "$out" | grep -q "^OK|"'
ok "constant_charge_current_max = 4000000 setelah aksi berikutnya" '[ "$(cat $B/constant_charge_current_max)" = "4000000" ]'
b charge def >/dev/null
# Nilai 7000000 berasal dari pihak lain (mock balapan), bukan nilai pabrik: kembalikan ke nilai pabrik untuk uji berikutnya
for n in $LEG; do [ -f $B/$n ] && echo 8000000 > $B/$n; done

echo "== S7e Mode node 0444 dibuka ke 0644 (dijurnal), dipulihkan ke 0444 saat charge def"
b charge def >/dev/null; rm -f $D/mode.journal
chmod 444 $U/hw_current_max $B/constant_charge_current_max
out=$(b charge on:4000)
ok "mode usb/hw_current_max dibuka 644" '[ "$(stat -c %a $U/hw_current_max)" = "644" ]'
ok "mode battery/constant_charge_current_max dibuka 644" '[ "$(stat -c %a $B/constant_charge_current_max)" = "644" ]'
ok "jurnal mode mencatat mode asli 444" 'grep -q "hw_current_max|444" $D/mode.journal'
ok "charge on:4000 tetap OK dengan mode terbuka" 'echo "$out" | grep -q "^OK|"'
b charge def >/dev/null
ok "mode usb/hw_current_max dipulihkan ke 444" '[ "$(stat -c %a $U/hw_current_max)" = "444" ]'
ok "jurnal mode dihapus setelah pemulihan" '[ ! -s $D/mode.journal ]'

echo "== S7c HOLD ditolak -> UNSUPPORTED (bukan ACTIVE), tanpa HOLD palsu"
b climit 1:80:70 >/dev/null
rm -f $B/battery_charging_enabled; mkdir -p $B/battery_charging_enabled; rm -f $B/input_suspend; mkdir -p $B/input_suspend
echo 85 > $B/capacity; echo 0 > $B/temp; tk >/dev/null; tk >/dev/null
ap=$(b applied); ok "climit_state=UNSUPPORTED" 'echo "$ap" | grep -q "climit_state=UNSUPPORTED"'
ok "not found hold file (not found HOLD palsu)" '[ ! -f $D/hold ]'
rm -rf $B/battery_charging_enabled $B/input_suspend; echo 1 > $B/battery_charging_enabled; echo 0 > $B/input_suspend
rm -f $D/hold_denied $D/holdfail

echo "== S8 Reboot: alasan lama dibersihkan, konfigurasi tetap"
echo 85 > $B/capacity; tk >/dev/null; tk >/dev/null
b climit 1:80:70 >/dev/null
b reapply >/dev/null
ok "setelah reapply: alasan limit hanya bila kapasitas >= stop" '[ -f $RS/limit ] || [ -z "$(reasons)" ]'
ok "konfigurasi tersimpan (limit_on=1 stop=80)" 'grep -q "^limit_on=1" $D/config && grep -q "^limit_stop=80" $D/config'

echo "== S9 Hold input_suspend dari versi lama (jurnal v1.52)"
echo 1 > $B/input_suspend; echo "is" > $D/hold; echo "$B/input_suspend|0|1" > $D/hold.journal
tk >/dev/null
ok "alasan limit masih aktif: HOLD 'is' tetap dipegang (tidak dilepas)" '[ "$(cat $D/hold 2>/dev/null)" = "is" ] && [ "$(cat $B/input_suspend)" = "1" ]'
echo 50 > $B/capacity; tk >/dev/null; tk >/dev/null
ok "alasan hilang: input_suspend kembali nilai awal 0 lewat jurnal" '[ "$(cat $B/input_suspend)" = "0" ]'
ok "alasan hilang: file hold dihapus & jurnal kosong" '[ ! -f $D/hold ] && [ ! -s $D/hold.journal ]'
echo 1 > $B/battery_charging_enabled

echo "== S10 Tick & daemon (stempel waktu)"
b tick >/dev/null; st=$(b applied); ok "tick_age tersedia" 'echo "$st" | grep -q "tick_age="'
ok "daemon=1 hanya karena PID+starttime+cmdline valid" 'echo "$st" | grep -q "daemon=1"'
ok "hold_reasons tampil di status" 'echo "$st" | grep -q "hold_reasons="'
ok "effect_state tampil di status" 'echo "$st" | grep -q "effect_state="'

echo "== S11 Pemilikan node: nilai awal, readback, restore, tidak menimpa pihak lain"
b charge def >/dev/null; b charge on:4000 >/dev/null
ok "restrict_chg=0, restrict_chg=0 (v1.52)" '[ "$(cat $QC/restrict_chg)" = "0" ] && [ "$(cat $QC/restrict_chg)" = "0" ]'
ok "restrict_cur=4000000 (v1.52)" '[ "$(cat $QC/restrict_cur)" = "4000000" ]'
ok "usb/usb_current_max=4000000 (v1.52)" '[ "$(cat $U/usb_current_max)" = "4000000" ]'
ok "jurnal memuat restrict_cur dengan nilai awal 1000000" 'grep -q "^$QC/restrict_cur|1000000|4000000$" $D/cap.journal'
echo 7777000 > $U/usb_current_max
b charge def >/dev/null
ok "restrict_chg kembali nilai awal 0 (device)" '[ "$(cat $QC/restrict_chg)" = "0" ]'
ok "restrict_cur kembali nilai awal 1000000 (batas 1A asli perangkat)" '[ "$(cat $QC/restrict_cur)" = "1000000" ]'
ok "battery/constant_charge_current_max kembali 8000000" '[ "$(cat $B/constant_charge_current_max)" = "8000000" ]'
ok "usb_current_max yang was changed externally (7777000) tidak ditimpa" '[ "$(cat $U/usb_current_max)" = "7777000" ]'
ok "jurnal kosong setelah restore penuh (not found sisa kepemilikan)" '[ ! -s $D/cap.journal ] || ! grep -q "$B/constant_charge_current_max" $D/cap.journal'

echo "== S12 Export log & catatan klik"
b charge on:2000 >/dev/null
out=$(FC_EXPORT_DIR=$FAKE/exp sh backend.sh export 2>/dev/null)
ok "export mengembalikan OK|path" 'echo "$out" | grep -q "^OK|"'
f=$(ls $FAKE/exp/rog-fc-export-*.txt 2>/dev/null | head -1)
ok "file export ada" '[ -n "$f" ] && [ -s "$f" ]'
ok "file export berisi APPLIED, CONFIG, JOURNAL, NODES, SYSFS, LOG" 'grep -q "== APPLIED" "$f" && grep -q "== CONFIG" "$f" && grep -q "== JOURNAL cap" "$f" && grep -q "== NODES" "$f" && grep -q "== SYSFS" "$f" && grep -q "== LOG" "$f"'
ok "export berisi LOGCAT (filter & semua) dan DMESG" 'grep -q "== LOGCAT APLIKASI" "$f" && grep -q "== LOGCAT (1500" "$f" && grep -q "== DMESG" "$f"'
ok "log mencatat klik: CMD charge on:2000" 'grep -q "CMD charge on:2000" "$FAKE/data/rogbattery/fc/fastcharge.log"'
ok "klik tick/applied tidak masuk log" '! grep -q "CMD tick\|CMD applied" "$FAKE/data/rogbattery/fc/fastcharge.log"'
b charge def >/dev/null

kill $DP 2>/dev/null; mock_off
echo; echo "HASIL: PASS=$PASS FAIL=$FAIL"
