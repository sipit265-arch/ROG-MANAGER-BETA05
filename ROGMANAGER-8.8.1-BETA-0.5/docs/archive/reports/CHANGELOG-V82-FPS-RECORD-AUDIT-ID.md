# ROG MANAGER V82 — FPS Record Audit & P5 Correction

Basis: V81 source `0.3.9-dev61-liquid-frosted-glass`.
Version: `versionCode=82`, `versionName=0.3.9-dev62-fps-p5-audit-glass`.

## Temuan audit dan perbaikan

1. **P5 sebelumnya bukan percentile P5.** Implementasi lama merata-ratakan 5% sampel FPS terendah. Sekarang P5/P1/P0.1 menggunakan nearest-rank percentile yang konsisten. Nilai rata-rata ekor terendah tetap disimpan sebagai `low5Mean`, `low1Mean`, dan `low01Mean` agar perbandingan metode tidak hilang.
2. **Parser membagi blok layer pada `displayRefreshRate`.** Pada format dump yang menempatkan `layerName` sebelum field itu, data layer berikutnya bisa tertempel ke layer sebelumnya. Pemisahan sekarang dimulai pada setiap `layerName`.
3. **Pemilihan layer terlalu mengutamakan nama SurfaceView.** Nama SurfaceView/BLAST sekarang hanya tie-breaker. Pemilihan utama berdasarkan `totalFrames` tertinggi dalam jendela capture, lalu `averageFPS` dan jumlah sampel histogram; paket tetap harus cocok persis.
4. **Counter yang tidak ada dianggap nol.** Field numerik yang tidak ditemukan sekarang memakai sentinel `-1`. Frame stats tidak akan menganggap counter yang hilang sebagai nol yang valid.
5. **Histogram frame-time.** Menambahkan `frameP5Low` berdasarkan 5% frame dengan interval present-to-present terlama, jika histogram memiliki setidaknya 20 sampel. P1/P0.1 frame-time tetap tersedia dengan batas sampel yang sesuai.
6. **Fallback FPS daemon.** Jika `averageFPS` tidak tersedia, fallback `totalFrames/(statsEnd-statsStart)` menormalkan timestamp yang umum dalam nanodetik atau milidetik sebelum menghitung laju. Jika durasi tidak masuk akal, status tetap `nofps`.

## Kompatibilitas dan perlindungan data

- Riwayat lama tidak dimigrasi ulang atau dihapus; field baru hanya ditambahkan pada sesi baru.
- Batas maksimal tujuh sesi, export CSV, grafik, overlay, dan lifecycle daemon dipertahankan.
- V81 Liquid Glass/Frosted Glass, setting persist, preview Apply/Cancel, Battery Card satu desimal, serta ringkasan CPU/GPU tetap menjadi basis dan tidak diubah.
- Tidak mengubah ROG Switcher, Fast Charging, Device Faker, Toast Helper, battery monitor, konfigurasi kernel, atau governor GPU.

## Validasi yang dilakukan

- `sh -n app/src/main/assets/fps/fps_daemon.sh`: PASS.
- `FpsTimeStatsParser.kt` standalone Kotlin compile: PASS.
- Synthetic parser test: pemisahan 3 layer, pencocokan paket persis, pemilihan layer berdasarkan frame count, counter, dan histogram P5: PASS.
- ZIP integrity dan source static checks: dijalankan sebelum paket sumber diserahkan.

## Belum diverifikasi

- Belum ada Gradle/Android SDK build di lingkungan ini, jadi APK V82 belum dibuat.
- Belum ada pengujian runtime di POCO X3 Pro atau perbandingan ulang dengan TCCM pada sesi identik.
- P5 baru sekarang memiliki definisi percentile nearest-rank; untuk memastikan angka identik dengan TCCM, diperlukan rekaman berdampingan dengan durasi, game, refresh rate, dan kondisi yang sama.
