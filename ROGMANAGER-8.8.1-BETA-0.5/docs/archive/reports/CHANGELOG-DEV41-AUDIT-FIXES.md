# DEV41 (versionCode 61, 0.3.9-dev41-ui4-glass-lite) — perbaikan dari audit v60

Perubahan hanya pada 3 file Kotlin dan 1 file build. Tidak ada perubahan pada payload/modul root, konfigurasi kernel, sysfs, atau GPU governor.

## Dashboard
- Kartu zRAM selalu menampilkan Total dan Used. Nilai yang belum terbaca ditampilkan "Unavailable", kartu tidak lagi hilang.
- CPU: "Current freq" = scaling_cur_freq; "Max freq" = scaling_max_freq (batas aktif dari mode ROG); "Hardware Max (info)" = cpuinfo_max_freq hanya sebagai informasi tambahan.
- Frekuensi yang tidak terbaca ditampilkan "—", bukan 0 MHz.
- Suhu CPU memakai zona terpanas (sebelumnya zona terakhir).
- Snapshot dashboard: bila pembacaan root timeout atau gagal, nilai terakhir yang lengkap dipertahankan (sebelumnya seluruh kartu kosong sesaat).
- GLES (dumpsys SurfaceFlinger) hanya dicoba sekali. Flag `glesReadAttempted` terpisah dari nilai cache; setelah percobaan yang mencapai end marker, perintah dumpsys tidak dijalankan lagi walaupun hasilnya kosong.
- Snapshot dashboard valid hanya bila marker `end=1` diterima dan data CPU tersedia. Marker dicetak setelah perintah GLES (bila masih dicoba) dan setelah perintah lain selesai.
- Kartu dibangun dulu, signature disimpan setelah berhasil (render yang gagal dicoba ulang).

## Loop UI
- Setiap langkah refresh diisolasi dengan try/catch dan jadwal ulang selalu dilakukan, sehingga satu kegagalan tidak menghentikan pembaruan UI.

## Battery
- Sensor baterai: freshness per field. Setiap field punya timestamp sendiri, diperbarui hanya saat field itu benar-benar terbaca. Nilai lama hilang 10 detik setelah terakhir berhasil dibaca, bukan 10 detik setelah snapshot parsial terakhir.
- Hasil kosong tidak di-cache; pembacaan berikutnya langsung dicoba lagi.
- Fallback root dibatasi satu kali per 15 detik.

## ROG Switcher dan Root Engine
- Snapshot root TIDAK lagi menjalankan backend ROG. Setiap pemanggilan `rog/backend.sh` (termasuk `status` dan `version`) menjalankan `game_ensure_data` di level atas, yang dapat menulis ulang `current_mode` ke balance.
- Kesiapan ROG adalah pemeriksaan statis dan read-only: file ada dan lolos `sh -n`.
- Target mode dibaca mentah dari `config/current_mode` tanpa default. Nilai hilang atau tidak valid ditampilkan sebagai "Not committed".
- Kondisi aktual CPU dan GPU diambil dari pembacaan sysfs pada snapshot dashboard, bukan dari backend.
- Hasil apply dibaca dari `config/tuning/last_apply.log`, `config/tuning/last_apply_detail.log`, dan `config/manual/last_apply_mode.log`.
- Bila hasil apply mengandung ERR, LIMITED, atau fail, target ditandai "Not confirmed".
- Setelah perpindahan mode, dashboard dibaca ulang melalui jalur yang tidak boleh terlewat.
- Pembacaan dashboard tidak pernah berjalan dua kali bersamaan: satu worker, dan permintaan yang datang saat worker berjalan dijadwalkan ulang setelahnya.

## Fast Charging (pembacaan status, tanpa perubahan perilaku)
- Snapshot tetap memanggil `fc/backend.sh status` dan `applied` seperti v60, karena kartu Fast Charging membutuhkannya.
- Audit jalur eksekusi: kedua branch hanya membaca sysfs dan file state. Fungsi yang dipanggil (get_conf, daemon_alive, full_mah, range_fields, cl_fields, resume_lvl, effective_limit, own_ent, reason_has, reasons_list) tidak menulis apa pun.
- Efek samping yang tersisa: `mkdir -p` pada direktori `CONF_DIR` dan `REASONS` di level atas. Keduanya idempotent dan tidak mengubah konfigurasi atau perilaku Fast Charging.
- Tidak ada perubahan pada file FC.

## Dashboard: validitas snapshot
- Snapshot root dianggap valid hanya bila skrip mencapai marker `end=1` dan mengembalikan data CPU.
- Hanya snapshot valid yang menggantikan data terakhir. Snapshot parsial tidak pernah menimpanya.
- Data terakhir yang valid dipakai paling lama 10 detik.

## Catatan
- Build (assembleDebug) belum diverifikasi di lingkungan pengembangan ini; lihat laporan.
