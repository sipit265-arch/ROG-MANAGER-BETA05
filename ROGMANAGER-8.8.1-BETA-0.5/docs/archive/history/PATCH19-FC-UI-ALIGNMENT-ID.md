# PATCH19 — Penyelarasan UI Fast Charging dengan AIO backend

## Perubahan source
- Preset FCC diubah menjadi 2500, 3000, 3500, 4000, 4500, 5000, 5500, dan 6000 mA.
- Validasi input hanya menerima 2500–6000 mA dengan langkah 500 mA.
- Kontrol Smart Fast Charging dan Proteksi Suhu kustom dihapus dari UI.
- Rute bridge `fc_smart` dan `fc_thermal` dihapus dari allowlist APK.
- Tampilan status tidak lagi menampilkan Smart FC atau Proteksi Suhu kustom.
- Charge Limit/HOLD/RELEASE dan kapasitas statistik tetap dipertahankan.

## Pengujian
- Source AIO ZIP, DEV22 ZIP, Fast Charging ZIP, dan FKM Core ZIP lolos `unzip -t`.
- Fast Charging Patch17 smoke: 27/27 PASS.
- Fast Charging logic suite: 27/27 PASS.

## Batasan
Ini adalah source patch, bukan APK hasil build. Gradle wrapper dan Android SDK platform 36 tidak tersedia di lingkungan build ini, sehingga APK belum dibuat. Jangan instal sebagai APK sampai source dibangun dan diuji di Termux/Android SDK.
