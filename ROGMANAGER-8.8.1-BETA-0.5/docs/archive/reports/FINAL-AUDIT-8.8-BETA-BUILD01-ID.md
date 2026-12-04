# Audit Final — ROG MANAGER 8.8 Beta / Build01 Alignment

Tanggal: 29 November 2026

## Artefak yang dipakai

- Source dasar: `ROGMANAGER-8.8-BETA-SOURCE-HOME-HEADER-WELCOME-FIXED.zip`
- APK dasar: `rog-manager-8.8-beta-build01.apk`
- SHA-256 APK build01: `2717377c9466b1a1f659198b8ff95723019a5b437fd488293740bb560faccff1`
- Konfigurasi source Android: package `com.kynos88.rog`, versionCode `880`, versionName `8.8 Beta`, minSdk `26`, targetSdk `36`.

## Hasil verifikasi source dan APK

- Source ZIP integrity: PASS.
- APK ZIP integrity: PASS.
- DEX APK memuat implementasi `showWelcomeVideoSetupIfNeeded`, `refreshHeaderVersions`, `headerVersionText`, dan preferensi `welcome_shown_88_beta`.
- `res/raw/welcome_intro.mp4` ada di source dan APK; SHA-256 video sama pada kedua artefak.
- Video metadata: H.264 1280×720, AAC, durasi sekitar 10.03 detik.
- HOME Header & Welcome flow audit: 10/10 PASS.
- Glass Studio audit: PASS.
- QS isolation audit: PASS (static-only; bukan bukti visual QS pada perangkat).
- Root-check output audit: PASS.
- Seluruh shell scripts source termasuk AIO template: 55/55 `bash -n` PASS.
- Android XML resources: 18/18 parse PASS.

## Regression suites yang dijalankan

| Suite | Hasil |
|---|---:|
| App Profile restore | 17/17 PASS |
| HOTFIX13 supervisor | 32/32 PASS |
| V87 patch02 | 11/11 PASS |
| Tuning | 64/64 PASS |
| FC logic | 29/29 PASS |
| FC patch17 smoke | 29/29 PASS |
| Device Faker | 42/42 PASS |
| FPS JVM core | 132/132 PASS |
| FPS parser | PASS |
| FPS HUD metrics | 7/7 PASS |
| FPS telemetry IPC | 17/17 PASS |
| FPS battery producer | PASS |
| Installer root guard | 6/6 PASS |
| Localization audit | PASS |
| Merged dashboard | 20/20 PASS |
| UI4 integrated HOME | 20/20 PASS |
| V89.1 merge regression | 17/17 PASS |
| AIO staging test | 24/24 PASS |

## Koreksi paket AIO yang dibuat

- APK tertanam diganti dengan `rog-manager-8.8-beta-build01.apk`; byte-identical, SHA-256 sama dengan APK unggahan.
- Marker APK diselaraskan ke versionCode `880` dan package `com.kynos88.rog`.
- Metadata module tetap versionCode `450`; README diperbaiki agar tidak lagi menyebut 446 / APK versionCode 95 / package lama sebagai identitas APK aktif.
- Deskripsi fitur diselaraskan: battery monitor, 3 performance modes, per-app profiles, Device Faker, charging control, FPS recording. Tidak mengiklankan CPU/GPU tuning sebagai fitur mandiri.
- Overlay `system/vendor` thermal warisan dikeluarkan. Tidak ada backend ROG/FC yang merujuk ke binary thermal tersebut; source template juga tidak membawa overlay itu. Paket tidak mengganti thermal HAL/thermal-engine ROM.
- System Toast Helper APK dipertahankan karena `toast_install.sh` membutuhkannya.
- Hook uninstall memakai `pm uninstall -k` agar data privat aplikasi tetap disimpan. Migrasi package lama juga memakai keep-data; data package lama tidak otomatis dipindahkan ke package baru.
- FC integrity manifest: PASS untuk backend.sh dan service.sh.
- AIO archive integrity: PASS; AIO shell syntax 21/21 PASS; stage test 24/24 PASS.

## Belum terverifikasi / batasan

- Gradle tidak tersedia di lingkungan audit; compile Kotlin dan `assembleDebug` tidak dijalankan. APK build01 adalah APK unggahan pengguna yang diperiksa, bukan APK yang dibangun ulang selama audit ini.
- FPS daemon tick integration test timeout saat cleanup/daemon stage. JVM core 132, parser, HUD, dan IPC contract lulus secara terpisah.
- Legacy FC v1.52 mass-node suite tidak lulus: harness mengeluhkan `mock.sh` tidak ditemukan dan menggunakan skenario/node legacy. Hasil itu tidak dipakai sebagai bukti gagal/lulus untuk FC payload HOTFIX14 saat ini; suite legacy perlu diperbaiki/dipisahkan.
- Tidak ada pengujian perangkat fisik pada POCO X3 Pro. QS/SystemUI visual setelah mengganti Glass Studio theme belum dapat dinyatakan fixed.
- Charging hardware APPLIED, Charge Limit read-back di perangkat, thermal behavior, dan boot migration tetap memerlukan verifikasi perangkat.

## Status

Source statis dan regression suite yang relevan lulus. Paket AIO sudah diselaraskan dengan APK build01 dan overlay thermal warisan yang tidak tervalidasi sudah dikeluarkan. Ini belum merupakan sertifikasi hardware atau hasil build Gradle baru.
