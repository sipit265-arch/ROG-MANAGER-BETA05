# ROG MANAGER V89.1 Hotfix13 — stabilitas supervisor App Profile

versionCode 95 · versionName `0.3.9-dev75-v89.1-hotfix13-app-profile-daemon`
Basis: Hotfix12 (basis Hotfix11 P1–P4). Hotfix13 hanya gerbang stabilitas; bukan tujuan akhir proyek
(APK mandiri + Root Engine + LSPosed). Pekerjaan daemon dibekukan setelah uji perangkat lulus.

## Temuan audit (source + bukti perangkat)
1. `service.sh` Hotfix12: tiga referensi lock memakai `$MODDIR/.gamed.lock`; `gamed.sh` memakai `$DATA/.gamed.lock`.
2. `gamed_cmdline_is_exact` Hotfix12 tidak pernah cocok: `/proc/PID/cmdline` berakhir NUL, `tr '\000' ' '`
   menghasilkan spasi di akhir. Memperbaiki hanya path tidak cukup; memperbaiki hanya spasi akan membunuh
   daemon sehat tiap 30 detik. Keduanya diperbaiki bersama.
3. Perangkat saat audit TIDAK menjalankan skrip Hotfix12/11: modul AIO V66 (code 443, STAGE_VERSION 25) memiliki
   runtime `/data/adb/rogbattery`; `service.sh` di perangkat identik dengan payload AIO V66; `gamed.sh` diganti manual
   pada 26 Nov 07:20. Installer APK memang menolak selama modul AIO ada. Jadi skrip Hotfix12 belum pernah berjalan di perangkat.
4. `.applying`: tidak ada lock saat audit. Satu apply memakan 3–6 detik (`mode-timing.log`) sedangkan `mode.sh`
   hanya menunggu 2 detik, sehingga tabrakan pemanggil yang sah menghasilkan "lock masih dipakai".

## Perubahan
- `rog/service.sh`: lock/PID di `$DATA`; matcher cmdline tahan spasi akhir; pemindaian `/proc` memakai `grep -l`
  (satu proses, bukan ratusan subshell); jeda 2 detik sebelum menganggap proses tanpa lock sebagai orphan;
  PID file dipulihkan dari pemilik lock terverifikasi. Blok ditandai `BEGIN/END gamed supervision` agar bisa diuji.
- `rog/mode.sh`: menunggu lock sampai ~15 detik; mencatat PID pemilik di `.applying/pid`; pesan gagal memuat owner.
  Lock TIDAK pernah dihapus paksa (tidak ada bukti stale).
- `scripts/package-aio-v67-hotfix13.sh` (baru): paket jembatan AIO V67 (basis V66 code 443, STAGE_VERSION 25→26,
  module code 445, APK code 95). `package-aio-v66.sh` tidak diubah.
- `app/build.gradle.kts`, `build-termux.sh`: versi 95.
- `tests/rog/run-hotfix13-supervisor-tests.sh` (baru, 32 pemeriksaan dengan proses nyata);
  `tests/v891-merge-regression.sh`: versionCode yang diharapkan 92 → 95 (sebelumnya usang).

## Tidak diubah
gamed.sh (sama dengan Hotfix12), install-root.sh, RootEngineInstaller.kt, Fast Charging, Battery Monitor, Telemetry IPC,
FPS HUD, notifikasi, Device Faker, Toast Helper, preset CPU/GPU, governor `msm-adreno-tz`, konfigurasi mode.
P1–P4 utuh (file terkait identik dengan Hotfix11).

## Status pengujian
- Sandbox: lihat `REPORT-HOTFIX13-TESTS-ID.md`.
- Build APK dan tes perangkat: BELUM dijalankan. Jangan anggap sandbox sebagai bukti perilaku di perangkat.
