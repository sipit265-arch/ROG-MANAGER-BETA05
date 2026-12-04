# ROG MANAGER v70 (versionCode 70, 0.3.9-dev50-fps-session)

Base: ROG-MANAGER-V68-SOURCE + perbaikan tombol tema dan FPS record v69 (diganti sesi berbasis daemon).

## Tombol tema
- Berada di dalam baris header (dari v69), bisa diklik.

## FPS Session (sesuai spesifikasi "FPS Recorder & Performance Telemetry")
- Daemon root: assets/fps/fps_daemon.sh, dipasang ke /data/local/tmp/rogmanager_fps dan dijalankan dengan setsid.
- File kontrol: running.flag (loop berjalan selama ada), mode.txt (FULL | MINIMAL), fps.txt.pid (PID daemon).
- Output: fps.txt (1 baris tiap detik), pkg.txt (paket foreground).
  - MINIMAL: "fps"
  - FULL: "fps|cpu_load|gpu_freq|temp|core0:core1:..." (telemetri tiap 4 detik)
  - "bg": game tidak di depan (sesi dijeda). "nofps": game di depan tapi layer FPS belum terbaca.
- Deteksi foreground: dumpsys window (mCurrentFocus), fallback dumpsys activity (topResumedActivity / mResumedActivity), com.android.systemui diabaikan.
- FPS: dumpsys SurfaceFlinger --timestats -enable/-clear saat mulai, -dump tiap detik, -disable saat berhenti.
- Aplikasi membaca fps.txt tiap 1 detik dengan cache 900 ms (satu panggilan su per pembacaan, bukan per frame).
- Statistik sesi: Min, Max, Avg, Stabilitas (% sampel dalam ±10% rata-rata), rata-rata daya (W) dari arus dan tegangan baterai.
- Sampel disimpan sebagai integer x10, maksimal 12.000 sampel.
- Stop: hentikan loop, kill PID, pkill -9 sebagai cadangan, timestats -disable, hapus direktori sementara, lalu simpan CSV dan JSON ke Download (ROG-FPS-yyyyMMdd-HHmmss.csv/.json).
- Tutup aplikasi saat sesi berjalan juga menghentikan daemon.

## Belum ada
- Shizuku/ADB: belum diimplementasikan (perlu dependensi Shizuku dan alur izin). Hanya jalur root.
- Governor CPU tidak ditulis ke fps.txt (format spesifikasi tidak memuatnya).
- Format fps= pada timestats dump dan satuan GPU untuk Mali (ged/gpufreq) belum diverifikasi di perangkat.
- Overlay FPS lama (FpsRecorderService) tetap memanggil timestats sendiri; mematikannya bisa ikut mematikan timestats daemon.
- Belum disamakan dengan TCCM: kode TCCM tidak bisa didekompilasi di sesi ini.
