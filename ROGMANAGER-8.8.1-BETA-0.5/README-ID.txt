ROG MANAGER 8.8.1 Beta-0.5 — SOURCE PACKAGE (HF15-R2 synchronization)

Identitas:
- APK package: com.kynos88.rog
- Kotlin namespace: com.kynos88.rogbattery
- APK versionCode: 891
- AIO module ID: rog_manager_aio
- AIO module versionCode: 460
- ROG engine versionCode: 441
- AIO STAGE_VERSION: 34
- Standalone root payload VERSION: 29
- FC_PAYLOAD_VERSION: 34
- fc_policy_version: 2 (dipertahankan)

Fitur yang dipertahankan: Battery Monitor, Fast Charging/Charge Limit/thermal protection, mode Battery/Balance/Gaming, App Profile, Device Faker, FPS overlay/recording/history, Quick Settings tiles, Debug Report, dan Welcome video. UI native tetap empat tab Battery / Charging / ROG / FPS.

Build Termux:
1. Siapkan JDK 17+, Gradle yang kompatibel, Android SDK platform 36 dan build-tools.
2. Atur ANDROID_HOME dan ANDROID_SDK_ROOT.
3. Jalankan: bash build-termux.sh

Uji shell: gunakan tests/*.sh dan script di subfolder tests. Script ber-shebang bash harus dijalankan dengan bash; POSIX sh dengan sh. Laporan Beta-0.4 memisahkan PASS, FAIL, BLOCKED, dan DEVICE TEST REQUIRED.

Keamanan FC uninstall: bila shutdown_restore gagal, APK, HOLD, journal, dan ownership marker dipertahankan. Hook /data/adb/service.d/rogmanager-fc-recovery.sh mencoba pemulihan satu kali per boot. Package lama com.kynos88.rogbattery hanya dihapus setelah package baru com.kynos88.rog terpasang dan lolos verifikasi path, versionCode, dan SHA-256.

Paket ini adalah SOURCE, bukan APK terbangun dan bukan modul siap flash. Jangan menyebutnya FINAL. Lihat CHANGELOG-BETA-0.4.md, AUDIT-REPORT-BETA-0.4.md, dan TEST-REPORT-BETA-0.4.md.

Audit HF15-R2: HF15-R2-SYNC-AUDIT-ID.md. Paket ini source-only; belum boleh diflash sebelum APK 891 dibangun dan signature diverifikasi.
