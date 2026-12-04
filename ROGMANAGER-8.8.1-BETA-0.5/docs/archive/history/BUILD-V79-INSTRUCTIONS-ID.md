# Build ROG MANAGER v79 di Termux

1. Ekstrak `ROGMANAGER-V79-FPS-RECORDER-HISTORY-SOURCE.zip` ke folder kerja.
2. Masuk ke direktori project yang berisi `settings.gradle.kts`.
3. Jalankan `gradle --version` untuk memastikan Gradle tersedia.
4. Jalankan `gradle assembleDebug 2>&1 | tee build-v79.log`.
5. Jika build berhasil, APK debug berada di `app/build/outputs/apk/debug/app-debug.apk`.
6. Jangan instal dulu jika build mengeluarkan warning/error yang belum diperiksa. Kirim `build-v79.log` untuk audit lanjutan.

V79 ini paket source, bukan APK. Build penuh dan uji perangkat belum dilakukan pada mesin penyusunan source. Source V76 yang sedang terpasang tidak perlu dihapus; jangan menghapus data aplikasi.
