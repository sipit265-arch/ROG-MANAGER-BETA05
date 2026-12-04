# ROG MANAGER Patch 17 — Fast Charging truthfulness & charge label

## Perubahan
- `own_take()` tidak lagi menganggap nilai node yang kebetulan sama sebagai bukti tulisan/ownership ROG. Jurnal tertunda hanya diselesaikan bila nilai awal sudah tercatat.
- Current Limit hanya `APPLIED` bila node tercatat di `cap.journal`, target journal tepat, dan readback tepat. `cap.active` menunjuk node aktif yang tervalidasi.
- Status baru `KERNEL_LIMITED` dan `PREEXISTING`; keduanya tidak diklaim sebagai `APPLIED`.
- Thermal verification memakai node aktif yang benar-benar dimiliki dan readback tepat.
- Helper chmod sysfs yang tidak digunakan dihapus. Tidak ada chmod, perubahan SELinux, atau toggle `restricted_charging`/`restrict_chg`.
- Label `Charging rapidly` kini memerlukan median daya baterai minimal 7.5 W selain rasio terhadap kemampuan vendor. Arus mA dan daya W tetap merupakan telemetri terpisah.
- Charge Limit HOLD/RELEASE dan konfigurasi pengguna tidak diubah oleh patch ini.

## Batasan verifikasi
- Shell syntax dan manifest integrity dapat diperiksa lokal.
- Gradle/Kotlin build dan uji hardware tetap harus dijalankan di Termux/perangkat pengguna.
- Current Limit/thermal tetap `UNSUPPORTED` bila kernel menolak node yang didukung; patch tidak memaksa akses.

Validasi lokal: shell syntax, manifest integrity, harness ownership, dan kompilasi/uji classifier terisolasi PASS. APK Gradle dan uji perangkat belum dijalankan.
