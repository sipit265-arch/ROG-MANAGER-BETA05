# Laporan Audit — ROG MANAGER 8.8.1 Beta-0.3 (SOURCE-CLEANUP-FC-HARDENED)

Tanggal: 2026-12-03 · Status: **AUDIT SAJA. Tidak ada kode diubah, tidak ada build.** Menunggu persetujuan.

Arsip: `ROGMANAGER-8.8.1-BETA-0.3-SOURCE-CLEANUP-FC-HARDENED.zip`
SHA-256: `c3cae205dcd9266bf145fc28bd3779f700402d096ae5a29163ef715edac170ac`
Integritas ZIP: `unzip -t` → tidak ada error. Isi: 361 file. Direktori internal masih bernama `ROGMANAGER-8.8.1-BETA-0.2` (hanya nama folder; versi sebenarnya 8.8.1 Beta-0.3 / 888 di `app/build.gradle.kts`).

## 0. Cakupan audit (jujur)

| Area | Status |
|---|---|
| 9 temuan Gemini (shell/payload) | Diverifikasi satu per satu di kode |
| Perilaku Fast Charging OFF-default, migrasi, restore | Dibaca di `fc/backend.sh`; tes FC dijalankan |
| Versi / staging | Diperiksa |
| Tes offline (31 skrip) | Dijalankan di salinan, hasil di bagian 4 |
| QS FPS tile / overlay | Diperiksa (ada temuan penting, A1) |
| Kotlin penuh (MainActivity 4.6k baris, BatteryMonitorService, SessionEngine, dst.) | **BELUM diaudit mendalam.** Audit paralel lewat sub-agen gagal dua kali karena batas pemakaian. Hanya spot-check manifest, tile, receiver |
| Masalah QS tema membuat ikon mengecil | **Belum direproduksi.** Tes statis `run-qs-isolation-audit.sh` lolos (tidak ada mutasi density/font-scale global di source), jadi penyebab perlu log perangkat |
| `docs/MAINACTIVITY-REFACTOR-PLAN.md` | Belum saya baca |
| Aset (hash duplikat, ukuran) | Hanya cek ukuran. Terbesar: welcome_intro.mp4 872K, rog_header_banner.jpg 724K, rog_notification_large.png 636K, rog_launcher.png 592K |

## 1. Sembilan temuan Gemini — hasil verifikasi

| # | Temuan | Hasil | Bukti |
|---|---|---|---|
| 1 | Uninstall tidak bersih | **VALID** | `aio-hf15-r2-template/uninstall.sh` (27 baris): hanya `killall/pkill fps_daemon.sh`, `pm uninstall -k`, lalu `rm -rf $LOG_DIR`. Tidak ada marker `.uninstalling`, tidak stop `fc/service.sh`/daemon ROG, tidak memanggil `fc/backend.sh shutdown_restore` (perintah itu ada di `backend.sh:1114` tapi tidak dipanggil dari mana pun selain manual). Charge Limit HOLD aktif bisa tertinggal (`ce=0`) setelah modul dicopot |
| 2 | `fg_pkg()` fallback salah | **VALID** | `fps_daemon.sh:58`: `sed -n 's/.*ACTIVITY \([A-Za-z]...\)\/.*//p'` — replacement kosong, harusnya `\1`. Fallback terakhir selalu menghasilkan string kosong |
| 3 | Lease HUD kedaluwarsa jadi "auto" | **VALID** | `fps_daemon.sh:306-320`: jika `fps_target.heartbeat` basi dan ada app foreground nyata, daemon menulis `auto` ke `target_pkg.txt` dan terus memanggil `dumpsys SurfaceFlinger --timestats` tiap detik selama monitor baterai hidup. Jalur basi + foreground kosong/ROG hanya `continue` dengan `sleep 1` (melewati publish telemetri baterai satu iterasi) |
| 4 | `detect_mode()` GPU kaku | **VALID (dampak terbatas)** | `preset.sh:559`: `[ "$_mx" = "$_wantmax" ]` padahal `_mx = pick_down(...)`. Jika 427000000 bukan OPP asli (kemungkinan besar), cabang "Battery-ceiling-readback-verified" tidak pernah aktif. Cukup hapus syarat itu: `rd max_freq = $_mx` sudah memverifikasi nilai aktual. Perlu cek `available_frequencies` di perangkat untuk memastikan OPP |
| 5 | Urutan PackageManager | **VALID** | `service.sh:21-24` menjalankan `pm path com.kynos88.rogbattery` secara sinkron setelah `boot_completed + sleep 5`, sebelum worker yang menunggu PM (`service.sh:83-115`). Jika PM belum siap, `pm path` gagal dan paket lama dilewati diam-diam |
| 6 | `tuning_engine apply_mode` mati | **SEBAGIAN VALID** | `mode.sh:161` dijalankan, hasilnya ditimpa `SKIPPED|adaptive_only` di `mode.sh:174`. Tapi **bukan sekadar mati**: `cmd_apply_mode` menulis nilai sysfs untuk entri berstatus MANUAL jika `profiles/<mode>.conf` ada. Profil warisan bisa menimpa preset adaptif secara diam-diam. Rekomendasi: hapus pemanggilan, JANGAN hapus `tuning_engine.sh` (masih dipakai `restore_*`, diinstal oleh `install-root.sh`, dites `tests/tuning`). `MainActivity.kt:4581` membaca `last_apply_mode.log`; tulis baris SKIPPED statis agar diagnostik tetap utuh |
| 7 | `grep -q "$pkg"` di spoof.sh | **VALID** | `spoof.sh:322`. `com.game` cocok dengan `com.game.lite`; titik = regex. Bagian lain file sudah memakai `awk $1 == p` yang benar. Perlu cocokkan field `package`/array TOML persis (format blok ada di `BEGIN/END` marker) |
| 8 | `thermal_verify` ganda + `MODE_NODES` | **VALID** | `backend.sh:312` dan `:340`; definisi kedua yang berlaku (sadar QCOM). `cap_node_verified` (`:305`) hanya dipakai definisi pertama, jadi ikut mati. `MODE_NODES` (`:755`) tidak didefinisikan di mana pun, loop `export` kosong. `MODE_J` sudah didefinisikan |
| 9 | Versi/staging tidak konsisten | **SEBAGIAN VALID** | Lihat bagian 3 |

## 2. Temuan tambahan (di luar 9 itu)

| ID | Sev | Temuan |
|---|---|---|
| **A1** | **Tinggi** | **Perbaikan FPS QS overlay dari ZIP "FPS-QS-FIXED" TIDAK ada di arsip ini.** `FpsRecordTileService.kt:11-12` masih membaca pref `manual_overlay_visible` (bisa basi setelah service mati). `FpsRecorderService.kt:571` masih `manual_overlay_visible \|\| isOverlayActive`. Tombol Stop tidak dipulihkan saat overlay dibuka lagi saat rekaman aktif. `qs-overlay-regression.sh` hanya 10 pemeriksaan (versi FIXED punya 14). Kemungkinan arsip dibuat dari basis sebelum patch itu. Perbaikan sudah ada sebagai diff, tinggal diterapkan ulang dan diperiksa |
| **B1** | Tinggi | **`fc/integrity.sha256` tidak cocok dengan `fc/backend.sh`.** Manifest: `7425fc79…`; file sebenarnya: `98ee13f7…` (`service.sh` cocok). Pemeriksa integritas di `backend.sh:793-800` akan melaporkan `backend.sh` rusak; tes `v891-merge-regression` juga gagal di sini. Penyebab: backend diedit (hardening FC) tanpa regenerasi manifest |
| **C1** | Tinggi | **`build-termux.sh` basi.** Baris 17-18 mewajibkan versionCode `887` dan `8.8.1 Beta-0.2`, sedangkan Gradle `888` / `Beta-0.3`. Setelah assemble sukses, skrip akan `exit 1` karena "Incorrect version code" (jika `apkanalyzer` ada). Salinan ke `/sdcard/Download` juga masih bernama BETA-0.2. README-BUILD-AND-RELEASE.md dan README.md juga masih Beta-0.2 |
| C2 | Sedang | `tests/logging-release-contract.sh` gagal ("APK display version is Beta-0.2") dan 3 tes UI lain gagal karena ekspektasi versi/HF5 lama. Itu tes usang, bukan bug fitur, tapi harus diselaraskan agar gate rilis bermakna |
| D1 | Sedang | `tests/ui/header-welcome-flow-audit.sh` gagal 2: "video completion closes dialog", "video errors close dialog safely". `welcome-video-audit` lolos 6/6. Belum jelas tes usang atau regresi nyata, perlu dibaca |
| D2 | Sedang | `tests/ui/hf2-fixes-audit.sh`: "Battery service continues five-second thermal sampling" gagal. Kemungkinan tes usang setelah refactor termal Beta-0.2 (1 detik), belum diverifikasi |
| E1 | Rendah | `tests/fps/run-core-audit.sh` dan `telemetry-ipc-contract.sh` gagal `sh -n` karena sintaks bash (`bash -n` lolos). Jalankan dengan `bash` |
| E2 | Rendah | Jurnal FC: entri pending (`VT="-"`) dipertahankan terus (`own_release`) dan melaporkan gagal pada tiap restore. Aman, tapi tidak punya jalur auto-resolve. Perlu keputusan |
| E3 | Info | Perilaku FC (D di handover) sudah benar di kode: default `cur_on` 0; `effective_limit` memberi 0 saat OFF; `own_release` dengan jurnal kosong tidak menulis apa pun; migrasi `fc_policy_version=2` memaksa `cur_on=0` lalu `restore_stock` tanpa menerapkan preset lama (dicoba ulang jika gagal); nilai yang diubah pihak lain tidak ditimpa; `constant_charge_current` tidak pernah ditulis; Charge Limit/thermal berjalan independen (`coord_tick` terpisah) |

## 3. Peta versi (bukti untuk #9)

| Komponen | Nilai sekarang | Klasifikasi | Usulan |
|---|---|---|---|
| APK `build.gradle.kts` | `8.8.1 Beta-0.3` / 888 | Rilis (identitas utama) | Tetap |
| `aio-hf15-r2-template/module.prop` | `8.8_Beta` / 450 | Rilis modul AIO. Basi (README menyebut 455, tes menyebut 450, jadi sudah tidak konsisten antar dokumen) | `8.8.1 Beta-0.3`, versionCode dinaikkan (perlu keputusan angka) |
| `payload/rog/module.prop` | `0.4.0-aio4.2-DEV39-STAGE24` / 438 | Versi mesin ROG. Penanda dev basi | `8.8.1 Beta-0.3`, versionCode naik |
| `aio .../service.sh` `STAGE_VERSION` | 28 | Versi staging (memicu re-stage payload) | **Harus naik (29)** agar perangkat yang sudah terpasang menerima payload baru. Jika tidak naik, `service.sh:133` menganggap "UP_TO_DATE" dan semua perbaikan shell tidak sampai ke perangkat |
| `install-root.sh` `VERSION` | 27 | Versi payload jalur APK (pasangan dengan `RootEngineInstaller.kt:76 PAYLOAD_VERSION="27"`) | Harus naik bersamaan di dua tempat itu |
| `fc/service.sh` `FC_PAYLOAD_VERSION` | 31 | Versi payload FC (muncul di log dan debug report) | Naik ke 32 bila file FC berubah |
| `fc_policy_version` | 2 | Skema migrasi (kompatibilitas) | **Pertahankan** |
| `build-termux.sh` | 887 / Beta-0.2 | Dependensi build, basi | Selaraskan ke 888 / Beta-0.3 |

Nama "DEV/HOTFIX14" pada `aio-hf15-r2-template/`, `scripts/archive/package-aio-hotfix14.sh`, dan `patches/` bukan runtime. Jangan ganti nama massal. Jalur migrasi yang harus dipertahankan: `LEGACY_IDS` modul lama (`service.sh:159`), pemensiunan `/data/adb/service.d/rogbattery.sh`, pembersihan paket `com.kynos88.rogbattery`, `fc_policy_version`, `rollback-root.sh`.

## 4. Hasil tes (dijalankan di salinan, bukan di sumber)

**PASS (dijalankan, exit 0):** FC logic 44/44 · FC CE-window 4/4 · FC patch17 smoke 44/44 · **FC OFF-default policy 5/5** · faker 42/42 · debug-report 17/17 · localization-english 15/15 · temperature-live 12/12 · QS overlay 10/10 · QS isolation · glass studio · profile-delete · app-profile-restore 17/17 · hotfix13 supervisor 32/32 · v87 patch02 11/11 · tuning 64/64 · installer guard 6/6 · root-check-output · merged-dashboard 20/20 · ui4-fkm 20/20 · welcome-video 6/6 · fps auto-overlay 13/13 · fps battery-producer · fps telemetry-ipc 17/17

**FAIL (dijalankan, nyata gagal):** logging-release-contract (versi Beta-0.2) · ui/8.8.1-regression-audit (1) · ui/hf2-fixes-audit (2) · ui/header-welcome-flow-audit (2) · v891-merge-regression (3: versionCode 885 vs 888, AIO module code, **integrity manifest**)

**BLOCKED (tidak bisa jalan di lingkungan ini):** semua tes berbasis Kotlin karena `kotlinc` tidak ada (cpu, fps core/hud-metrics/parser, localization) · `fc/run-legacy-v1.52-mass-node-tests.sh` (butuh `backend.sh` + `mock.sh` di folder kerja; gagal "cannot open mock.sh", jadi hasil FAIL-nya bukan bukti bug) · `fps/daemon-tick-test.sh` (timeout 40 dtk, belum selesai, belum disimpulkan)

**NOT TESTED:** semua validasi perangkat (POCO X3 Pro), Gradle debug/release build, verifikasi isi APK. Tidak ada klaim PASS untuk itu. Catatan lingkungan: Gradle ada di `/opt/gradle`, tapi `ANDROID_HOME` kosong dan jaringan Bash dimatikan, jadi build di sini hampir pasti BLOCKED. Build tetap harus di Termux milikmu.

Catatan: tes `fc/run-off-default-policy-tests.sh` lolos 5/5, tapi tes untuk uninstall+HOLD, `fg_pkg`, lease FPS expired, `detect_mode` OPP-adjusted, dan spoof exact-match belum ada. Itu perlu ditulis.

## 5. Rencana perbaikan (bertahap, tiap tahap kecil dan bisa dibatalkan)

**Tahap 0 — Penyelarasan fondasi (tanpa mengubah perilaku)**
1. Terapkan ulang perbaikan QS overlay (A1) dari diff FIXED, cek ulang 14 pemeriksaan.
2. Selaraskan `build-termux.sh` ke 888 / Beta-0.3 dan nama APK; perbarui README dan tes usang (C1, C2, D2) setelah D1 dibaca.
3. Regenerasi `integrity.sha256` sebagai langkah terakhir setelah semua edit `fc/*` (B1). Jadikan satu perintah di skrip build/pack.

**Tahap 1 — Perbaikan shell kecil (risiko rendah)**
4. #2 `\1` di `fg_pkg` + tes 6 skenario.
5. #3 lease basi: hapus `target_pkg.txt`, matikan timestats, `continue` ke jalur baterai-saja tanpa `auto` dan tanpa sleep ekstra + tes (HUD aktif, HUD tutup sementara baterai hidup, lease kedaluwarsa, buka ulang).
6. #7 pencocokan paket persis (awk pada field TOML, bukan grep regex) + tes `com.game` / `com.game.lite` / `com.example.game` / metakarakter.
7. #8 hapus `thermal_verify` pertama dan `cap_node_verified`, hapus loop `MODE_NODES`; tes thermal, export, node tidak didukung.
8. #4 hapus syarat `_mx = _wantmax` di `preset.sh:559`; tes OPP persis, lebih rendah, tidak tersedia, governor ditolak.
9. #6 hapus pemanggilan `apply_mode` di `mode.sh`, tulis log SKIPPED statis; pertahankan `tuning_engine.sh`; tes pergantian Battery/Balance/Gaming.

**Tahap 2 — Perbaikan siklus hidup (risiko sedang, butuh tes perangkat)**
10. #5 pindahkan pembersihan paket lama ke `apk_install_worker()` setelah PM siap, dengan retry dan tidak menyentuh paket aktif.
11. #1 tulis ulang `uninstall.sh`: marker `.uninstalling` → hentikan daemon ROG/game, FC service, FPS daemon → `fc/backend.sh shutdown_restore` (hentikan hapus bila gagal, catat) → bersihkan `/data/local/tmp/rogmanager_fps` → tunggu proses berhenti → idempoten. Jangan menghapus data pengguna. Tes: uninstall terputus dan HOLD aktif.

**Tahap 3 — Identitas versi**
12. Terapkan tabel bagian 3: naikkan `STAGE_VERSION`, `install-root.sh VERSION` + `PAYLOAD_VERSION`, `FC_PAYLOAD_VERSION`; selaraskan `module.prop`; tambah skrip cek konsistensi versi; dokumentasikan jalur migrasi yang dipertahankan.

**Tahap 4 — Audit lanjutan (belum dikerjakan)**
13. Audit Kotlin penuh (MainActivity, BatteryMonitorService, SessionEngine, TelemetryIpc, RootShellSession, manifest).
14. Investigasi QS tema yang mengecilkan ikon (butuh logcat/screenshot).
15. Refactor MainActivity bertahap: hanya rencana, tidak digabung ke rilis ini.

**Tahap 5 — Build dan paket (hanya setelah semua di atas disetujui)**
16. Build di Termux (perintah lengkap disertakan di pesan yang sama, ke clipboard) → verifikasi APK → ZIP sumber dengan nama `...-FINAL-AUDITED-SOURCE.zip` hanya jika tes kritis dan build lolos, kalau tidak pakai nama tanpa FINAL.

## 6. Risiko

- Mengubah payload tanpa menaikkan `STAGE_VERSION` membuat perbaikan tidak pernah sampai ke perangkat yang sudah terpasang.
- Mengubah `uninstall.sh` dan `service.sh` menyentuh jalur boot dan copot modul. Harus diuji di perangkat, termasuk reboot dan uninstall saat HOLD aktif.
- Semua hasil di laporan ini adalah analisis statis dan tes offline/mock, bukan bukti perilaku perangkat.
