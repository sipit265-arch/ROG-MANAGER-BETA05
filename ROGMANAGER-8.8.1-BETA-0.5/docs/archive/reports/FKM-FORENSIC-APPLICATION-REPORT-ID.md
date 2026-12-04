# ROG MANAGER DEV39 UI3 — FKM 7.0.48 forensic review & applied changes

## Arsip yang diperiksa

- `ROGMANAGER-DEV39-UI7-FIX.zip` — source native UI yang menjadi basis patch.
- `ROGMANAGER-AIO-DEV39-UI7-FINAL.zip` — payload AIO yang sedang diuji; diperiksa struktur dan isi, tidak dimodifikasi.
- `fkm isinya.zip` — APK FKM asli.
- `fkm_decompiled.zip` — hasil dekompilasi APK FKM.

## Temuan FKM yang relevan

1. `com.franco.kernel.fragments.Dashboard` + `fragment_dashboard.xml` membentuk urutan dashboard CPU, GPU, Memory, Battery, System. Kartu baterai pada dashboard menampilkan kapasitas/level/status dan satu pintu masuk Battery Monitor.
2. `BatteryMonitorHost` memakai tiga tab melalui `TabLayout` + `ViewPager2`: `App Usage`, `Stats`, dan `Options`.
3. `BatteryMonitor` memisahkan statistik Screen On dan Screen Off, termasuk durasi, battery usage, active/idle drain, Deep sleep, dan Idle awake.
4. `BatteryMonitorOptions` menyediakan toggle service, reset threshold, reset saat plug-in, reset saat reboot, idle-drain warning, satuan suhu, notification percentage, arus/tegangan, dan Reset Stats.
5. `NewBatteryMonitorService` mengumpulkan status layar, level baterai, deep sleep/awake, dan membangun notifikasi dengan % baterai, status pengisian, arus, watt, serta statistik layar.
6. FKM `AppBatteryMonitor` memakai pembacaan statistik baterai aplikasi berbasis akses `batterystats`/privileged helper. Itu bukan sekadar komponen UI; tidak boleh diganti data dummy.

## Perubahan yang diterapkan pada source ROG

- Menggabungkan HOME dan DASHBOARD menjadi satu tab Home. Tab Dashboard duplikat di navigation bar dihapus.
- Urutan kartu FKM CPU → GPU → MEMORY → BATTERY → SYSTEM dipertahankan pada Home.
- CPU dan GPU sekarang membuka halaman detail CPU/GPU internal yang sudah ada, bukan diarahkan ke Live Monitor. Halaman tetap read-only; tidak ada sysfs write.
- Memory tetap membuka Kernel Settings read-only.
- Kartu Battery dibatasi pada Charge level dan Status, dengan tombol Start (membuka statistik monitor) dan Options (membuka pengaturan monitor). Baris estimasi Health/`Good`, kapasitas, dan suhu tidak lagi memenuhi kartu dashboard.
- Statistik monitor menampilkan Screen On/Off, usage, active/idle drain dalam `%/h`, Deep sleep, Idle awake, dan durasi sesi.
- Kontrol ROG yang memang sudah ada tetap dipertahankan di Home: Battery Session History/reset dan Root Engine status/prepare/repair/refresh.
- Android predictive Back gesture API 33+ ditangani eksplisit; Back dari CPU/GPU/Kernel detail kembali ke Home overview, dan Back dari Live Monitor yang dibuka dari Home kembali ke posisi scroll Home sebelumnya.
- `BatteryMonitorMetrics.currentSnapshot()` ditambahkan agar UI dapat membaca snapshot statistik tanpa memajukan counter sampling.
- Version naik ke `versionCode=56`, `versionName=0.3.9-dev39-ui3-fkm-dashboard`.

## Batasan yang sengaja tidak dipalsukan

- Tab FKM `App Usage` belum dipindahkan. FKM menggunakan sumber data batterystats privileged; source ROG ini belum memiliki reader yang setara dan tervalidasi. Tidak dibuat angka atau daftar aplikasi palsu.
- UI Stats ROG memakai `BatteryMonitorMetrics` dan `BatterySessionEngine` milik ROG yang sudah ada, bukan menyalin database internal FKM.
- APK belum dibangun di lingkungan ini karena Android SDK/API 36 dan Gradle Android plugin tidak tersedia. ZIP ini adalah source patch untuk dibuild di Termux; tidak ada klaim APK baru sudah berhasil dibuat.

## Validasi yang dijalankan

- UI structure regression checks: 12/12 lulus.
- LiveMonitorPages test: lulus.
- Device Faker mock tests: 42/42 lulus.
- Tuning mock tests: 64/64 lulus.
- Installer guard tests: 6/6 lulus.
- Fast Charging patch smoke tests: 26/26 lulus.
- Tidak ada device test, instalasi, reboot, atau root write yang dilakukan.

## Cara build untuk uji

Dari folder source hasil ekstrak di Termux:

```bash
bash build-termux.sh
```

Build script menempatkan APK di `app/build/outputs/apk/debug/app-debug.apk` dan menyalin ke `/sdcard/Download/rog-manager-dev39.apk`.
