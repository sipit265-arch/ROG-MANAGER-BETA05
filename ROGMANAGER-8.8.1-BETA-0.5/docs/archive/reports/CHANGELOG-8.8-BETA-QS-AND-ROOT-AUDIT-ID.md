# ROG MANAGER 8.8 Beta — Audit QS dan Perbaikan Source

## Basis
`ROGMANAGER-8.8-BETA-SOURCE-FIXED.zip` (29 November 2026), dibandingkan dengan AIO ZIP dan APK yang dilampirkan.

## Temuan Quick Settings / Themes
- `MainActivity.kt::showGlassStudio()` hanya mengedit preferensi lokal `rog_ui`, memilih palette/backdrop, mengatur efek blur/material, menyimpan preferensi, lalu menjalankan `recreate()`.
- Tidak ditemukan `wm density`, `wm size`, penulisan `display_density`/`font_scale`, perintah `cmd overlay`, atau mutasi overlay SystemUI pada source aplikasi dan payload AIO yang diaudit.
- AIO yang diperiksa tidak memuat resource overlay Quick Settings/SystemUI.
- Screenshot menunjukkan panel QS yang sempit/terpusat, tetapi source yang tersedia tidak memiliki kontrol atas layout SystemUI tersebut. Tidak dibuat patch spekulatif yang mengubah DPI atau overlay global.

## Perbaikan source
1. Root initial-check: stdout proses `su` diarahkan ke file cache melalui `redirectOutput(rootOutput)`, bukan dibiarkan pada pipe sampai `waitFor()` selesai. Output dibaca setelah proses selesai dan file sementara dihapus.
2. Mengoreksi komentar ROG Toolkit agar hanya menyebut APP PROFILES dan DEVICE FAKER, sesuai kartu yang benar-benar dibuat.
3. Menambahkan `tests/glass/run-qs-isolation-audit.sh` untuk menjaga agar Glass Studio tidak menambah perintah mutasi display/overlay global.
4. Menambahkan `tests/installer/root-check-output-audit.sh` untuk menjaga mekanisme output root-check.
5. Memperbarui `tests/v891-merge-regression.sh` yang masih mengharapkan versionCode 95 dan script AIO V66/versionCode 444, padahal proyek ini versionCode APK 880 dan AIO module versionCode 450. Test wallpaper juga diperbarui untuk memeriksa perilaku palette reset yang benar-benar ada di source.
6. Membersihkan direktori build/cache Gradle dari arsip source hasil perbaikan agar tidak membawa generated intermediate lama.

## Sinkronisasi AIO
- Payload ROG dan FC yang dibandingkan pada source dan AIO cocok; perbedaan metadata ROG `module.prop` pada AIO lama adalah spasi ekstra dalam description.
- Script `package-aio-hotfix14.sh` menyalin payload canonical dan template `module.prop`, tetapi membutuhkan APK baru hasil build. Tidak dibuat AIO final dengan APK lama.

## Batasan
- Bug ukuran QS belum terbukti berasal dari ROG MANAGER/AIO ini. Diperlukan identifikasi tema/overlay ROM atau modul eksternal yang diterapkan saat QS mengecil.
- Build APK dan packaging AIO belum dijalankan karena Gradle dan Android SDK tidak tersedia di lingkungan ini.
- Uji visual POCO X3 Pro belum dilakukan.
