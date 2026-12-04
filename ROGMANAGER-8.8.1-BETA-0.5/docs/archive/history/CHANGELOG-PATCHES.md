# ROG MANAGER 0.3.9-dev2 — catatan perubahan patch 11 → 12 → 13

Aturan: setiap patch adalah source lengkap. Perbaikan patch sebelumnya wajib dipertahankan.
Jangan mengubah script FC (`app/src/main/assets/payload/fc/backend.sh`) kecuali diminta eksplisit.

## Patch 11 (dasar)
- Screen on/off dari event SCREEN_ON/OFF, anchor dibuat saat sampling jika kosong setelah reset.
- Drain %/h, sampler di HandlerThread, sensor async, reset memakai bridgeBusy terpisah.

## Patch 12 — Battery Monitor mengikuti state machine FKM
Sumber: decompile `NewBatteryMonitorService`, `RunnableC1120n`, `RunnableC0896j`, `C2718f`, `CallableC1343a` dari FKM.
- `BatteryMonitorMetrics.kt` ditulis ulang: prefs `battery_events_v2`, key sama dengan FKM.
  - Waktu dinding (`System.currentTimeMillis`) untuk layar dan deep sleep, uptime untuk awake.
  - Deep = wall − uptime, hanya saat layar mati. Awake = uptime. Deep + Awake = Screen off.
  - Lost = max(0, level tersimpan − level sekarang) + total sebelumnya, di setiap transisi layar.
  - Drain = lost / jam, 0 jika di bawah 1 menit. Denominator: Screen on untuk active, Screen off untuk idle.
  - Flush layar menyala setiap sampling 5 detik.
  - Tercolok: waktu layar dan lost tidak dihitung, sesuai FKM.
  - Deteksi plug dari status tercolok, bukan status "Discharging".
  - Reboot dari boot_id: hanya menghapus penanda waktu, total tidak dihapus.
  - Adaptasi: reset langsung menandai keadaan layar saat ini.
- `BatteryMonitorService.kt`:
  - `sample(screenOn)` tidak lagi menerima status dan level dari sensor. Level dan plug dibaca dari ACTION_BATTERY_CHANGED.
  - Reset otomatis di 100% hanya saat tercolok (FKM case 1). Sebelumnya juga saat tidak tercolok.

## Patch 13 — Charging memakai BatterySensorReader, durasi dengan detik
- `MainActivity.kt`, `renderFastCharging`:
  - Arus dan tegangan dari `latestSensors` (sumber yang sama dengan halaman Battery dan notifikasi).
  - Fallback: `BatteryManager.BATTERY_PROPERTY_CURRENT_NOW` (µA) dan `EXTRA_VOLTAGE` (mV).
  - Tegangan valid 2500–5000 mV.
  - Watt = |µA| / 1000 (mA) × (mV / 1000) (V) / 1000. Setara |µA| × mV / 1e9.
  - Arah dari status: Charging → "masuk", Discharging → "keluar", selain itu "-" (Full, Not charging, Unknown).
  - Tidak ada polling sensor baru. Tab Charging tetap mengikuti siklus root 10 detik.
- `BatteryMonitorMetrics.kt`, `durationText`: format `45s`, `2m 03s`, `1h 16m 56s`. Perhitungan tetap ms.

## Belum diverifikasi
- Build APK (tidak ada Android SDK di sandbox).
- Uji perangkat: arah pada Full dan Not charging, nilai watt dengan sensor nyata, dan fallback BatteryManager.
- Satuan `BATTERY_PROPERTY_CURRENT_NOW` pada perangkat lain: dokumentasi Android menyatakan µA. Jika perangkat melaporkan mA, fallback akan 1000× salah.

## Belum diubah
- Script FC dan seluruh kontrol Fast Charging.
- Blok "Sesi" di halaman (`BatterySessionEngine`).
- Peringatan idle drain dan teks notifikasi FKM.

## Patch 14 (revisi 2) — Fast Charging: kepemilikan node dan restore exact-state
Dasar: Patch 13. Izin eksplisit untuk mengubah `backend.sh` diberikan pengguna.
Status: **belum diuji di perangkat**. Hasil yang ada hanya uji sandbox (15 skenario, lihat bawah).

### Model kepemilikan (ownership journal)
- Setiap node yang diubah ROG dicatat di journal: `node|nilai_awal|nilai_tulis`. `-` = tulisan belum berhasil.
- Nilai awal dicatat SEBELUM tulisan pertama. Restore hanya untuk node yang masih berisi nilai milik ROG, lalu kembali ke nilai awal persis.
- Bila pihak lain mengubah node, kepemilikan dilepas dan node tidak ditimpa.
- Node tidak ditulis bila nilai awalnya tidak valid.
- Restore gagal: journal dipertahankan, `restore_fail` ditulis, backup tidak dihapus.
- Marker HOLD dihapus hanya setelah restore berhasil.
- Journal `hold.journal` dan `cap.journal` ada di `/data/adb/rogbattery/fc/`.

### Plafon arus (`constant_charge_current_max`)
- Node: `battery` dan `main`. Mode `lower`: nilai kernel yang lebih ketat (mis. JEITA 2 A) tidak pernah dinaikkan.
- Validasi 500–6000 mA, tulis, baca ulang, verifikasi.
- Tidak menulis `constant_charge_current` (dinamis oleh AICL) dan tidak menulis `usb/*`.
- `restrict_chg` dan `restricted_charging` tidak lagi ditulis.
- `limit=0` berarti biarkan kernel: ROG hanya melepas plafon yang dimilikinya.

### Charge Limit (hold / release)
- Metode: `ce` (battery_charging_enabled) lalu `is` (input_suspend). `vmax` tidak dipakai.
- HOLD hanya bila `ST = Charging` dan level ≥ `limit_stop`. FULL, Not charging, dan DISCHARGING tidak di-hold.
- Verifikasi lewat `chg_active` (arus ≥ 250 mA dengan arah sama seperti saat mengisi). Gagal: node dipulihkan, cooldown 90 detik.
- Release bila level ≤ `limit_resume`, charger dilepas, atau fitur dimatikan.
- Selama hold, `own_take` hanya menulis bila nilai berubah (tidak menulis tiap tick).

### Kontrol termal
- Batas keras 45 °C (`hard_t` dari `bms/temp_warm`, maksimum 450) → 2000 mA.
- Mode `lower`: tidak menaikkan thermal kernel. JEITA tidak dimatikan.
- Dasar termal tanpa limit = 6000 mA (bukan 4500 mA paksa).

### Perintah baru dan app
- `applied`: mengembalikan nilai yang benar-benar terbaca dari node (`applied_mA`, `cap_owned`, `hold`, `restore_fail`, `thermal_active`). App belum membaca perintah ini.
- Guard `kernel_managed_*` dihapus dari `charge`, `climit`, `thermal`.
- `reset`: release hold, restore plafon milik ROG, lalu config dibersihkan. Kontrol kernel lain tidak disentuh.
- `MainActivity.kt`: teks catatan diperbarui (tanpa klaim "standby").

### Instalasi dan integritas
- `fc/integrity.sha256` dibuat dari payload final (`backend.sh`, `service.sh`) dan terverifikasi `OK`.
- `install-root.sh` menyalin manifest ini ke `/data/adb/rogbattery/fc/integrity.sha256`.

### Uji sandbox (bukan uji perangkat)
Harness: `scratchpad/fc-test/run.sh` memakai `backend_test.sh` (path dialihkan ke sandbox, sleep dinonaktifkan).
Hasil: 15/15 lulus.
1. Hold ce tercatat sebagai milik ROG. 2. Tick berulang tidak menulis ulang. 3. Resume: restore nilai awal persis.
4. Tidak hold saat Full / Not charging. 5. Charger dilepas: release. 6. Perubahan pihak lain tidak ditimpa.
7. Hold gagal: node dipulihkan, cooldown dicatat. 8. Plafon 3000 lalu 0: nilai awal 6000000 dipulihkan persis.
9. Kernel JEITA 2 A: battery tidak dinaikkan ke 4500. 10. Plafon diubah pihak lain tidak ditimpa.
11. Termal: 46 °C → 2 A; turun → kembali. 12. Journal lama setelah restart: hanya node milik ROG yang dipulihkan.
13. `applied` membaca nilai node.

### Belum diuji (wajib sebelum klaim berfungsi)
- Build APK dan instalasi di perangkat (POCO X3 Pro, KernelSU Next).
- Plafon arus pada charger nyata; Charge Limit berhenti dan lanjut pada level sebenarnya.
- Termal pada suhu nyata; restore setelah reboot dan saat reset.
- Kegagalan restore nyata (node read-only, nilai diubah kernel).
- Verifikasi `sha256sum -c` di `/data/adb/rogbattery/fc` setelah install.

## Patch 14 (revisi 3) — UI Fast Charging dan kontrol ON/OFF
Dasar: revisi 2. Belum dikompilasi dan belum diuji di perangkat (sandbox tidak punya Android SDK).

UI (`MainActivity.kt`, halaman Charging):
- Empat kartu dengan switch ON/OFF, input berlabel dan bersatuan, baris status, serta tombol BATAL dan TERAPKAN:
  Batas Arus Maksimum, Charge Limit, Proteksi Suhu, dan Kapasitas Statistik (Otomatis atau Manual).
- BATAL memuat ulang nilai tersimpan. TERAPKAN memvalidasi input lebih dulu, lalu memanggil backend.
- Status menampilkan hasil baca ulang: APPLIED, DISABLED, UNSUPPORTED, FAILED, atau TERSIMPAN (statistik saja).
- Batas arus menampilkan konfigurasi, plafon terbaca, dan arus aktual dari sensor sebagai tiga nilai terpisah.
- Master "Fast Charging" tidak dibuat: backend lama tidak punya kontrol ON/OFF utama.

Backend (`fc/backend.sh`):
- Batas arus punya status sendiri (`cur_on`). OFF (`charge off`) mengembalikan plafon milik ROG dan tidak menghapus `limit`.
- `charge on:MA` menerapkan plafon dan membaca ulang hasilnya.
- Perintah `charge` tidak lagi menyalakan Kontrol Termal secara otomatis di atas 4500 mA.
- Default sesuai spesifikasi, hanya dipakai bila config belum punya kunci: Charge Limit 94%/60%, termal 45 °C / 3000 mA.
- Dasar termal tanpa batas arus = 6000 mA.
- Snapshot mengirim `bridge_fc_applied` (nilai yang terbaca dari node) dan `bridge_fc_cur_on`.

Uji sandbox:
- 15/15 skenario lulus (lihat revisi 2).
- `charge on:3000`: plafon 3000000 µA, `cur_on=1`.
- `charge off`: plafon kembali 6000000 µA, `cur_on=0`, `limit=3000` tetap tersimpan.

Belum diuji:
- Kompilasi APK dan tampilan kartu di perangkat.
- Perilaku switch dan tombol pada perangkat.
- Semua item di daftar "Belum diuji" revisi 2.
- Proses daemon yang mati saat HOLD masih belum ditangani. Charging hanya dilepas saat reboot (`reapply`).

## Patch 14 (revisi 4) — penolakan tulis dan status UNSUPPORTED
Dasar: revisi 3.

Temuan di perangkat (POCO X3 Pro, KernelSU Next):
- `constant_charge_current_max` berizin `-r--r--r--`, label `vendor_sysfs_battery_supply`. Tulisan dari shell root ditolak (`Permission denied`), jadi plafon arus tidak bisa diatur di perangkat ini.
- Sebelum revisi ini, entri pending di journal tertinggal setelah tulisan gagal, sehingga `applied` menampilkan `cap_owned=1` padahal tidak ada yang berhasil ditulis.

Perubahan:
- `own_take`: bila tulisan gagal dan node belum berubah, entri pending dihapus. Tidak ada klaim kepemilikan.
- Penolakan tulis dicatat di `fc/cap_denied` (waktu kegagalan). Penanda dihapus saat tulisan berhasil atau batas arus dimatikan.
- `charge on`: konfigurasi (`cur_on=1`, `limit`) disimpan dulu. Bila node ditolak, perintah mengembalikan `ERR|...UNSUPPORTED`, dan konfigurasi tidak hilang.
- `applied`: menambah `cap_denied=0|1`.
- UI: kartu Batas Arus menampilkan UNSUPPORTED bila `cap_denied=1`, bukan FAILED.

Uji sandbox:
- 15/15 skenario lulus.
- Uji penolakan tulis: `rc=1`, journal kosong, `cap_denied` tercatat, nilai node tidak berubah.

Catatan:
- Jika `fc/cap.journal` masih berisi entri pending dari sebelum revisi ini, hapus file itu sekali: `rm -f /data/adb/rogbattery/fc/cap.journal`.
- Charge Limit (`battery_charging_enabled`, `input_suspend`) belum diuji writability-nya di perangkat.
- Daemon FC tidak terdeteksi berjalan setelah boot. Penyebabnya belum diketahui (lihat `rogbattery/logs/bootstrap.log` dan `fc-service.log`).

## Patch 14 (revisi 5) — lifecycle FC dan status per fitur
Dasar: revisi 4. Diagnosis dari perangkat (POCO X3 Pro, Android 16):
- `battery/constant_charge_current_max` 5900000 µA dan `main/constant_charge_current_max` 4800000 µA: keduanya read-only (ditolak). Batas Arus dan Proteksi Suhu tidak bisa diterapkan lewat jalur ini.
- `battery/battery_charging_enabled` dan `battery/input_suspend` menerima tulisan (uji dengan nilai yang sama). Charge Limit dapat diuji.

Perbaikan:
1. `boot_cs` dihapus. Pemanggilannya di `reapply` tidak diperlukan lagi; pemulihan memakai journal kepemilikan. `snapshot_stock` dihapus. `reapply` memangkas penanda `cap_denied` sehingga penulisan plafon dicoba sekali per boot.
2. `range_tick`: temp unik per proses (`power_range.tmp.$$`), rename atomik di direktori yang sama, temp dibersihkan bila gagal. Diuji dengan 20 pemanggilan paralel: tidak ada error `mv`, tidak ada file temp tertinggal.
3. Daemon: status `daemon=1` hanya bila PID di `daemon.pid` masih hidup dan cmdline-nya memuat `fc/service.sh`. `service.sh` membersihkan PID file saat berhenti (trap EXIT) dan hanya menghapus file miliknya.
4. Node Current Limit: tidak ada fallback baru dan urutan `cap_apply` tidak diubah. Penulisan ke node yang ditolak hanya dicoba sekali per boot atau saat pengguna menekan TERAPKAN (`CAP_RETRY=1`). Pengecekan otomatis tidak menulis ulang.
5. Charge Limit dan Thermal diaudit terpisah. `applied` menampilkan `climit_state` (DISABLED / FAILED / ACTIVE / UNSUPPORTED / IDLE) dan `thermal_state` (DISABLED / UNSUPPORTED / ACTIVE / IDLE). Thermal menjadi UNSUPPORTED bila plafon ditolak, tidak mengklaim aktif.
6. UI: baris `FC daemon: RUNNING / STOPPED`. Kartu membaca status dari backend, bukan menebak dari konfigurasi. Status Capacity: SAVED.

Uji sandbox (bukan uji perangkat):
- 15/15 skenario lulus.
- Penolakan tulis: journal kosong, `cap_denied` tercatat. Perintah pengguna = 1 tulisan; pengecekan otomatis = 0 tulisan.
- `reapply`: exit 0, tidak ada error boot_cs.
- Daemon: PID service.sh asli = 1; PID proses lain = 0; PID stale = 0.
- Race range_tick 20 paralel: tidak ada error.

Belum diuji di perangkat:
- Charge Limit (hold dan release) pada pengisian nyata.
- Penyebab daemon FC tidak berjalan setelah boot (cek `bootstrap.log` dan `fc-service.log`).
- Restore plafon dan Thermal pada perangkat (keduanya ditolak, jadi belum bisa diuji).

## Patch 14 (revisi 5 final) — perbaikan review R5

Perubahan:
- Daemon identity: `daemon.pid` berisi `PID STARTTIME` (field 22 `/proc/PID/stat`). Backend `daemon_alive` dan `service.sh` memakai pemeriksaan yang sama: PID + waktu mulai + cmdline `/data/adb/rogbattery/fc/service.sh`. PID stale tidak menghalangi daemon baru. Trap EXIT hanya menghapus PID file milik sendiri.
- Thermal: hasil diverifikasi dari tick (`thermal_result`: ok / denied / fail) dengan readback node. `thermal_state`: DISABLED / DAEMON_STOPPED / UNSUPPORTED / FAILED / ACTIVE / IDLE. ACTIVE hanya bila penerapan terverifikasi. File THS bukan bukti.
- Charge Limit: `climit_state`: DISABLED / DAEMON_STOPPED / RELEASE_FAILED / UNSUPPORTED (marker `hold_denied`) / HOLD_FAILED / INVALID / ACTIVE (HOLD dan readback ce=0 atau is=1) / IDLE (daemon RUNNING dan konfigurasi valid).
- Retry: `hold_denied` mencegah retry hold otomatis. Perintah `climit` dari pengguna menghapus marker dan memberi satu percobaan.
- Current Limit: `cur_state` tetap berdasarkan marker penolakan tulis (`cap_denied`) dan readback. Node `main` ditambahkan sebagai diagnosis baca-saja (`main_mA`) di `applied`, tanpa ditulis dan tanpa dijadikan fallback.
- Perintah baru `audit` (baca saja): `ls -lZ` dan nilai node battery dan main, tanpa tulisan.
- Kotlin: duplikat deklarasi `sensorText` dihapus. `renderFcCards` memetakan state baru (DAEMON_STOPPED, RELEASE_FAILED, HOLD_FAILED, INVALID, FAILED). Field dari backend lewat `bridge_fc_applied` dan `fc_daemon`.
- `integrity.sha256` diregenerasi dari file final.

Hasil pemeriksaan sandbox:
- `sh -n` backend.sh dan service.sh: OK.
- `sha256sum -c integrity.sha256`: OK.
- Skenario hold, release, cap, thermal (15 skenario): 15/15 lulus.
- Deny (tulis ditolak): marker tercatat, tanpa kepemilikan. Deny2: retry otomatis tidak menulis; CAP_RETRY=1 satu percobaan.
- Identitas daemon (5 skenario: tanpa PID, PID stale, proses lain, daemon mirip FC, PID dipakai ulang): hasil sesuai.
- Race range_tick, 20 paralel: 0 error mv, tidak ada file temporary tersisa.
- reapply: exit 0, tanpa error boot_cs.

Belum diuji di perangkat:
- Build APK (Android SDK tidak tersedia di sandbox).
- Charge Limit (hold dan release) pada pengisian nyata.
- Thermal pada suhu nyata.
- Penyebab daemon FC tidak berjalan setelah boot (cek `fc-service.log`).
- Batas Arus dan Proteksi Suhu tetap UNSUPPORTED sampai jalur kontrol yang disetujui tersedia.

## Patch 15 — klasifikasi status charging (dasar: R5 final)

Ruang lingkup: hanya label status charging di UI dan model data Battery Monitor. Backend Fast Charging, node sysfs, pengaturan kernel, dan fitur lain tidak diubah.

Audit penyebab:
- Label "Charging rapidly" / "Charging slowly" hanya ada di BatteryMonitorService (notifikasi). Logikanya memakai ambang tetap: current di luar 1000–2000 mA DAN daya di luar 5–7,5 W, lalu "rapidly" bila current > 2000 mA atau daya > 7,5 W. Ambang ini arbitrer.
- Halaman Battery (MainActivity.batteryStatus) dan BatterySessionEngine memakai status Android mentah. Halaman Fast Charging memakai fc_status dari sysfs. Tiga jalur ini bisa berbeda.
- Audit sumber FKM (NewBatteryMonitorService): FKM tidak memiliki label kecepatan. FKM memakai status dan plugged dari ACTION_BATTERY_CHANGED, serta extra vendor max_charging_current dan max_charging_voltage sebagai kemampuan daya. Bukti kemampuan ini dipakai sebagai dasar klasifikasi.

Perubahan:
- Baru: ChargeSpeedClassifier.kt, sumber tunggal label. Status Android menentukan Full, Discharging, Not charging, dan Charging. Label kecepatan hanya dibuat bila extra vendor max_charging_current > 0 (kemampuan daya = max_charging_current x max_charging_voltage, atau tegangan sampel bila extra tegangan tidak ada).
- Daya dihitung dari |I| x V pada snapshot yang sama, dengan arah arus dikonsistensikan. Rasio = median daya 30 detik / kemampuan daya.
- Histeresis: RAPIDLY masuk pada rasio >= 0,70 dan keluar pada < 0,60. SLOWLY masuk pada < 0,35 dan keluar pada >= 0,45. Ambang ini konfigurasi internal dan belum dikalibrasi di perangkat.
- Minimal 3 sampel dalam jendela sebelum label kecepatan boleh berubah dari "Charging". Tanpa bukti kemampuan vendor, label selalu "Charging".
- BatteryMonitorService: menghitung label sekali per sampel dan memakai label itu di notifikasi.
- MainActivity: batteryStatus() memakai ChargeSpeedClassifier.displayLabel. Label usang (> 15 detik) atau status berbeda kembali ke "Charging" tanpa label kecepatan. Arah "masuk" dan "keluar" memakai prefiks "Charging".
- Halaman Fast Charging: status charging memakai label yang sama.
- chargingWatts lama dihapus karena tidak lagi dipakai.
- BatterySessionEngine tetap memakai status Android mentah untuk logika sesi (bukan tampilan).

Simulasi logika (Python, cermin algoritma; bukan kompilasi Kotlin):
- 608 mA x 4,1 V dengan kemampuan 33 W: Charging, lalu Charging slowly setelah 3 sampel.
- 643 mA x 4,05 V dengan kemampuan 33 W: Charging slowly.
- 3,5 A x 9 V (fast): Charging rapidly.
- Fast tanpa bukti vendor: Charging.
- Lonjakan satu sampel: tidak mengubah label (median).
- Osilasi rasio 0,63–0,86: label tetap, tidak berkedip.
- Jeda 60 detik: jendela dibersihkan, label kembali dari "Charging".

Belum diuji di perangkat (wajib):
- Apakah extra max_charging_current dan max_charging_voltage ada di POCO X3 Pro dan nilainya masuk akal.
- Kalibrasi ambang rasio.
- Kabel dilepas, terhubung tanpa mengisi, Full, layar mati, dan lonjakan arus nyata.

## Patch 16 — pesan UNSUPPORTED bukan lagi dialog "Gagal"

- runBridge: output yang mengandung "(UNSUPPORTED)" ditampilkan sebagai "Tidak didukung perangkat" dengan keterangan bahwa konfigurasi tersimpan tetapi tidak diterapkan ke hardware. Judul dialog diberi akhiran "· tidak didukung". Kegagalan lain tetap "Gagal".
- Backend FC dan node sysfs tidak berubah. Hash backend.sh dan service.sh sama dengan R5 final.

Belum bisa diperbaiki dari aplikasi (status tetap UNSUPPORTED):
- Batas Arus dan Proteksi Suhu: node plafon read-only dan ditolak. Jalur perbaikan (cari node lain, atau ubah SELinux) menunggu keputusan.


## Patch 17 — Fast Charging verification & charge-speed guard
- Current Limit APPLIED now requires exact journal ownership and readback; added KERNEL_LIMITED/PREEXISTING states.
- Thermal verification follows the owned active node.
- Removed unused sysfs chmod helper; no SELinux or restricted-charging changes.
- Charging rapidly requires at least 7.5 W stable battery-side power as well as vendor capability ratio.
- Version 0.3.9-dev3 (versionCode 14).


## DEV6 — Full native UI redesign (2026-11-14)
- Rebuilt the native application shell with a navy / aqua ROG visual system and floating four-tab capsule navigation.
- Reworked Home into a battery dashboard with hero percentage, progress indicator, two-column metric tiles, session actions, and Root Engine status.
- Reworked Charging, ROG, and FPS into distinct feature-specific layouts and card hierarchies.
- Preserved existing bridge callbacks and backend/service/sensor code from DEV4.
- Version code 17; version name 0.3.9-dev6.
- Build and device runtime regression remain pending on the target Termux / Android SDK 36 environment.


## Patch 18 — Battery History FKM metrics per session (DEV7)

- `BatteryMonitorMetrics.Snapshot` now exposes raw cumulative millisecond totals and lost-percent counters in addition to formatted labels. Existing notification/UI fields are unchanged.
- `BatteryMonitorService` passes the already sampled metrics snapshot into `BatterySessionEngine`; no additional polling, sensor read, or thread was added.
- `BatterySessionEngine` records a per-session baseline when a Discharging session starts and persists deltas at session completion.
- Battery History now includes Active drain and Idle drain in `%/h`, Screen-Off, Deep sleep, and Awake alongside the existing duration, consumption, level, and Screen-On values.
- Legacy history records remain readable; records created before this patch display `0%/h` and zero for newly introduced metrics because historical source data was not stored.
- History remains capped at 30 completed sessions. Reset behavior and retained history are unchanged.
- Build identity: versionCode 18, versionName `0.3.9-dev7`.

Validation: static source review and `sh -n` checks for payload scripts completed. Android Gradle compilation and device runtime testing could not be performed in this environment because Android SDK 36 and Gradle are not installed. Do not install until the APK is built and smoke-tested on the device.

## Version 0.3.9-dev8 (versionCode 21) — koreksi jalur kontrol Fast Charging v1.52
- Jalur plafon v1.52 dikembalikan: 16 node per base (battery, usb, main) + qcom-battery restricted_current, restricted_charging, restrict_chg. Setiap node lewat journal kepemilikan, readback, dan pemulihan ke nilai awal. Tidak ada chmod.
- Penolakan satu node tidak lagi menggugurkan seluruh jalur. Node yang ditolak masuk denylist; status per node ada di `nodes_ok` / `nodes_total`.
- HOLD: ce (utama) lalu input_suspend (cadangan v1.52, bertumpuk). fcc dan vmax tetap dikecualikan (lihat FC-V8-KOREKSI.md).
- Efek plafon (`effect_state`: WITHIN_LIMIT / CHECKING / OVER_LIMIT) dipisah dari readback. APPLIED tetap hanya dari readback.
- Rollback: `rollback-root.sh` memulihkan node milik ROG lewat `fc/backend.sh reset` sebelum folder dihapus; bila pemulihan belum lengkap, rollback berhenti.
- PAYLOAD_VERSION 8 dan install-root VERSION=8 (keduanya wajib sama).
- Status: uji logika 70/70 pada sysfs palsu. Belum diuji di perangkat, belum dibangun APK.

## Version 0.3.9-dev9 (versionCode 22) — node qcom sesuai perangkat vayu
- Pengukuran perangkat: `restricted_current`/`restricted_charging` TIDAK ADA. Node yang ada dan bisa ditulis: `restrict_cur` (= 1000000 µA, batas 1 A aktif), `restrict_chg` (= 0), `parallel_pct` (= 50, tidak disentuh).
- Jalur restricted kini memakai `restrict_cur` (satuan µA, sama dengan v1.52) dan `restrict_chg`. Keduanya lewat journal, readback, dan restore ke nilai awal (1000000 dan 0).
- PAYLOAD_VERSION 9, install-root VERSION=9.
- Status: uji logika 70/70 pada sysfs palsu yang meniru perangkat. Belum diuji di perangkat.

## Version 0.3.9-dev10 (versionCode 23) — ekspor log diagnostik
- Perintah baru `export`: menulis `rog-fc-export-<waktu>.txt` ke /sdcard/Download (berisi status, config, jurnal, node, nilai sysfs, dan 800 baris log terakhir).
- Setiap klik perintah FC dicatat sebagai `CMD <aksi> <arg>` di log. `tick`, `applied`, `status`, dan `export` tidak dicatat agar log tidak penuh.
- Batas log naik dari 300 ke 2000 baris (dipotong ke 800).
- Tidak ada perubahan UI. Ekspor dipanggil dari Termux.
- PAYLOAD_VERSION 10, install-root VERSION=10.

## Version 0.3.9-dev11 (versionCode 25) — ekspor logcat & dmesg
- Ekspor (tombol dan `backend.sh export`) juga memuat logcat yang difilter ke aplikasi dan FC, logcat semua tag (1500 baris terakhir), dan dmesg (300 baris terakhir).
- PAYLOAD_VERSION 11, install-root VERSION=11. Tanpa perubahan UI.
- Uji logika 76/76 pada sysfs palsu.

## Version 0.3.9-dev12 (versionCode 26) — perbaikan status & integritas
- node_write membaca ulang sampai 2 detik setelah tulisan diterima (sysfs vendor bisa menerapkan nilai terlambat). Node read-only tetap gagal cepat.
- cap_try memeriksa kepemilikan jurnal sebelum memberi label PREEXISTING. Node yang sudah dimiliki dan terbaca benar tidak lagi dianggap gagal.
- service.sh memuat penanda author (Kynos88), sehingga tidak ada lagi "Penanda author hilang".
- integrity.sha256 dibuat ulang dari file final.
- BatterySensorReader melewati direktori yang tidak bisa di-stat; pembacaan root tetap menjadi cadangan.
- PAYLOAD_VERSION 12, install-root VERSION=12.
- Uji logika 76/76 pada sysfs palsu. Belum diuji di perangkat.

## Version 0.3.9-dev13 (versionCode 27) — hapus fallback lower-only dari jalur default
- Pesan KERNEL_LIMITED (kebijakan DEV7) hanya berlaku bila legacy_mode=lower. Mode default (orig) tidak menolak karena nilai node battery/constant_charge_current_max.
- Keberhasilan charge ditentukan oleh hasil apply_limit (restrict_cur, restrict_chg, dan node lain lewat jurnal), bukan oleh node battery saja.
- Pesan gagal menyebut jumlah node yang lolos readback.
- PAYLOAD_VERSION 13, install-root VERSION=13, integrity.sha256 dibuat ulang.

## Version 0.3.9-dev14 (versionCode 28) — nilai target yang sudah berlaku
- Jika node plafon sudah bernilai target tapi dimiliki pihak lain (PREEXISTING), charge tidak lagi gagal. Hasilnya OK dengan keterangan bahwa nilai itu bukan tulisan ROG.
- Tidak ada klaim kepemilikan untuk node PREEXISTING. Tidak ada CAP_ACTIVE untuk kasus itu.
- PAYLOAD_VERSION 14, install-root VERSION=14, integrity.sha256 dibuat ulang.
- Uji logika 76/76 pada sysfs palsu.

## Patch DEV15 — Fast Charging: readback kalah balapan bukan penolakan permanen
- `node_write` membedakan dua kegagalan: `echo` ditolak kernel/izin (NW_WHY=echo) vs readback berbeda setelah tulis (NW_WHY=readback).
- `cap_try`: readback berbeda → status `UNVERIFIED`, TIDAK masuk denylist, dicoba lagi pada aksi berikutnya. Hanya penolakan `echo` yang masuk denylist (`FAIL`).
- `take_reason()`: pesan log jujur ("ditolak kernel/izin" vs "kemungkinan diubah pihak lain").
- Pesan ERR plafon: bila ada node UNVERIFIED → "belum terverifikasi" (tanpa tag UNSUPPORTED); UNSUPPORTED hanya bila semua penolakan berasal dari kernel.
- Tidak ada chmod, tidak ada perubahan thermal, tidak ada perubahan SELinux, tidak ada penghapusan fitur.
- Uji: tests/fc/run.sh ditambah S7d (kalah balapan tidak masuk denylist; aksi berikutnya OK).

## Patch DEV16 — Fast Charging: buka mode empat node input secara terbatas (dijurnal)
- Hanya empat node: `usb/hw_current_max`, `usb/current_max`, `battery/constant_charge_current_max`, `main/current_max`. Mode asli (contoh 444) dicatat di `mode.journal` sebelum `chmod 0644`.
- Mode dipulihkan oleh `restore_stock` (charge off/def, reset, rollback) dan bila semua node gagal.
- Tidak ada `chmod 777` global, tidak ada perubahan ambang suhu (temp_hot/temp_warm/temp_cool), tidak ada loop tulis buta, tidak ada perubahan SELinux.
- Uji: tests/fc/run.sh S7e (mode dibuka, jurnal mencatat, dipulihkan). 86/86 PASS di sandbox; belum diuji di perangkat.

## Patch DEV17 — Ekspor diagnostik lebih lengkap (tanpa perubahan logika charging)
- Ekspor menambahkan: JOURNAL mode, MODE (izin file empat node), dan node SYSFS baru: charge_control_limit(_max), sw_jeita_enabled, dc_thermal_levels, charger_temp_max, step_charging_enabled, input_current_limited, usb/type, usb/hw_current_max, usb/pd_current_max, dc/present, dc/input_suspend, qcom fcc_stepping_in_progress.
- Tidak ada perubahan ambang suhu, chmod, atau pola tulis.

## Patch DEV18 — Perbaikan dari ekspor 06:54
- Mode file (444→644) hanya dibuka pada aksi pengguna (CAP_RETRY=1), tidak lagi pada setiap tick. Sebelumnya mode berubah setiap ~6 detik.
- Status OK plafon hanya bila nilai efektif (terendah dari battery/constant_charge_current_max, main/constant_charge_current_max, usb/hw_current_max, qcom restrict_cur) mencapai target. Jika tidak, ERR dengan node penyebab.
- Temuan: chmod 644 tidak cukup; penulisan tetap ditolak kernel/izin. Penyebab belum diketahui (SELinux tidak tercatat di dmesg; kemungkinan dontaudit atau atribut kernel).

## Patch DEV19 — UI Fast Charging (visual saja)
- Preset arus (1000–6000 mA) diberi indikator aktif sesuai batas arus tersimpan (`fcHighlightPreset`). Perintah, jurnal, readback, dan logika tidak berubah.
- Tidak ada logika dari modul pihak ketiga (chmod 777, penulisan buta, perubahan thermal, spoof).

## Patch DEV20 — UI Fast Charging dirapikan (visual saja)
- Keterangan kecil di bawah judul setiap fitur dihapus. Status hasil backend tetap.
- Baris "Hardware readback..." dan kartu "CONTROL NOTES" dihapus. Baris "Catatan:" di ringkasan FC dihapus.
- Logika tidak berubah.

## Patch DEV21 — Gaya UI Fast Charging (visual saja)
- Preset arus dalam panel segmented; preset terpilih berwarna aksen penuh.
- Chip "BATAS xxxx mA" di kartu batas arus, mengikuti preset dan input.
- Logika tidak berubah.

## DEV22 — Fast Charging Patch17 backend correction
- Replaced multi-node legacy FCC writes with QCOM-first, single-FCC fallback strategy.
- Removed sysfs chmod behavior; added separate QCOM ownership journals and safer restore handling.
- Fixed Smart FC ownership/readback continuity and truthful restore/apply error reporting.
- Added selected FCC backend to the existing FC status line.
- Added 20-case fake-sysfs Patch17 regression script. Physical device verification remains required.
