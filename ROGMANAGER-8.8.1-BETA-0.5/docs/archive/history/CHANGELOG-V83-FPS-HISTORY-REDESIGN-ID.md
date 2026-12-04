# V83 — FPS History Viewer Redesign

- Mempertahankan semua perubahan V81 Glass Studio dan V82 FPS audit.
- Filter sampel FPS di atas refresh rate layar + 5 dan tick <500 ms.
- 5%/1%/0.1% Low dihitung sebagai rata-rata sampel positif terendah dengan ceil(percentile × count).
- History Viewer: selector sesi horizontal, satu report terpilih di ScrollView, header game/resolusi/share/save, grid ringkasan 2×4, dan lima kartu grafik Canvas terpisah.
- CPU frequency ditampilkan sebagai delapan seri core; sensor yang tidak tersedia disembunyikan.
- Save/Share merender seluruh report container. Riwayat lama tetap disimpan tanpa migrasi destruktif.

Build dan uji perangkat masih diperlukan.
