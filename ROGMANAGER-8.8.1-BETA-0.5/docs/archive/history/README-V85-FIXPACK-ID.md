# ROG MANAGER V85 Fixpack — Source dan build Termux

Basis yang digunakan: source V83 FPS History Viewer + payload AIO V63 yang tersedia pada sesi ini. Ini adalah source fixpack berbasis V83, bukan klaim bahwa arsip V85 lama sudah ada.

## Perbaikan source yang disiapkan

- FPS bubble: compact default (status dot + FPS), tap untuk expand, auto-collapse 3 detik, drag threshold memakai Android `scaledTouchSlop`, timer dibatalkan saat gesture dan dijadwalkan ulang setelah drag.
- FPS X: menyelesaikan/menyimpan sesi, membersihkan target, mengirim SIGTERM ke daemon dan mengandalkan trap daemon untuk `timestats -disable`; cleanup defensif tetap ada.
- History Viewer: daftar vertikal maksimal 7 sesi, ikon aplikasi 42dp, metadata, long-press delete, broadcast refresh, detail dua tingkat dan tombol Back. Tombol share/save memakai vector Android.
- CPU multi-series graph: satu label endpoint berupa nilai rata-rata core, bukan delapan label yang bertumpuk.
- Battery notification current: prioritas sysfs `current_now`, Android `BATTERY_PROPERTY_CURRENT_NOW`, lalu sysfs `current_avg`; nilai nol valid tetap ditampilkan `0 mA`.
- Charging status: hanya status Android (Charging, Discharging, Not charging, Full, Unknown); label slow/rapid dan algoritmanya dihapus.
- Charge-limit: halaman utama membaca status hold dari cache yang ditulis worker BatteryMonitorService, tanpa polling root pada main thread.
- First Launch Setup: menawarkan persetujuan `su` melalui KSU/KSU Next/APatch/Magisk, memverifikasi UID root, dan tetap mengizinkan mode terbatas bila ditolak; izin notifikasi Android diminta terpisah.
- Header: menampilkan versi modul dari `module.prop` dan versi APK dari PackageInfo; jika tidak terbaca akan menampilkan Unknown.
- Glass Studio: menambahkan mode SOLID di samping LIQUID dan FROSTED, tanpa menghapus palet/pengaturan sebelumnya.
- Toast Helper: seluruh entry path shared library memuat applet BusyBox/Toybox; broadcast diarahkan ke receiver foreground, output broadcast dicatat di `gamed.log` agar tidak lagi dianggap sukses tanpa hasil.

## Batas audit yang harus diuji di perangkat

- Toast Helper APK hanya tersedia sebagai binary di AIO V63; source Kotlin/manifest Toast Helper tidak tersedia. Broadcast acceptance bukan bukti toast benar-benar terlihat. Jalankan tes device di bawah dan periksa `/data/adb/rogbattery/rog/config/gamed.log`.
- Perubahan root setup perlu tes persetujuan/penolakan di KSU Next dan Magisk bila tersedia.
- Charge-limit cache bergantung pada BatteryMonitorService aktif dan membaca backend.
- FPS daemon cleanup harus diuji saat X ditekan ketika sedang merekam.
- Glass modes dan seluruh UI harus dicek visual pada POCO X3 Pro Android 16.
- Tidak ada build Android yang dijalankan di lingkungan penyusunan ini karena Android SDK/Gradle tidak tersedia di sini. Build dilakukan di Termux.

## Build APK di Termux

Toolchain yang pernah berhasil pada perangkat: Java 21.0.13, Gradle 9.8.2, Android SDK Platform 36 di `$HOME/android-sdk`.

```bash
termux-setup-storage
pkg install -y unzip zip
cd ~/storage/downloads
unzip -oq ROGMANAGER-V85-SOURCE-FIXPACK.zip -d ~/
cd ~/ROGMANAGER-V85-SOURCE
java -version
gradle --version
ls "$HOME/android-sdk/platforms/android-36/android.jar"
bash build-termux.sh
```

APK keluaran:

`/sdcard/Download/rog-manager-v84-v85-fixpack.apk`

## Verifikasi APK

```bash
apkanalyzer manifest application-id /sdcard/Download/rog-manager-v84-v85-fixpack.apk
apkanalyzer manifest version-code /sdcard/Download/rog-manager-v84-v85-fixpack.apk
apkanalyzer manifest version-name /sdcard/Download/rog-manager-v84-v85-fixpack.apk
apksigner verify --verbose /sdcard/Download/rog-manager-v84-v85-fixpack.apk
sha256sum /sdcard/Download/rog-manager-v84-v85-fixpack.apk
```

Expected package: `com.kynos88.rogbattery`; versionCode: `84`; versionName: `0.3.9-dev64-v85-fixpack`.

## Buat AIO V64 dengan APK baru

Simpan AIO V63 ZIP di `/sdcard/Download/ROG-MANAGER-AIO-V63-KSU-APK63.zip`, lalu jalankan:

```bash
cd ~/ROGMANAGER-V85-SOURCE
bash scripts/package-aio-v64.sh \
  /sdcard/Download/rog-manager-v84-v85-fixpack.apk \
  /sdcard/Download/ROG-MANAGER-AIO-V63-KSU-APK63.zip \
  /sdcard/Download/ROG-MANAGER-AIO-V64-KSU-APK84.zip
```

Script mengganti APK di `rog-manager.apk`, menyinkronkan empat skrip Toast/runtime yang diperbaiki (`util.sh`, `game_lib.sh`, `gamed.sh`, `gamed.pre-shim.sh`), memperbarui root `module.prop` ke V64/versionCode 440, dan menyederhanakan description. Payload Fast Charging, Device Faker, Toast Helper APK, thermal, daemon, dan konfigurasi lain tetap berasal dari AIO V63 tanpa dihapus.

## Tes Toast Helper di perangkat (setelah AIO V64 terpasang)

1. Pastikan profil aplikasi memiliki `TOAST=1` dan Toast Helper package aktif.
2. Pindah dari satu aplikasi yang punya profil ke aplikasi lain.
3. Periksa log:

```bash
su -c 'tail -n 80 /data/adb/rogbattery/rog/config/gamed.log'
su -c 'pm path com.kynos88.rogtoast'
su -c 'dumpsys package com.kynos88.rogtoast | grep -A 8 -E "Receivers|ToastReceiver"'
su -c 'appops get com.kynos88.rogtoast SYSTEM_ALERT_WINDOW'
```

Cari `TOAST_BROADCAST_OK`. Jika log menunjukkan broadcast berhasil tetapi toast tidak muncul, masalah berada di sisi receiver/Helper APK dan memerlukan source Helper atau log runtime lebih lanjut; jangan menyatakan Toast sudah beres hanya dari log broadcast.

## Instalasi

Belum ada perintah instalasi otomatis. Setelah APK diverifikasi dan pengguna menyetujui, gunakan prosedur instalasi yang sudah terbukti:

```bash
su -c "cp /sdcard/Download/rog-manager-v84-v85-fixpack.apk /data/local/tmp/rog-manager-v84-v85-fixpack.apk"
su -c "chmod 644 /data/local/tmp/rog-manager-v84-v85-fixpack.apk"
su -c "pm install -r /data/local/tmp/rog-manager-v84-v85-fixpack.apk"
```
