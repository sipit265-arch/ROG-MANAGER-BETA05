# ROG MANAGER V87 — Hardening Backlog (pekerjaan terpisah, BUKAN bagian Patch 03A)

Dicatat saat persetujuan baseline Patch 01–02. Tidak diimplementasikan di 03A.

## H1 — Fallback RESTORE membaca ulang setting live (gamed.sh, gamed.pre-shim.sh)
- Lokasi: `profile_restore()` → `restore_configured_mode` dipanggil ketika `PROF_RESTORE_TARGET` kosong.
- Dampak: jika RESTORE belum diset saat sesi profil dimulai lalu diubah di tengah sesi, mode pemulihan bisa berbeda dari niat awal sesi.
- Dampak praktis rendah (kasus RESTORE kosong jarang), tetapi bertentangan dengan tujuan "capture at session start".
- Rencana: saat sesi dimulai, selalu simpan hasil resolve (termasuk fallback PROF_BASE) sebagai target tunggal; jangan membaca ulang setting selama sesi berjalan.
- Tes yang perlu: runtime test dengan `PROF_RESTORE_TARGET=""` dan setting berubah di tengah sesi.

## H2 — Verifikasi tanda tangan APK dapat dilewati (scripts/package-aio-v66.sh)
- Lokasi: blok `if command -v apksigner` → jika tidak tersedia hanya `echo PERINGATAN` lalu lanjut.
- Komentar di skrip menyebut "Fail closed", sehingga tidak konsisten dengan perilaku ini.
- Rencana: jika apksigner tidak tersedia, gagal kecuali pengguna mengatur opt-out eksplisit (mis. `ROG_ALLOW_UNSIGNED_CHECK=1`), dan opt-out itu dicatat di output.

## H3 — Base AIO masih V64 dengan penggantian payload
- Packager memakai ZIP AIO V64 sebagai dasar; belum ada build AIO penuh dari source V87.
- Dicatat juga di laporan Patch 02. Tidak diubah di sini.

## H4 — Keputusan sumber zRAM (PENDING pemilik)
- DEV39: `mm_stat` + `disksize`. V87: `/proc/swaps`. Tes UI4 saat ini menerima keduanya.
- Perlu keputusan: pertahankan `/proc/swaps` dan perbarui spesifikasi, atau kembali ke `mm_stat`.

## H5 — Biaya pembacaan CPU per-core (backend.sh)
- `cluster_cur_mhz` membaca hingga dua node per core melalui subshell. Frekuensi pemanggilan dari app belum diverifikasi, termasuk apakah berjalan di main thread.

## H6 — Build APK V87 yang valid belum ada
- Fixpack di arsip adalah build V85 (dev64). Packaging AIO memerlukan APK baru dari source V87 yang sudah dipatch, dibuat di Termux.
