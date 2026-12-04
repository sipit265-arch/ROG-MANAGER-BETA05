# ROG MANAGER 0.3.9-dev36-dashboard-fab (versionCode 53)

Basis: FKM 7.0.48 JADX audit (AUDIT-FKM-7.0.48-JADX-v2.md, decompiled resources).

## Ditambahkan
- FAB "⌁ LIVE MONITOR" di Dashboard, meniru FAB "Live monitor" FKM:
  - Bukti FKM: `activity_main_.xml` memakai ExtendedFloatingActionButton id `fab`, elevation 16dp, wrap_content,
    anchor `app_bar`, anchorGravity center_horizontal, awalnya invisible. `Dashboard.Q()` (resume) memasang
    teks "Live monitor" + ikon, menampilkan (extend), dan memasang listener ke SystemMonitorActivity.
    Saat pause, FAB disembunyikan (shrink) dan listener dihapus.
  - ROG: FAB melayang di overlay (FrameLayout di atas root), menempel di tepi bawah header dan berpusat horizontal.
    Padding atas halaman Dashboard ditambah 32dp agar FAB tidak menutupi judul atau kartu pertama.
  - Tampil hanya saat tab DASHBOARD dipilih (selectPage). Di tab lain, FAB disembunyikan.
  - Animasi fade + skala 180 ms (tampil) dan 120 ms (sembunyi). Ripple standar. Layout tidak bergeser.
  - Tap berulang diabaikan dalam 600 ms (cegah membuka halaman dua kali).
- Tombol Back dari Live Monitor yang dibuka dari Dashboard (FAB atau kartu CPU/GPU) kembali ke Dashboard
  dengan posisi scroll yang tersimpan. Jika Live Monitor dibuka dari tab bar, perilaku Back tidak berubah.
- Satu jalur navigasi: `openLiveMonitorFromDashboard(index)` (tidak membuat Activity baru).

## Diubah
- Kartu CPU dan GPU memakai `openLiveMonitorFromDashboard` (menyimpan posisi scroll).
- renderDashboard: nilai hanya ditampilkan jika terbaca. Baris yang tidak terbaca dihilangkan (tidak lagi
  "—" atau "Unavailable"). Cluster hanya yang terdeteksi. Bagian zRAM hanya muncul jika kedua nilai terbaca.
- Dihapus: "Vendor: Qualcomm" dan "Renderer: Adreno 640" yang tertulis tetap (tidak dibaca dari perangkat).
- Dihapus: "Little/Big/Prime cluster max freq" tetap. Diganti baris per cluster yang terdeteksi.
- Remaining time: tidak ditampilkan, karena tidak ada sumber data yang tervalidasi.

## Tidak ditambahkan (dengan alasan)
- Auto-hide FAB saat scroll: FKM tidak memiliki listener scroll di Dashboard (dicek di Dashboard.java).
  FKM menyembunyikan FAB lewat BottomSheetBehavior (c3/t.java). ROG tidak memiliki bottom sheet tersebut.
- CPU Manager dan SoC Tunables: tidak ada di ROG MANAGER, dan membuatnya berarti menulis sysfs (dilarang).

## Tidak diubah
- Payload, installer, AIO, dan root engine. Tidak ada operasi tulis ke sysfs/procfs.
- Enam tab utama, Battery Monitor, Charging, ROG, FPS, Live Monitor.
- versionCode tetap 53 (keputusan label dan versionCode masih menunggu Anda).
