# ROG MANAGER v76 — UI / CPU / ROG audit

## Perbaikan berdasarkan temuan perangkat

1. **Kartu CPU:** frekuensi aktual tiap core tetap ditampilkan dalam grid seperti FKM. Baris `Little/Big/Prime Current freq` yang mengulang frekuensi grid dihapus. Baris `Little/Big/Prime Max freq` tetap ditampilkan sebagai batas aktif dari `scaling_max_freq`; `Hardware Max (info)` tetap terpisah.
2. **ROG mode selector:** mode yang dikomit oleh backend (`current_mode`) diberi tanda centang, latar terpilih, dan elevasi. Mode lain tetap tampak tidak aktif. Tidak menandai mode sebagai aktif jika `current_mode` invalid/tidak tersedia.
3. **Fast Charging measured:** baris `FC daemon: RUNNING/STOPPED` dihapus dari kartu.
4. **Sumber pengukuran disatukan:** status, arus, tegangan, daya hasil hitung, dan suhu baterai pada kartu measured memakai snapshot `BatterySensorReader` yang sama. `fc_temp_c` backend terpisah tidak lagi dipakai untuk suhu kartu. Fallback `BatteryManager` synchronous di UI untuk arus dihapus.
5. **ROG temperature:** suhu baterai/CPU/GPU di kartu Active Performance Profile memakai snapshot `BatterySensorReader` yang juga menjadi sumber notifikasi, dengan fallback dashboard hanya bila sensor snapshot belum tersedia.
6. **App Profiles settings:** setelah perubahan Automatic profiles, Default app mode, Mode change toast, atau Restore mode, lembar App Profiles dibuka ulang setelah konfirmasi agar nilai baru langsung terlihat tanpa kembali ke halaman utama.
7. **Theme chip:** tombol tema diturunkan 6dp pada header.

## Batas verifikasi

- Audit dan patch dilakukan pada source v75.
- Belum dilakukan build Android penuh atau pengujian perangkat karena Android SDK / Gradle Android plugin tidak tersedia di lingkungan audit ini.
- Tidak ada perubahan pada modul KernelSU, konfigurasi kernel, atau backend tuning ROG.
