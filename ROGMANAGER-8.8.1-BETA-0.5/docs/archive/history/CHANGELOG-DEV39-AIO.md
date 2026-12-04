# DEV39 — AIO integrasi (basis AIO DEV35 + fitur/perbaikan DEV38)

## Versi
- APK app: versionCode 54, versionName 0.3.9-dev39-aio-fkm (DEV38 = 53, label lama dev37 diperbaiki).
- Modul AIO: id rog_manager_aio, version 0.4.0-aio4.2-DEV39-STAGE24, versionCode 438 (terpasang 436).
- rog-manager.versionCode di ZIP: 54 (harus sama dengan APK; dicek scripts/package-aio-zip.sh).
- STAGE_VERSION service.sh: 24 (sebelumnya 23; 23 akan melewati payload baru).
- payload/rog/module.prop: id rog_manager_engine, versi sama dengan modul.

## Payload
- Diganti dari DEV38: spoof.sh, mode.sh, preset.sh, customize.sh.
- Ditambah dari DEV38: tuning_common.sh, tuning_engine.sh (keduanya di _list staging).
- Tidak dipaketkan (sengaja): boot-service.sh, install-root.sh, rollback-root.sh. AIO adalah pemilik tunggal runtime; install-root.sh menolak bila modul AIO ada.
- Tidak disentuh: fast charging (fc/*), L49, adaptive GPU msm-adreno-tz, config pengguna.

## Tes yang dijalankan (sandbox, tanpa perangkat)
- sh -n semua skrip shell: lulus.
- tests/stage-test.sh (AIO): 20 lulus, 0 gagal (termasuk tuning dipaketkan, gagal-tertutup bila tuning hilang).
- tests/faker/run-tests.sh: 42 lulus.
- tests/tuning/run-tests.sh: 64 lulus.
- tests/fc/run-patch17-smoke.sh: 26 lulus, 0 gagal. Perbaikan tes (bukan perilaku FC):
  - Smart FC dan kontrol thermal ROG sudah dihapus di backend (mengembalikan UNSUPPORTED). Tes lama mengharapkan perintah itu bekerja; sekarang diverifikasi ditolak dan tidak menulis node.
  - Nilai arus valid 2000-6000 mA kelipatan 1000 (FIX15); tes memakai 3500 dan 4500 yang tidak valid.
  - Pemulihan ke nilai asli vendor (FIX19, orig_default: restrict_cur 3500000, constant_charge_current_max 5900000).
- tests/installer/install-root-guard-test.sh: 6 lulus (menguji install-root.sh di sandbox).

## Belum diuji
- Build APK: tidak bisa di sandbox (tidak ada Android SDK; dl.google.com, maven.google.com, services.gradle.org diblokir proxy, HTTP 403).
- Kompilasi Kotlin dan tes Kotlin (KernelParseTest, RootOwnershipTest, LiveMonitorPagesTest, LocalizationAudit) tidak dijalankan.
- Tidak ada uji di perangkat: Force Stop nyata, Device Faker di Zygisk, Toast, Battery Monitor, Native UI.

## Catatan risiko
- RootEngineInstaller.PAYLOAD_VERSION = "23" hanya dipakai jalur standalone (install-root.sh). Pada jalur AIO (OWNED) tidak ada file yang disalin.
- Blob biner (ROGToastHelper.apk, thermal-engine, zygisk .so) tidak punya padanan source; provenance belum tercatat.
- vendor/ dan system/vendor/ berisi salinan ganda blob (dipertahankan dari DEV35; belum diubah).

## Perbaikan setelah build pertama di Termux (2026-11-21)
Build pertama gagal di compileDebugKotlin dengan 3 error "Unresolved reference" pada
startBatteryMonitorService / stopBatteryMonitorService. Penyebab: MainActivity.kt di DEV38
kehilangan 8 fungsi dibanding DEV35, bukan hanya dua helper itu:
- onCreate, onResume, onPause, onRequestPermissionsResult (inisialisasi batteryManager,
  monitorPreferences, sessionEngine tidak pernah terjadi; app akan crash saat dibuka)
- startBatteryMonitorService, stopBatteryMonitorService
- buildLiveMonitorOverview, showLiveMonitorDetail (dari DEV35; tidak direferensikan oleh kode DEV38, belum dipulihkan)
Perbaikan: 6 fungsi pertama dipulihkan utuh dari DEV35 (onCreate, onRequestPermissionsResult,
startBatteryMonitorService, stopBatteryMonitorService, onResume, onPause). Tidak ada perubahan lain.
Masih belum diverifikasi: kompilasi ulang, dan jalan app di perangkat.

## UI Dashboard tahap 2 (versi 55)
- Kartu CPU: frekuensi per core dalam grid 4 kolom (gaya FKM). Baris per-core di teks dihapus.
- Kartu BATTERY: bisa ditekan (membuka statistik baterai). Tombol tunggal "STATS & OPTIONS" membuka pengaturan.
- Kartu SYSTEM: bisa ditekan (membuka detail lengkap). Menambah WireGuard version (jika terbaca) dan Kernel string lengkap dari /proc/version.
- Belum: GPU Vendor, Renderer, dan Version (sumber datanya belum dipastikan di perangkat).
- Belum: aksi tulis dari kartu CPU/GPU (halaman detail masih read-only).
- versionCode APK 55, rog-manager.versionCode 55.

## Perbaikan UI tahap 3 (versi 55, setelah snapshot 20261121-1231)
1. Tombol kembali: berjalan bertahap. Detail Live Monitor -> daftar Live Monitor -> halaman sebelumnya -> Beranda -> keluar. Sebelumnya langsung keluar dari app.
2. Tombol ganda: FAB "LIVE MONITOR" dihapus. Tab navigasi bawah "Live Monitor" tetap dipakai.
3. zRAM Total 0 MiB: total dibaca dari /sys/block/zram0/disksize. Jika nol atau kosong, cadangan dari /proc/swaps. Diuji dengan file tiruan (3 kasus).
4. Battery Monitor dipindah dari Beranda ke dialog Battery options (tombol "Buka statistik Battery Monitor"). Kartu BATTERY di Beranda membuka dialog options.

## Dashboard tahap 4 (versi 55)
- GPU: Vendor "Qualcomm" dan Renderer "Adreno (TM) N" diturunkan dari /sys/class/kgsl/kgsl-3d0/gpu_model (contoh: Adreno640v2). Terbaca lewat skrip root.
- GPU: Governor dipindah ke baris paling bawah (FKM tidak menampilkannya).
- SYSTEM: Wireguard version sekarang dibaca lewat skrip root (sebelumnya langsung dari app).
- Belum: GPU Version (string OpenGL, butuh GL context). Persentase Used di Memory dan Entropy/Deep sleep (FKM).
