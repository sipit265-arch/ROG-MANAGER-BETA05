# Laporan pengujian Hotfix13 (sandbox, bukan perangkat)

## Lulus
| Tes | Hasil |
|---|---|
| tests/rog/run-hotfix13-supervisor-tests.sh (baru; gamed.sh asli + fungsi supervisor dari service.sh) | 32 PASS |
| Kontrol negatif: tes yang sama terhadap supervisor Hotfix12 | 12+ FAIL (membuktikan tes mendeteksi bug) |
| run-app-profile-restore-audit | 17 PASS |
| run-v87-patch02-tests | 11 PASS |
| telemetry-ipc-contract | 17 PASS |
| battery-producer-test | PASS |
| daemon-tick-test | 32 PASS |
| install-root-guard-test | 6 PASS |
| tuning/run-tests | 64 PASS |
| v891-merge-regression (versionCode diharapkan 95) | 16 PASS |
| faker/run-tests | 42 PASS |
| fc/run-fc-logic-tests, run-patch17-smoke | 26 + 26 PASS |
| ui merged-dashboard, ui4-fkm | 20 + 20 PASS |
| glass-studio-audit | PASS |
| Sintaks shell (42 file, sesuai shebang) | 0 kegagalan |
| Paket AIO V67 terhadap ZIP basis V66 (APK pengganti, aapt tiruan) | tes staging bawaan 20/20 PASS, ZIP valid |
| Integritas ZIP source | `unzip -t` bersih |

## Tidak dapat dijalankan di sandbox
- Build Gradle/APK: Android SDK tidak ada. APK harus dibangun di Termux.
- 4 tes berbasis Kotlin (localization, fps core/hud/parser): `kotlinc` tidak ada. Source Kotlin tidak berubah dari Hotfix12.
- Seluruh pengujian perangkat (prosedur J): BELUM dijalankan.

## Kesetaraan P1–P4
Seluruh file di `app/` identik dengan Hotfix11 kecuali: `build.gradle.kts` (versi), `rog/mode.sh`, `rog/service.sh`
(dan `rog/gamed.sh` sama dengan Hotfix12).
