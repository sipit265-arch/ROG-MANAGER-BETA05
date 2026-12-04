> **Catatan versi:** Dokumen ini merupakan laporan historis DEV7.2. Untuk implementasi dan pengujian Fast Charging terkini, gunakan `PATCH17-DEV22-FC-FIX-ID.md` dan `tests/fc/run-patch17-smoke.sh`.

# Laporan validasi Patch 17

- `sh -n` pada `fc/backend.sh`: PASS.
- `sha256sum -c` pada manifest FC (`backend.sh`, `service.sh`): PASS.
- Harness shell ownership: PASS — nilai kernel yang sudah lebih rendah tidak menghasilkan APPLIED/journal/cap.active palsu.
- Harness shell ownership: PASS — nilai yang berhasil ditulis harus memiliki journal `nilai_awal|target`, readback tepat, dan `cap.active`.
- Kompilasi Kotlin terisolasi `ChargeSpeedClassifier.kt` dengan stub `BatteryManager`: PASS.
- Uji classifier: 1.34 W menghasilkan `SLOWLY`; 11.8 W dengan kemampuan vendor 15.12 W menghasilkan `RAPIDLY`.
- Gradle APK build: NOT RUN — lingkungan ini tidak memiliki Android SDK/platform android-36 maupun Gradle Android toolchain. Jalankan `bash build-termux.sh` di Termux pengguna.
- Uji perangkat Current Limit/Thermal: NOT RUN — membutuhkan readback langsung di POCO; patch tidak memaksa node yang ditolak.
