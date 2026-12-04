# ROG MANAGER V87 — Audit Patch 02

> **Koreksi R1 (baseline):** default Glass untuk instalasi baru dikembalikan ke konfigurasi performa V87 original
> (`glassPerformanceMode = true`, `glassTintPercent = 100`, `glassBlurRadius = 22`, gradient asli). Preferensi yang sudah
> tersimpan tidak pernah berubah. Bagian Glass di bawah ini menjelaskan kondisi Patch 02 sebelum koreksi.
> Ketentuan UI4 test dan backlog hardening: lihat `HARDENING-BACKLOG-V87.md` dan `tests/ui/ui4-fkm-integrated-home-check.sh`.


## Perbaikan diterapkan

1. **Game Restore / MLBB**
   - Daemon menangkap target RESTORE saat sesi profil dimulai, bukan membaca ulang pilihan yang mungkin berubah di tengah sesi.
   - RESTORE kanonis dibaca lebih dahulu; SYS lama hanya menjadi fallback kompatibilitas.
   - Setelah `mode.sh` dijalankan, daemon memeriksa ulang `current_mode` sebelum menganggap pemulihan berhasil dan mengirim toast.
   - Log mencatat RESTORE, SYS, target sesi, dan mode hasil commit untuk mendiagnosis kasus toast Balanced yang tidak sesuai.
   - Perubahan diterapkan ke `gamed.sh` dan `gamed.pre-shim.sh`.

2. **CPU Current per cluster**
   - ROG backend sebelumnya menampilkan current Little/Big/Prime langsung dari `policy*/scaling_cur_freq`.
   - Sekarang current cluster dihitung dari rata-rata pembacaan `cpuN/cpufreq/scaling_cur_freq` tiap core terkait, fallback ke `cpuinfo_cur_freq`, lalu baru policy node jika per-core tidak tersedia.
   - `scaling_max_freq` tidak pernah dipakai sebagai current. Tidak ada perubahan governor, min/max, atau sysfs tuning.

3. **Liquid/Frosted Glass tuning**
   - Default instalasi baru sekarang mengaktifkan Android window backdrop blur (Android 12+) dan menurunkan tint awal agar permukaan lebih transparan.
   - Radius blur default dinaikkan dan sheen/rim Liquid/Frosted diperkuat.
   - Preferensi Performance mode yang sudah disimpan pengguna tetap dihormati; tidak dipaksa berubah saat update.
   - Batas platform tetap berlaku: Android window blur tidak otomatis memburamkan konten di belakang setiap kartu dalam satu window. Kartu tetap memakai material drawable statis agar scrolling tidak berat.

4. **FPS page**
   - Tidak ada perubahan tambahan: MINIMAL/FULL, CSV export, dan Overlay Quick Position sudah tidak ada pada V87; FULL telemetry tetap diperlukan untuk grafik history.

## Audit FG Estimated Capacity

- V87 memakai `abs(charge_counter) / SOC` dan median 7 sampel + EMA + hysteresis.
- FKM 7.0.48 memakai tiga pembacaan BatteryManager `CHARGE_COUNTER` dan level, merata-ratakannya, lalu memilih kapasitas dengan prioritas fuel gauge, PowerProfile, last learned, dan estimated; hasil dipertahankan dalam cache sampai invalidasi daya.
- Jadi algoritma V87 belum setara FKM. Tidak diubah secara spekulatif pada Patch 02 karena butuh verifikasi sumber BatteryManager, PowerProfile, dan `dumpsys batterystats` pada perangkat vayu.

## Audit Liquid/Frosted Glass

- V87 sudah memiliki Liquid/Frosted styles, sheen, rim, gradient, dan window blur Android 12+.
- Patch 02 memperbaiki default visual untuk instalasi baru: performance blur off, tint 82%, radius blur 28dp, dan sheen lebih jelas.
- Preferensi lama tidak ditimpa. Jika perangkat sudah menyimpan `glass_performance_mode=true`, pengguna masih perlu mematikan Performance mode di Glass Studio untuk mengaktifkan backdrop blur.
- Blur kartu per-card belum diterapkan karena Android tidak menyediakan backdrop blur per View secara langsung; solusi screenshot/bitmap blur berulang berisiko mengganggu responsivitas UI. Jadi hasil visual perlu dicek di perangkat.

## Validasi yang dijalankan

- `sh -n` untuk backend, gamed, dan pre-shim.
- Unit shell test CPU current per-core mean dan fallback policy.
- Source contract checks untuk session restore target, fallback SYS, mode verification, dan diagnostics.
- Tes FC 26/26, FPS parser, Device Faker 42/42, Tuning 64/64, Installer 6/6, Localization lulus pada source V87.
- UI4 audit lama bawaan V87 gagal 5 pemeriksaan karena ekspektasi lama; setelah memakai pemeriksa yang diperbarui oleh Patch 01, hasilnya 20/20 PASS.

## Belum diverifikasi

- Android Gradle build, UI visual/touch, CPU telemetry live, dan restore MLBB di perangkat.
- Tidak ada APK/AIO dibuat dan tidak ada instalasi perangkat.
