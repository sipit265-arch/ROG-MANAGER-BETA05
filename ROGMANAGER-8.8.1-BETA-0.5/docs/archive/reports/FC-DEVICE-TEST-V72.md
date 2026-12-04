> **Catatan versi:** Dokumen ini merupakan laporan historis DEV7.2. Untuk implementasi dan pengujian Fast Charging terkini, gunakan `PATCH17-DEV22-FC-FIX-ID.md` dan `tests/fc/run-patch17-smoke.sh`.

# Prosedur uji perangkat — ROG MANAGER DEV7.2 Fast Charging (POCO X3 Pro vayu)

Sebelum mulai: **jangan pasang APK dari sesi ini tanpa build sukses.** Lakukan bagian A dulu.
Semua perintah di Termux. Catat setiap langkah pada tabel di bagian F.
Setiap uji hanya menyentuh jalur yang sudah dikenal aman. Tidak ada uji yang mematikan proteksi suhu atau mengubah SELinux.

## A. Build dan pasang (Termux)

Simpan APK lama dulu agar bisa rollback (build-termux.sh menimpa `rog-manager-dev7.apk`):
```
cp /sdcard/Download/rog-manager-dev7.apk /sdcard/Download/rog-manager-dev7-v71-backup.apk
```
Ekstrak dan build (ZIP harus ada di `/sdcard/Download/`):
```
mkdir -p ~/rogbuild && cd ~/rogbuild && unzip -o /sdcard/Download/ROGMANAGER-039-DEV7-FC2-V72.zip
cd ROGMANAGER-039-DEV7-FC2
bash build-termux.sh
```
Jika build gagal, berhenti. Kirim log build. Jangan pasang.

Sebelum update, matikan fitur FC di versi lama agar jurnal node dipulihkan:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge def'
su -c 'sh /data/adb/rogbattery/fc/backend.sh climit 0:80:70'
su -c 'sh /data/adb/rogbattery/fc/backend.sh thermal 0:40:2000'
su -c 'ls -l /data/adb/rogbattery/fc/*.journal 2>&1'
```
Jurnal yang diharapkan kosong atau tidak ada.

Pasang dan terapkan payload baru:
```
su -c 'pm install -r /sdcard/Download/rog-manager-dev7.apk'
```
Buka aplikasi, biarkan pemasangan Root Engine berjalan. Lalu reboot.

Verifikasi pemasangan:
```
su -c 'cat /data/data/com.kynos88.rogbattery/files/standalone-payload/.payload-version'
su -c 'grep -c coord_tick /data/adb/rogbattery/fc/backend.sh'
```
Yang diharapkan: `7` dan angka lebih dari 0.

## B. Baca-saja sebelum uji (aman kapan saja)
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied'
su -c 'sh /data/adb/rogbattery/fc/backend.sh audit'
su -c 'cat /data/adb/rogbattery/fc/reasons/* 2>/dev/null; ls /data/adb/rogbattery/fc/reasons 2>/dev/null'
su -c 'tail -40 /data/adb/rogbattery/fc/fastcharge.log'
```
Catat: `cur_state`, `climit_state`, `thermal_state`, `thermal_cap_state`, `smart_state`, `hold_reasons`, `tick_age` (harus kecil, di bawah 10 detik saat mengisi), `daemon=1`.

## C. Uji Boost dan preset (plafon)
Kondisi awal: charger terpasang, batas arus mati (`charge def`). Hasil yang diharapkan di POCO X3 Pro: **UNSUPPORTED**, karena node `battery/constant_charge_current_max` ditolak SELinux menurut catatan perangkat. Itu hasil yang valid, bukan kegagalan uji.

Boost:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge on:6000'
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied'
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge def'
```
Preset (ulangi untuk 1000, 2000, 3000, 3500, 4000, 4500, 5000, 6000):
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge on:3000'
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'cur_state\|applied_mA\|cap_denied'
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge def'
```
Jika `cur_state=UNSUPPORTED` untuk semua preset, catat dan lanjut. Jangan mengklaim berhasil.

Jika suatu saat node ternyata writable, status yang sah hanya `APPLIED` (readback cocok). `PREEXISTING` berarti nilai sudah sama dan bukan hasil ROG.

## D. Uji Smart Fast Charging
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh smart on'
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'smart_state\|cur_state\|applied_mA'
su -c 'sh /data/adb/rogbattery/fc/backend.sh smart off'
```
Yang diharapkan: `smart_state` mengikuti `cur_state`. Jika UNSUPPORTED, switch ON di UI tetap jujur menampilkan UNSUPPORTED.

## E. Uji Charge Limit HOLD / RELEASE (jalur yang sudah terbukti)
Tujuan: HOLD mematikan pengisian, dan release terjadi saat unplug atau saat level turun ke resume.
Kondisi: baterai di atas 51 %, charger terpasang.
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh climit 1:51:50'
sleep 15
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'climit_state\|hold\|hold_reasons\|tick_age'
su -c 'cat /data/adb/rogbattery/fc/config | grep limit'
su -c 'cat /sys/class/power_supply/battery/battery_charging_enabled'
su -c 'cat /sys/class/power_supply/battery/current_now'
```
Yang diharapkan: `climit_state=ACTIVE`, `hold_reasons=limit`, `battery_charging_enabled=0`, arus turun ke ≈0 (bukan 0 pada pembacaan awal saja).
Lalu cabut charger:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'hold\|hold_reasons'
su -c 'cat /sys/class/power_supply/battery/battery_charging_enabled'
```
Yang diharapkan: HOLD dilepas, `battery_charging_enabled=1`, `hold_reasons=` kosong.
Kembalikan:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh climit 0:80:70'
```

## F. Uji Thermal Control (jeda pengisian)
Kondisi: charger terpasang. Catat suhu sekarang: `su -c 'cat /sys/class/power_supply/battery/temp'` (dalam 0,1 °C).
Atur ambang tepat di bawah suhu sekarang, misalnya suhu 36,0 °C → batas 35 °C:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh thermal 1:35:2000'
sleep 15
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'thermal_state\|thermal_cap_state\|hold_reasons'
su -c 'cat /sys/class/power_supply/battery/battery_charging_enabled'
```
Yang diharapkan: `thermal_state=ACTIVE`, `hold_reasons=thermal`, `battery_charging_enabled=0`. `thermal_cap_state` kemungkinan UNSUPPORTED (itu benar).
Untuk melepas: tunggu suhu turun sampai 32 °C (batas − 3), atau matikan:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh thermal 0:35:2000'
su -c 'cat /sys/class/power_supply/battery/battery_charging_enabled'
```
Kembalikan ambang normal: `thermal 0:40:2000`.
**Jangan** memanaskan baterai secara sengaja untuk uji ini.

## G. Uji koordinasi (Charge Limit + Thermal bersamaan)
Atur `climit 1:51:50` dan `thermal 1:35:2000` pada kondisi suhu di atas 35 °C dan level di atas 51 %.
Yang diharapkan: `hold_reasons=limit,thermal`. Lalu matikan `climit`: HOLD tetap ada karena `thermal` masih aktif.
Catat semua hasil di tabel F.

## H. Daemon dan reboot
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh applied' | tr '|' '\n' | grep 'daemon\|tick_age'
su -c 'ps -A | grep "fc/service.sh\|service.sh" | grep -v grep'
```
Yang diharapkan: `daemon=1`, `tick_age` kecil. Hanya satu proses `service.sh` FC.
Setelah reboot, ulangi perintah yang sama. Konfigurasi harus tetap (`climit`, `thermal`, `cur_on`).

## I. Rollback
Jika ada masalah:
```
su -c 'sh /data/adb/rogbattery/fc/backend.sh charge def'
su -c 'sh /data/adb/rogbattery/fc/backend.sh climit 0:80:70'
su -c 'sh /data/adb/rogbattery/fc/backend.sh thermal 0:40:2000'
su -c 'pm install -r -d /sdcard/Download/rog-manager-dev7-v71-backup.apk'
```
Buka aplikasi, jalankan pemasangan Root Engine (payload v6 akan disalin ulang), lalu reboot.
`-d` (downgrade) hanya diizinkan untuk APK debug yang `debuggable`. Build Termux termasuk itu.
Setelah rollback, verifikasi:
```
su -c 'cat /data/data/com.kynos88.rogbattery/files/standalone-payload/.payload-version'
```
Yang diharapkan: `6`.
Bersihkan penanda alasan v7.2 (opsional, aman untuk v7.1):
```
su -c 'rm -rf /data/adb/rogbattery/fc/reasons'
```

## J. Tabel pencatatan (isi untuk setiap uji)
| ID | Fitur | Kondisi awal | Perintah | Node | Sebelum → sesudah | Readback | Arus aktual (mA/mV/W) | Suhu | Status | Alasan jika gagal |
|---|---|---|---|---|---|---|---|---|---|---|
| C1 | Boost 6000 | charge def | charge on:6000 | battery/constant_charge_current_max | | | | | PASS/FAIL/UNSUPPORTED | |
| C2–C9 | Preset 1000–6000 | | | | | | | | | |
| D1 | Smart FC | | smart on/off | | | | | | | |
| E1 | Charge Limit HOLD | level >51% | climit 1:51:50 | battery_charging_enabled | | | | | | |
| E2 | Charge Limit unplug release | HOLD | cabut | battery_charging_enabled | | | | | | |
| F1 | Thermal jeda | suhu > batas | thermal 1:35:2000 | battery_charging_enabled | | | | | | |
| G1 | Limit + Thermal | | | | | | | | | |
| H1 | Daemon hidup | | | | | | | | | |
| H2 | Persist setelah reboot | | | | | | | | | |
| I1 | Rollback | | | | | | | | | |

Status yang valid: PASS (readback cocok dan arus sesuai), FAIL (sebaliknya, dengan alasan), UNSUPPORTED (node ditolak perangkat). Dilarang mencatat PASS dari konfigurasi saja.
