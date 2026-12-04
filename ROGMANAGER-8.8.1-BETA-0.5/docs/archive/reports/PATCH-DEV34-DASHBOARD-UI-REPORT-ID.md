# ROG MANAGER DEV34 — UI, Dashboard, Toast & Device Faker patch

## Perubahan source

1. Header diringkas menjadi panel sederhana; logo artwork lama diganti ikon launcher aplikasi pada slot 48dp.
2. Kartu dan heading diringkas (padding kartu 14dp, judul halaman 24sp).
3. Tab Dashboard baru ditambahkan tanpa menghapus tab Home, Charging, ROG, atau FPS.
4. Dashboard membaca telemetri di worker terpisah dengan interval 5 detik; UI hanya menerapkan snapshot jika nilainya berubah.
5. Dashboard mencakup baterai/arus/rata-rata arus/suhu baterai, daftar proses dan elapsed time, CPU0–CPU7 dengan cluster/frekuensi/load/governor/rentang, RAM/ZRAM, GPU load/frekuensi/governor/rentang, suhu CPU/GPU, dan info perangkat.
6. Data yang tidak diekspos kernel ditampilkan sebagai tanda belum tersedia; tidak memakai angka contoh atau refresh rate layar sebagai FPS.
7. Toast auto-profile sekarang mengirim status “Switching…” sebelum preset CPU/GPU diterapkan; jika penerapan gagal, dikirim toast gagal. Ini mengurangi jeda yang dirasakan tanpa menyatakan mode sukses sebelum verifikasi.
8. Device Faker backend sekarang meneruskan record `app=` selain `appcustom=` dan `appprofile=`. UI mengubah profile ID menjadi nama model dan memuat ulang daftar setelah Add, Force Stop, atau Delete.
9. Sheet toolkit lama ditutup sebelum sheet baru dibuka agar refresh tidak menumpuk dialog.
10. FPS foreground detection memprioritaskan focused window (sejalan dengan pendekatan TCCM), lalu fallback ke resumed activity. Jika TimeStats tidak memberi layer, service mencoba field `fps:` pada layer SurfaceFlinger milik package foreground.
11. Localization map ditambah untuk label UI utama dan dashboard.
12. Version bumped ke versionCode 49 / `0.3.9-dev34-dashboard` agar APK baru tidak dianggap sama dengan REV6 versionCode 48.

## Validasi yang dilakukan

- `DeviceDashboardReader.kt` dan `FpsTimeStatsParser.kt` berhasil dikompilasi dengan kotlinc.
- Semua shell payload di bawah `app/src/main/assets/payload` lolos `sh -n`.
- `gamed.sh` dan `backend.sh` lolos pemeriksaan sintaks setelah perubahan.

## Batasan build

APK Android belum dibangun di lingkungan ini karena Android SDK platform 36 dan Gradle Android plugin tidak tersedia. Source patch ini harus dibangun di Termux menggunakan `bash build-termux.sh`. Belum dilakukan instalasi atau reboot perangkat. Bundle AIO tidak saya klaim final karena harus menerima APK DEV34 hasil build, bukan APK REV6 lama.

## Catatan akurasi dashboard

- CPU load dihitung dari selisih `/proc/stat` antar-sampel; nilai pertama belum tersedia sampai sampel berikutnya.
- GPU load hanya muncul jika kernel vayu mengekspos node KGSL load yang dikenali.
- Running process uptime memakai elapsed time dari `ps`; bukan riwayat pemakaian aplikasi Android.
- RAM/ZRAM dan frekuensi memakai node kernel yang tersedia. Node yang tidak tersedia ditampilkan `—`.
