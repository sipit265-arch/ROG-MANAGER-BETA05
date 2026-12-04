# ROG MANAGER v75 — Audit & Perbaikan Telemetry

Versi sumber: `75` — `0.3.9-dev55-telemetry`
Basis: source v74 `0.3.9-dev54-fps-tccm`.

## Temuan audit source v74

1. `BatterySensorReader` memakai cache 3 detik dan mempertahankan nilai sensor sampai 10 detik; fallback root membuat proses `su` baru dan dibatasi 15 detik.
2. Pemindaian suhu CPU/GPU belum menerapkan seluruh validasi dan fallback sensor yang diminta.
3. `DeviceDashboardReader` hanya memakai `gpu_busy_percentage`/`devfreq/load`, belum menghitung `kgsl/gpubusy`; normalisasi frekuensi GPU hanya membagi 1.000.000.
4. Dashboard belum memakai fallback GPU `devfreq` generik dan masih terdapat pembacaan `thermal_zone0` di backend ROG.
5. Kapasitas/health dashboard hanya menampilkan learned/design sebagai satu angka dan health dibulatkan ke integer.

## Perubahan v75

- Tambah `RootShellSession`: satu proses `su` persisten bersama untuk pembacaan telemetry BatterySensorReader dan DeviceDashboardReader. Permintaan diserialisasi, memakai end-marker, dan dibatasi timeout.
- Hilangkan cache/hold nilai lama pada `BatterySensorReader`. Snapshot yang dikembalikan berisi pembacaan langsung saat itu atau null jika node tidak tersedia.
- Scan `/sys/class/thermal/thermal_zone*` dengan pasangan `type` dan `temp` dari direktori yang sama; validasi `0 < temp < 150000`.
- CPU: MAX sensor `cpu-1-[0-7]-usr` / `cpu-[0-9]+-[0-9]+-usr`; fallback MAX `cpuss-[0-9]+-usr`.
- GPU thermal: MAX `gpuss-[0-9]+-usr`, `gpuss-max-step`, dan `gpu_tmu*`.
- GPU: KGSL sebagai prioritas, fallback `/sys/class/devfreq/*gpu*`; normalisasi Hz/kHz/MHz; hitung beban dari `gpubusy` lalu fallback ke `gpu_busy_percentage` atau `devfreq/load`.
- Battery: baca `capacity`, `charge_full`, `charge_full_design`, `charge_counter`, `temp`, `voltage_now`, `current_now`, dan `status`; gunakan BMS untuk fallback bila node battery kosong/tidak tersedia.
- Normalisasi arus: positif saat Charging, negatif saat Discharging, nol saat Full/Not charging.
- Tambahkan properti transparan Learned Full, Design, FG Estimated, dan Health; health tidak dipotong ke 100%.
- Hapus penggunaan `thermal_zone0` pada backend ROG dan samakan pemilihan suhu CPU pada FPS daemon.

## Audit FKM dekompilasi

- `NewBatteryMonitorService.H()` membatasi health ke maksimum 100% (`Math.min(..., 100.0f)`).
- `NewBatteryMonitorService.I()` mengambil kapasitas dari preference `battery_capacity_cache`.
- `j3/c.java` membaca `/sys/class/thermal/thermal_zone0/type` dan `temp` secara langsung.

## Validasi yang telah dilakukan di lingkungan build ini

- Kompilasi Kotlin mandiri berhasil untuk `RootShellSession`, `BatterySensorReader`, dan `DeviceDashboardReader` menggunakan stub Android API untuk memeriksa sintaks/tipe.
- `sh -n` berhasil untuk script root telemetry, dashboard, FPS daemon, dan backend ROG.
- Pencarian source tidak lagi menemukan referensi `thermal_zone0` pada kode ROG MANAGER.

## Belum dapat divalidasi di lingkungan ini

- APK Android penuh belum dibangun karena Android SDK/Gradle Android plugin tidak tersedia di lingkungan ini.
- Pembacaan sysfs nyata, otorisasi `su` persisten, nilai sensor, serta dampak performa harus diuji pada POCO X3 Pro / vayu.
- “100% akurat” secara fisik tidak dapat dijamin oleh kode: hasil tetap bergantung pada kalibrasi sensor dan implementasi driver kernel. Implementasi ini memastikan pemilihan sensor, satuan, validasi, dan freshness mengikuti spesifikasi.

Tidak ada APK yang dipasang, tidak ada perubahan pada modul KernelSU, dan tidak ada konfigurasi kernel yang ditulis.
