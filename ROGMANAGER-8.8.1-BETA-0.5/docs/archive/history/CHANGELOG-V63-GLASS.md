# ROG MANAGER v63 - BUGFIX & UI CLEANUP + glass blue/purple

Base: ROG-MANAGER-APK-SOURCE-v62 (ui3) and ROG-MANAGER-AIO-v62-KSU. DEV39 UI7 is not used as base.
APK versionCode 63, versionName 0.3.9-dev43-glass-blue.
AIO module versionCode 439, version 0.4.0-aio4.3-V63-STAGE24, id rog_manager_aio.
STAGE_VERSION 24 unchanged. payload/ identical to v62 (verified with diff -r).
Fast Charging, Charge Limit, Smooth Thermals, ROG tuning and user config behaviour unchanged.

## Glass theme
- Full-screen background: static blue-purple gradient with two radial glows, drawn once (no blur, no animation, no bitmap, no per-frame work).
- Glass cards: translucent white-to-violet fill, light stroke. Selected tab and primary button: violet-to-blue glass, white text.

## A. Title and card clipping
- Header frame has a minimum height (92 dp) and the header is laid out with wrap-content height, so titles are not clipped.
- Mode cards use equal-weight wrap-content layout; mode buttons have a minimum height (94 dp) and wrap-content children.

## B. zRAM
- Total: /sys/block/zram0/disksize (bytes).
- Used: /sys/block/zram0/mm_stat field 1 (orig_data_size, uncompressed data held in zRAM).
- RAM used by zRAM: mm_stat field 3 (mem_used_total, physical memory consumed).
- Fallback when mm_stat is not readable: /proc/swaps zram row Used column (KiB).
- Rows show Total, Used, Free (total - used) and RAM used by zRAM, on the dashboard and in the detail view.
- Device check (user output): disksize 4294967296 (4096 MB); orig_data_size 1984794624 (1892 MB); mem_used_total 798314496 (761 MB); /proc/swaps Used 1939436 KiB (1894 MB) is the swap-side view and is close to, but not identical with, orig_data_size.

## C. Battery "--" fields
- Level and temperature fall back to the sticky ACTION_BATTERY_CHANGED intent when the sensor reader has no value yet, so the card does not show "--" for values Android already provides.
- Notification text uses "—" instead of "N/A" for missing values (BatteryMonitorService).
- Per-field hold (10 s) in BatterySensorReader is unchanged.
- Known cost: batteryStatus()/batteryHealth() call registerReceiver(null, ...) on the UI thread during render. This is a cheap sticky read, not root or sensor polling. Left unchanged to keep the diff small; candidate for caching in a later increment.

## D. Deep sleep
- Single source: BatteryMonitorMetrics prefs "battery_events_v2", key deep_sleep_millis (the same value the Battery page uses).
- Removed the second, separate deep-sleep computation in DeviceDashboardReader; System card reads the single stored total.

## E. Charge page (Fast Charging)
- "Statistics capacity" renamed to "Configured battery capacity": it is the saved setting (bridge_fc_capacity, default 6000 mAh, or auto), used for statistics only.
- "Stored current" renamed to "charge limit": it is the saved target (bridge_fc_limit, mA) sent to the backend, not a measured value.
- Measured values (current, voltage, power, temperature) are labelled "Measured" and come from the sensor readers.
- Current card: primary line shows the status and saved target. Backend (QCOM restrict_cur / restrict_chg), requested vs read-back ceiling, and raw measured current are inside a collapsible "Advanced diagnostics" block (closed by default).
- Behaviour of the backend, presets, and Charge Limit hold is unchanged.

## F. ROG page
- Primary lines: Profile (committed mode), Apply (last apply result), CPU cluster current/cap, GPU current/cap and governor.
- "Target mode" renamed to "Profile". Only the committed current_mode is shown as the profile; the apply result is shown separately.
- Apply detail and temperatures are inside a collapsible "Advanced diagnostics" block (closed by default).
- Tuning values are unchanged. GPU governor stays dynamic (msm-adreno-tz not forced).

## G. APK auto-install (AIO service.sh)
- Install no longer blocks boot. A background worker waits for package manager (pm path android), skips if the installed versionCode already >= rog-manager.versionCode, and otherwise retries up to 12 times with 10 s spacing.
- Each try: copy to /data/local/tmp/rog-manager-aio.apk, pm install -r, verify with dumpsys package versionCode. Logs APK_INSTALL_OK, APK_VERIFY_FAILED, APK_INSTALL_RETRY, APK_INSTALL_FAILED to /data/adb/rogbattery/logs/aio-service.log.
- Old APK and app data are kept on failure. Staging and engines are not stalled by APK install.
- The embedded APK in this AIO build is still v62 (rog-manager.versionCode = 62). See the Termux steps for replacing it with the v63 build.

## H. Regression checks (static audit)
- No new sensor or root polling on the main thread. Battery and ROG refresh paths are unchanged in frequency.
- No additional full-page rebuild per refresh added by these changes.
- Backups (v59/v61) are not touched by the scripts.
- sh -n passes for service.sh, post-fs-data.sh, uninstall.sh, stage-test.sh and all payload/*.sh.

## I. Packaging
- Not compiled in sandbox (no Android SDK). Build must be done in Termux.
- Hashes are listed in the delivery message.

## Revisi berikutnya (APK versionCode 64, versionName 0.3.9-dev44-glass-blue)
- zRAM: penyebab Total 0 dan Used negatif adalah overflow aritmetika 32-bit di shell perangkat (disksize 4294967296 = 2^32 wrap menjadi 0). Pembagian ke MiB sekarang lewat awk (double), dan nilai 0 atau negatif tidak ditampilkan sebagai angka.
- Kapasitas baterai: nilai valid terakhir dipakai saat pembacaan sensor sesaat kosong, sehingga tidak berganti antara angka dan "—".
- Kartu CPU: Hardware Max (info) digabung satu baris untuk semua cluster.
- Judul kartu: elevation header 8dp (sebelumnya 2dp, kalah dari kartu 3dp sehingga tertutup).
- Tema: kartu FKM memakai glass biru-ungu yang sama dengan kartu lain (sebelumnya gradasi teal). Tidak menyalin aset Magnific yang berlisensi.
- Charge page: tombol Export Diagnostic Log dan Advanced diagnostics dihapus. Baris Measured selalu Inggris. Teks status Indonesia diganti Inggris.
- ROG page: Advanced diagnostics dihapus. Suhu kembali di tampilan utama.
- Pengujian zRAM: blok shell diuji dengan data sysfs yang sama dengan perangkat (disksize 4294967296, orig_data_size 1984794624, mem_used_total 798314496): hasil zram_total=4096, zram_used=1892, zram_ram=761.
- Catatan: installer dan worker AIO belum diubah. Penyebab gagal install dari skrip (Failed transaction 2147483646) belum dipastikan.

## Revisi (APK versionCode 65, versionName 0.3.9-dev45-glass-blue)
- zRAM mengikuti FKM: Total dan Used dari /proc/swaps (sama dengan `free -m` Swap FKM). Verifikasi dengan data contoh: Size 4194300 KiB -> Total 4095 MiB; Used 2877440 KiB -> Used 2810 MiB, sama dengan screenshot FKM. Baris Free dan RAM used by zRAM dihapus.
- Kartu baterai memakai label FKM: Capacity, Charge level, Status (dengan arus mA), Health: estimated ~N% (status), Temperature dalam bilangan bulat °C.
- Kartu sistem memakai label FKM: Entropy avail/pool (persen dengan koma desimal Indonesia), Deep sleep dengan persentase, Kernel satu baris dari /proc/version. Baris duplikat Kernel release, Build user/host, Compiler, Build date, Architecture dihapus.
- Charge page: baris Measured tanpa kata keluar/masuk (sumber bahasa campur).
- Tema: tidak menyalin aset Shutterstock/Magnific berlisensi. Kartu tetap glass biru-ungu.

## Revisi (APK versionCode 66, versionName 0.3.9-dev46-glass-theme)
- Sistem tema: palet glass didefinisikan di GLASS_PALETTES (latar, glow, kartu, tombol terpilih). Tombol "Tema" di pojok kanan atas berganti palet dan menyimpan pilihan di prefs "rog_ui".
- Palet tersedia: Blue Purple (default, sama dengan tampilan sebelumnya) dan Green Glass (aproksimasi FKM hijau glass, warna belum disamakan dengan FKM persis).
- Tiga tema lain (link Shutterstock/Google share) belum diterapkan: link tidak bisa dibaca dari sandbox. Perlu warna atau file gambar dari pengguna.

## Revisi (APK versionCode 67, versionName 0.3.9-dev47-glass-themes)
- Tombol Battery Monitor di kartu dashboard diberi label "STATS & OPTIONS" seperti FKM (aksi tetap sama).
- Uptime dan Deep sleep memakai format FKM: jam dan menit disembunyikan jika nol, detik tanpa padding. Contoh: "31m 2s", "6h 12s". Deep sleep ditambah persentase.
- Tema baru "Dark Green Dots": latar hijau gelap dengan pola titik hijau (satu ubin bitmap, diulang). Kartu glass di atasnya. Blur sungguhan tidak dipakai karena berat untuk Android; efek buram dicapai dengan lapisan transparan.
- Teks di Charge dan ROG sudah berbahasa Inggris. Teks Indonesia yang tersisa ada di halaman pengaturan dan root, di luar tiga halaman ini.
- Tema dari link Google share dan Magnific belum diterapkan karena tidak bisa dibaca dari sandbox.

## Revisi (APK versionCode 68, versionName 0.3.9-dev48-glass-themes)
- Loadavg menampilkan lima nilai seperti FKM: `1.23 1.23 1.35 11/5100 25624` (sebelumnya hanya tiga nilai dengan pemisah).
