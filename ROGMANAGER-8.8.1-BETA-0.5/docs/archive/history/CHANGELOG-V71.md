# ROG MANAGER v71 (versionCode 71, 0.3.9-dev51-fps-tccm)

Base: v70. FPS session disamakan dengan spesifikasi TCCM (hasil dekompilasi).

## Siklus hidup daemon
- Daemon (assets/fps/fps_daemon.sh) dijalankan sekali dengan setsid, lalu standby tanpa dumpsys sampai ada target_pkg.txt.
- Start: pastikan daemon hidup (cek PID di fps.txt.pid), deteksi paket fokus (mFocusedApp, abaikan systemui), tulis target_pkg.txt, mulai polling 1000 ms dengan cache 900 ms.
- Stop: hanya hapus target_pkg.txt dan hentikan polling. Daemon TIDAK dimatikan dan timestats TIDAK dimatikan.
- onDestroy (tutup total, bukan rotasi/recreate): kill PID lalu pkill -9 cadangan, daemon mematikan timestats saat menerima TERM, lalu direktori dihapus.
- UI dan overlay tidak lagi memanggil dumpsys --timestats secara langsung. Hanya daemon.
- Tombol tema diblokir saat sesi berjalan (recreate akan menghentikan sesi).

## Format baris daemon
- MINIMAL: status. FULL: status|cpuTemp|gpuFreq|socTemp|core0:core1:...
- status: FPS (1 desimal), bg (paket bukan fokus, auto-pause), nofps (paket fokus, layer belum ada).
- Telemetri diperbarui tiap 4 tick. Di antara itu nilai terakhir diulang di sisi aplikasi.
- Per detik clear timestats setelah dump (jendela 1 detik). Perlu verifikasi di perangkat.

## Pencatatan
- Detik dengan status bg atau fps <= 0 dilewati.
- Maksimal 12.000 sampel per sesi.
- Watt = |(voltage mV / 1000) * (current uA / 1000000)|, dirata-rata dari detik valid.
- Suhu baterai dari ACTION_BATTERY_CHANGED / 10.

## Skema JSON (sesuai spesifikasi)
pkg, startMs, endMs, w, h, fps, stepMs, max, min, avg, var, varSample, std, p5, tmin, tmax, tavg, tpoints, temps, cpuTemps, cpuFreqs, gpuFreqs, pavg.
- fps: "%.1f" dipisah koma. temps dan cpuTemps: Math.round(°C * 10) dipisah koma.
- cpuFreqs: antar-detik ";", antar-core ",". gpuFreqs: MHz per detik.
- p5: rata-rata dari max(1, ceil(0.05 * n)) sampel terendah.
- var: varians populasi. varSample: varians sampel (n-1). std: akar var populasi.
- Asumsi (perlu konfirmasi): stepMs = durasi / jumlah sampel. tpoints = suhu baterai terakhir (°C).

## Penyimpanan
- Riwayat: JSONArray di SharedPreferences "fps_history", indeks 0 terbaru, maksimal 7.
- Setelah simpan, broadcast com.kynos88.rogbattery.FPS_HISTORY_UPDATED.
- Kurang dari 5 sampel: tidak disimpan, toast "Data FPS terlalu sedikit".
- EXPORT CSV: rekaman terakhir ke Download/FPS_Records/ (header dari kunci JSON, satu baris nilai).

## Yang berbeda dari spesifikasi
- Daemon berupa skrip shell, bukan binary native (tidak ada NDK di build ini).
- Direktori daemon: /data/local/tmp/rogmanager_fps (bukan TCCM), agar tidak bentrok dengan TCCM yang terpasang.
- Shizuku/ADB belum ada, hanya root.
- Belum diuji di perangkat dan belum dikompilasi.

# v72 (versionCode 72, 0.3.9-dev52-fps-auto)
- Bug: tombol START ditekan dari ROG MANAGER, sehingga paket fokus yang tersimpan adalah ROG MANAGER sendiri. Akibatnya daemon mengukur ROG, dan saat game di depan muncul PAUSE.
- Perbaikan: ROG MANAGER dan systemui tidak pernah dipilih sebagai target. Jika tidak ada game di depan saat START, target = "auto": daemon mengikuti game terakhir yang berada di depan.
- Daemon kembali menulis pkg.txt (sebelumnya hilang setelah penulisan ulang), sehingga kolom paket di sampel terisi.
- Overlay FPS memakai aturan yang sama.

# v73 (versionCode 73, 0.3.9-dev53-fps-frames)
- Bug: parser FPS mencari field "fps"/"averageFPS" di dump timestats, padahal di perangkat tidak ada. Dump hanya berisi totalFrames per layer.
- Perbaikan: FPS = totalFrames layer target / (statsEnd - statsStart). Karena timestats di-clear setiap pembacaan, totalFrames sama dengan frame dalam satu detik terakhir.
- Layer dicocokkan dengan nama layer atau packageName. Jika ada beberapa layer yang cocok, yang frame-nya terbanyak dipakai.
