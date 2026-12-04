# ROG MANAGER V86 Final Audit — Build dan Packaging

Basis: `ROGMANAGER-V85-SOURCE-FIXPACK.zip`, APK V84, dan AIO V64 yang diberikan pengguna.

## Perubahan source
- FPS History: header daftar, WindowInsets status/navigation bars, target tombol detail Back 52dp, OnBackInvokedCallback Android 13+.
- App Profiles: Back dari Profile Actions dan Profile Settings kembali ke daftar; Add Application, ubah mode, dan hapus profil memuat ulang daftar setelah bridge berhasil.
- Restore: `RESTORE` menjadi key kanonis yang dipakai UI/backend/daemon. Nilai `SYS` lama dimigrasikan hanya bila `RESTORE` belum ada; backend tetap menulis alias `SYS` untuk kompatibilitas APK lama.
- Battery: BatteryManager level/counter menjadi fallback setelah sysfs/root. FG estimate memakai median 7 sampel dan smoothing/hysteresis untuk mengurangi lonjakan akibat SOC integer.
- Glass: permukaan Liquid/Frosted diperkuat dengan alpha, highlight, depth gradient, rim, dan elevation; preview mengikuti style aktif. Tidak memakai blur bitmap per frame.

## Versi target
- APK: versionCode `85`, versionName `0.3.9-dev65-v86-final-audit`.
- AIO: V65, module versionCode `441`.

## Build APK di Termux
```bash
cd ~/ROGMANAGER-V85-SOURCE
gradle --no-daemon :app:assembleDebug
```
atau:
```bash
bash build-termux.sh
```
APK keluaran: `/sdcard/Download/rog-manager-v85-v86-final.apk`.

## Buat AIO V65 dari AIO V64 yang diunggah
```bash
cd ~/ROGMANAGER-V85-SOURCE
bash scripts/package-aio-v65.sh \
  /sdcard/Download/rog-manager-v85-v86-final.apk \
  /sdcard/Download/ROG-MANAGER-AIO-V64-KSU-APK84.zip \
  /sdcard/Download/ROG-MANAGER-AIO-V65-KSU-APK85.zip
```
Script menyisipkan APK baru, memperbarui marker `rog-manager.versionCode` menjadi 85 (ZIP V64 yang diunggah masih membawa marker 63), dan menyinkronkan `util.sh`, `backend.sh`, `game_lib.sh`, `gamed.sh`, serta `gamed.pre-shim.sh` ke payload AIO V64. Payload Fast Charging, Device Faker, Toast Helper, thermal, dan komponen lain dipertahankan dari ZIP V64. Karena worker APK pada AIO V64 pernah gagal berkomunikasi dengan Package Manager di perangkat ini, prosedur aman adalah pasang APK V85 terlebih dahulu melalui Canta, verifikasi versionCode 85, lalu pasang AIO V65; worker akan mengenali APK sudah up to date dan melewati instalasi.

## Catatan validasi
- Patch ini source-level. Build Android, signing, dan uji perangkat tetap wajib dijalankan di Termux/POCO X3 Pro.
- Tidak ada pengali dual-cell otomatis. Kapasitas baterai harus mengikuti pembacaan hardware yang benar.
- FG estimate dismoothing; `charge_full`/`charge_full_design` tetap menjadi data learned/design terpisah.
