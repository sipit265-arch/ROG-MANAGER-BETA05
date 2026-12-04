> **Catatan versi:** Dokumen ini merupakan laporan historis DEV7.2. Untuk implementasi dan pengujian Fast Charging terkini, gunakan `PATCH17-DEV22-FC-FIX-ID.md` dan `tests/fc/run-patch17-smoke.sh`.

# Migrasi Fast Charging v1.52 → ROG MANAGER DEV7.2 (versionCode 20)

## 0. Status jujur (baca dulu)
| Item | Status |
|---|---|
| Source diubah dan diperiksa | ya |
| Shell syntax check (backend, service, installer) | **LULUS** |
| Uji logika backend (44 skenario, sysfs palsu + mock charger) | **LULUS 44/44** — hanya logika, **bukan bukti perangkat** |
| Parse check Kotlin (kompiler lokal) | tidak ada error sintaks; error tersisa hanya tipe Android yang tidak ada di sandbox |
| Kotlin compile penuh | **TIDAK DILAKUKAN** — tidak ada Android SDK / android.jar di sandbox |
| Gradle build & APK debug | **TIDAK DIBANGUN** — tidak bisa mengakses Google Maven / dl.google.com |
| Uji perangkat POCO X3 Pro | **TIDAK DILAKUKAN** — sesi tidak tertaut ke perangkat |
| FC-AUDIT.md | **tidak ada di lampiran**; hanya FC-AUDIT-REPORT.md (buatan saya sebelumnya) |

**Karena itu:** jangan pasang APK dari sesi ini. Bangun dulu di Termux (`build-termux.sh`). Setelah build berhasil, lakukan uji perangkat di `FC-DEVICE-TEST-V72.md`. Semua status fitur di perangkat masih **NOT VERIFIED**.

## 1. Pemetaan fitur modul v1.52 → ROG MANAGER DEV7.2

| Fitur asli | Perilaku asli (v1.52) | Implementasi DEV7.2 | Bukti saat ini | Status yang mungkin di perangkat |
|---|---|---|---|---|
| **Boost** | `applyCharge('6000')` menulis banyak node | tombol **BOOST 6 A** → `fc_charge on:6000` → backend `charge` → satu node: `battery/constant_charge_current_max` | logika lulus; plafon terbaca ulang | UNSUPPORTED (node ditolak SELinux menurut catatan perangkat). Plafon yang diekspos kernel (5,9 A / 4,8 A) juga di bawah 6 A |
| **Preset 1000–6000** | 8 tombol `applyCharge(n)` | 8 tombol preset di kartu Batas Arus, langsung kirim perintah | logika lulus 8/8 | sama seperti Boost |
| **charge def** | kembalikan default kernel/ROM | `charge def` → `cur_on=0`, `smart_on=0`, pulihkan jurnal (hanya node milik ROG) | logika lulus | RESTORE sesuai jurnal |
| **Smart Fast Charging** (default 4500) | aktif 4500 mA saat boot | **toggle terpisah** (`fc_smart on/off`), target `smart_ma` default 4500, bukan preset | logika lulus (ON → APPLIED, OFF → pulih) | sama seperti batas arus |
| **Charge Limit** | toggle, stop, resume, HOLD, RELEASE, unplug, persist | koordinator HOLD; alasan `limit`; histeresis; release saat unplug | logika lulus (HOLD, RELEASE, unplug, replug, cooldown, HOLD ditolak = UNSUPPORTED) | ACTIVE bila hold `battery_charging_enabled` terbaca 0 **dan** arus berhenti |
| **Thermal Control** | toggle, batas suhu, batas arus saat panas | **jeda pengisian** saat suhu ≥ batas (histeresis 3 °C) lewat koordinator; plafon arus saat panas tetap dicoba dan dilaporkan terpisah | logika lulus (aktif 40C, lepas 37C, histeresis) | jeda: mungkin ACTIVE. **Batas arus saat panas: UNSUPPORTED** (plafon ditolak) |
| **Pengaman suhu keras** (tidak bisa dimatikan) | 2 A bila ≥ ambang | jeda pengisian di ≥ ambang (maks 45 °C) + plafon 2 A bila didukung; lepas di ambang − 3 °C | logika lulus | jeda: mungkin ACTIVE |
| **Charging Monitor** | status, arus, tegangan, daya, suhu, jenis charger | kartu Batas Arus menampilkan arus (mA), tegangan (mV), daya (W) dari pembacaan sensor | dihitung dari pembacaan sensor, bukan simulasi | sensor (sudah ada di DEV7) |
| **Session Summary** | waktu mulai/selesai, durasi, kenaikan kapasitas, arus/daya min-maks-rata, siklus, histori | logika sesi dari DEV7 dipertahankan (tidak diubah) | tidak diuji ulang di sini | belum diverifikasi di perangkat untuk build ini |
| **Daemon & persistensi** | satu instance, PID valid, konfigurasi persist, reapply setelah reboot | service.sh tidak diubah; identitas PID+starttime+cmdline; `tick` ditulis tiap putaran (`tick_age`); reasons dibersihkan saat boot | identitas daemon diuji (daemon=1 hanya dengan identitas valid) | reboot belum diuji |

## 2. Koordinator Charge Limit + Thermal (satu pengelola)
- Satu-satunya tempat yang menulis/melepas `battery_charging_enabled` untuk HOLD: `hold_sync()` di backend.
- Alasan terpisah (penanda file di `fc/reasons/`): `limit`, `thermal`, `hard`. HOLD ada selama minimal satu alasan aktif.
- Release hanya saat semua alasan hilang. Charge Limit RELEASE tidak membatalkan Thermal; Thermal selesai tidak melanjutkan pengisian bila Charge Limit masih menahan.
- Unplug: HOLD dilepas dan alasan `limit` dihapus; alasan suhu dihitung ulang tiap tick.
- Setiap putaran (`coord_tick`): baca status & level → hitung alasan limit → hitung alasan suhu → sinkronkan HOLD.
- HOLD hanya dipasang saat `Charging`, dan dianggap aktif hanya bila arus benar-benar turun (`chg_active` setelah 3 s). Gagal → node dipulihkan dari jurnal, cooldown 90 s.
- Legacy: HOLD `is` (input_suspend) dari versi lama dilepas lewat jurnal. `input_suspend` tidak lagi ditulis.

## 3. Pemisahan nilai (sesuai brief)
| Nilai | Sumber | Ditampilkan sebagai |
|---|---|---|
| configured | config (`limit`, `limit_stop`, `thermal_max`, ...) | "Diminta" / "Tersimpan" |
| requested | nilai yang dikirim ke backend | "Diminta" |
| applied | readback plafon dari node dan jurnal kepemilikan (`applied`) | "Plafon terbaca" (APPLIED hanya bila cocok) |
| readback | `rd` node setelah tulis | bagian dari APPLIED |
| actual | `battery/current_now` + `voltage_now` | "Arus aktual" (mA, mV, W) |

Status yang dipakai: DISABLED, IDLE, APPLYING, APPLIED, ACTIVE, UNSUPPORTED, KERNEL_LIMITED, PREEXISTING, FAILED, RESTORE_FAILED, DAEMON_STOPPED, NOT VERIFIED. Tidak ada SUCCESS.

## 4. Node yang digunakan
| Node | Status di DEV7.2 | Dasar |
|---|---|---|
| `battery/battery_charging_enabled` | **ditulis** untuk HOLD (lewat jurnal) | catatan perangkat: writable; brief: terbukti |
| `battery/constant_charge_current_max` | dicoba untuk plafon (Boost, Preset, Smart FC, batas saat panas) | catatan perangkat: read-only / ditolak |
| `main/constant_charge_current_max` | **tidak ditulis** (read-only; kepemilikan belum terbukti) | catatan perangkat: 4800000 µA read-only |
| `battery/input_suspend` | **tidak ditulis** (belum terbukti aman) | — |
| `battery/voltage_max`, `constant_charge_current`, `fast_charge_current_limit` | **tidak ditulis** | aturan brief & audit |
| `usb/*`, `restrict_*` | tidak ditulis | — |
| `bms/temp_warm`, `battery/temp`, `battery/current_now`, `battery/voltage_now`, `battery/status`, `battery/capacity` | dibaca | — |

## 5. Yang tidak mungkin didukung di jalur ini (dengan bukti)
1. **Boost 6 A**: plafon yang diekspos kernel 5,9 A (battery) dan 4,8 A (main), keduanya di bawah 6 A dan read-only.
2. **Batas arus saat panas**: plafon battery ditolak → UNSUPPORTED. Diganti jeda pengisian (sudah diimplementasikan).
3. **Menjamin arus aktual** sesuai permintaan: kernel tetap memilih arus.
4. Node plafon ≥ 6 A yang bisa ditulis **belum ditemukan** di vayu. Diagnostik `vayu-charge-diag-readonly.sh` (laporan sebelumnya) mencari jalur itu, termasuk `qcom-battery/restrict_cur`.

## 6. Perubahan per file
1. `app/build.gradle.kts`: versionCode 19 → 20, versionName `0.3.9-dev7.2`.
2. `app/src/main/assets/payload/fc/backend.sh`:
   - Koordinator HOLD baru (`reason_*`, `hold_engage`, `hold_sync`, `hold_release`, `limit_eval`, `thermal_eval`, `coord_tick`). Menggantikan `hold_charge`, `limit_tick`, `thermal_eval` lama.
   - `effective_limit()`: Smart FC > limit pengguna > 0. `apply_cfg` memakai ini.
   - Perintah baru `smart on|off`.
   - `applied`: menambah `hold_reasons`, `thermal_cap_state`, `smart_state`, `smart_on`, `tick_age`; state CLS/THS dihitung ulang dari alasan dan readback.
   - `tick` menulis `fc/tick` tiap putaran. `reapply` dan `reset` membersihkan alasan.
   - Pencatatan `presign` dikembalikan di `coord_tick` (dasar verifikasi HOLD).
3. `app/src/main/assets/payload/install-root.sh`: `VERSION=6` → `VERSION=7`.
4. `app/src/main/java/com/kynos88/rogbattery/RootEngineInstaller.kt`: `PAYLOAD_VERSION "6"` → `"7"` (wajib, agar payload baru disalin).
5. `app/src/main/java/com/kynos88/rogbattery/MainActivity.kt` (kartu Batas Arus, Charge Limit, Thermal saja):
   - Baris switch **Smart Fast Charging** (`fc_smart`), dengan validasi di rute `backendCommand`.
   - Status Batas Arus: diminta / plafon terbaca / arus aktual (mA, mV, W) / Smart FC.
   - Status Charge Limit: alasan HOLD dan umur tick daemon.
   - Status Thermal: jeda (HOLD) dan plafon arus saat panas dipisah.
   - Form default: stop 80, lanjut 70, suhu 40, arus panas 2000, arus 4500.
   - Bridge: menambah `bridge_fc_smart_on`.
6. `tests/fc/run-fc-logic-tests.sh`, `tests/fc/run.sh`, `tests/fc/mock.sh`: uji logika (baru).
7. `FC-MIGRATION-REPORT-V72.md` dan `FC-DEVICE-TEST-V72.md` (baru).

Tidak diubah: Home, Battery Monitor, Battery History, ROG Switcher, App Profiles, Device Faker, Toast Helper, payload `rog/`, `service.sh`, UI selain kartu FC.

## 7. Hasil pengujian
- Shell syntax: backend, service, install-root — lulus.
- Logika koordinator dan backend (44/44, sysfs palsu dan mock charger, **simulasi**):
  - Charge Limit HOLD/RELEASE, histeresis 72→70%.
  - Limit + Thermal bersamaan: limit RELEASE tidak membatalkan thermal; thermal selesai tidak melanjutkan bila limit masih HOLD.
  - Histeresis thermal 40/38.5/37 °C.
  - Unplug saat HOLD (release, alasan limit hilang), replug dengan suhu panas (HOLD lagi).
  - Pengaman suhu keras 46 °C → jeda; lepas di 40 °C.
  - Preset 1000–6000 (8/8 readback), `charge def` pulih, Smart FC ON/OFF (APPLIED → pulih).
  - Penolakan tulis (node dijadikan direktori): plafon → ERR (bukan APPLIED); HOLD ditolak → UNSUPPORTED (bukan ACTIVE).
  - Reboot (`reapply`): alasan lama dibersihkan, konfigurasi tersimpan.
  - Legacy HOLD `is` → input_suspend pulih, tidak ada hold `is` tersisa.
  - Daemon: PID+starttime+cmdline valid → `daemon=1`.
  - `main/constant_charge_current_max` tidak pernah ditulis.
- Kotlin: parse check lokal tanpa error sintaks. Diff error terhadap DEV7.1 hanya tipe Android yang tidak ada di sandbox.
- **Gradle build: tidak dilakukan.**
- **Kotlin compile penuh: tidak dilakukan.**
- **Uji perangkat: tidak dilakukan.**

## 8. Yang belum diverifikasi (perlu uji perangkat)
- Apakah HOLD `battery_charging_enabled` benar-benar menghentikan arus pada vayu (kriteria APPLIED: arus turun di bawah 250 mA).
- Thermal jeda: apakah suhu turun sesuai histeresis di perangkat nyata.
- Session Summary dan Charging Monitor pada build ini.
- Reboot persistence (reapply) dan daemon setelah reboot.
- Uninstall/rollback: jalur `rollback-root.sh` tidak diubah dan belum diuji ulang untuk v7.
- Penolakan SELinux nyata pada plafon (sudah tercatat dari perangkat sebelumnya, tetapi belum diuji di build ini).

## 9. Keputusan yang masih perlu Anda ambil
1. **Boost hanya bisa menurunkan plafon kernel** (kebijakan DEV7 "ROG tidak menaikkan nilai kernel"). Modul asli bisa menaikkan. Mengubah ini menyentuh batas arus baterai, jadi belum diubah.
2. **Smart FC default OFF**. Modul asli aktif saat boot. Mengaktifkannya default berarti menulis node yang belum terbukti setiap boot.
3. **Thermal "batas arus saat panas" tetap dicoba tetapi kemungkinan UNSUPPORTED.** Fitur yang benar-benar berfungsi di vayu adalah jeda pengisian.
4. **`main/constant_charge_current_max`** tetap tidak ditulis sampai pemilik dan metode restore-nya terbukti.

## 10. Instalasi, update, rollback
Lihat `FC-DEVICE-TEST-V72.md` bagian A (build & pasang) dan bagian G (rollback).
