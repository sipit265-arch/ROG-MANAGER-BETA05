# Audit dan perbaikan ROG MANAGER V89.1 HOTFIX14

## Temuan terkonfirmasi
- Source dan APK upload membawa backend FC HOTFIX14 SHA-256 `1ece29019d2e8391a1951958019a9696433ff54262ff6d81165e519eb182648f`.
- KernelSU AIO ZIP semula membawa backend FC lama SHA-256 `bba16bee2d3bf48b2cfdca06a9891d73b214e5e92f2f7b3243f681ee5651d75d`.
- Source dan APK semula masih membawa `integrity.sha256` lama; pemeriksaan `integrity` akan menandai backend HOTFIX14 sebagai CHANGED.
- AIO `STAGE_VERSION=26`, sehingga runtime yang sudah memakai stage 26 tidak otomatis mengambil payload baru.
- APK updater hanya membandingkan `versionCode`; APK dengan versionCode sama tetapi payload berbeda bisa dilewati.
- APK di dalam AIO ZIP bukan byte-identik dengan APK upload: aset FC backend di APK AIO masih versi lama.
- AIO README mengklaim auto-disable legacy modules, tetapi tidak ada code path yang membuat `.aio-disabled-modules` atau `.aio-backup-path`. Backup hook juga ditulis pada layout yang tidak cocok dengan `uninstall.sh`.
- FC Thermal Control dan Smart FC memang retired/UNSUPPORTED; Charge Limit berjalan independen. Subtitle Charging sebelumnya masih mengiklankan thermal control.

## Perbaikan yang disiapkan
- Regenerate `fc/integrity.sha256` dari backend/service HOTFIX14.
- Perbarui `FC_PAYLOAD_VERSION` menjadi 24.
- Perbarui app `versionName` ke `0.3.9-dev75-v89.1-hotfix14-fc-journal-parsing`; `versionCode` tetap 95 agar dapat di-update in-place dengan signature yang sama.
- Naikkan standalone payload marker `install-root.sh` dan `RootEngineInstaller.kt` dari 26 ke 27.
- Ubah subtitle Charging dari THERMAL menjadi TELEMETRY.
- Siapkan `scripts/package-aio-hotfix14.sh` dan template AIO: menyalin payload source, mengatur module versionCode 446, menaikkan AIO `STAGE_VERSION` ke 27, memperbarui APK, menguji staging, dan memverifikasi semua payload APK terhadap source.
- APK updater AIO kini membandingkan SHA-256 APK terpasang dengan APK bundel, bukan hanya versionCode.
- AIO menolak start jika modul legacy terkait masih aktif; modul lama tidak dihapus/dinonaktifkan diam-diam.
- Perbaiki backup hook service.d dan pemulihannya saat uninstall. Uninstall abort bila restore hook gagal.
- Dokumentasi diperbaiki agar tidak mengklaim auto-migrasi yang tidak dilaksanakan.

## Hasil validasi source/staging
- FC fake-sysfs: 29/29 PASS.
- ROG supervisor: 32/32 PASS.
- App Profile restore: 17/17 PASS.
- ROG V87 patch tests: 11/11 PASS.
- Device Faker: 42/42 PASS.
- CPU/GPU tuning: 64/64 PASS.
- UI4: 20/20 PASS.
- FPS IPC contract: 17/17 PASS.
- FPS HUD metrics: 7/7 PASS.
- FPS parser audit: PASS.
- Installer guard: 6/6 PASS.
- AIO stage: 24/24 PASS.
- V89.1 merge regression: 17/17 PASS.
- Localization and Glass Studio audits: PASS.
- FPS daemon tick/core audit belum dinyatakan PASS penuh karena batas waktu audit.

## Batasan dan langkah akhir
- APK harus dibangun ulang dari source yang sudah diperbaiki. APK upload saat ini masih memiliki versionName HOTFIX13 dan manifest integritas lama.
- Setelah build, jalankan `scripts/package-aio-hotfix14.sh` dengan APK baru dan ZIP AIO asli. Script akan menolak APK yang payload-nya tidak identik dengan source.
- Vendor thermal overlay yang diwarisi dari ZIP AIO belum diuji pada ROM vayu; jangan anggap hardware-verified.
- Belum ada instalasi, reboot, atau penulisan sysfs di perangkat. Pengujian hardware masih diperlukan.
