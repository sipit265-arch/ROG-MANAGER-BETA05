ROG MANAGER AIO — 8.8.1 Beta-0.4

- Module ID: rog_manager_aio
- Module versionCode: 460
- APK package: com.kynos88.rog, versionCode 891, versionName 8.8.1 Beta-0.5
- ROG engine versionCode: 440
- STAGE_VERSION: 33
- FC_PAYLOAD_VERSION: 33

AIO mengelola payload ROG dan FC sebagai satu pemilik daemon. FC OFF tetap default; semua node yang diubah dicatat dalam ownership journal. Saat uninstall, restore wajib selesai sebelum APK atau marker kepemilikan dibersihkan. Jika gagal, persistent recovery hook dipasang dan uninstall APK ditunda.

APK baru dipasang dan diverifikasi terlebih dahulu. Package lama com.kynos88.rogbattery tidak akan dihapus jika APK baru hilang, PackageManager belum siap, instalasi gagal, verifikasi gagal, atau proses package lama masih aktif.

Paket AIO hasil packaging harus dibangun dari source dan APK Beta-0.4 yang cocok. Source ZIP ini sendiri bukan modul flashable.
