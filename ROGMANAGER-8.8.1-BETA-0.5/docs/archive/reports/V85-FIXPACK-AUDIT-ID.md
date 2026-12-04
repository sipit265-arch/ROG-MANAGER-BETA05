# ROG MANAGER V85 Fixpack — Catatan Perbaikan Source

Tanggal: 23 November 2026
Basis: source V83 + AIO V63 yang tersedia. Source V85 lama tidak tersedia sebagai arsip terpisah; fixpack ini dibuat dari baseline yang benar-benar tersedia.

## Perubahan yang diterapkan ke source

| Area | Perubahan source | Status validasi lokal |
|---|---|---|
| FPS bubble | Compact default, status dot + FPS, tap expand/collapse, auto-collapse 3 detik, `scaledTouchSlop`, timer cancel/reschedule saat drag | Pemeriksaan pola source PASS; perlu uji overlay di Android |
| FPS close | X finalizes/saves, clears target, invokes daemon `kill()` which sends SIGTERM; daemon trap disables timestats; fallback kill/disable remains | Pemeriksaan pola source PASS; perlu tes saat recording aktif |
| History Viewer | Vertical list, max 7 visible sessions, 42dp app icon, app/date/resolution/avg FPS, long-press delete, broadcast reload, detail/back flow | XML parse PASS, Kotlin parser PASS; perlu tes UI |
| Share/Save | Android vector icons | XML parse PASS; perlu tes visual |
| CPU graph | Multi-series CPU graph draws one average endpoint label | Kotlin parser PASS; perlu tes visual |
| Battery current | Notification fallback order: sysfs current_now -> BatteryManager current -> sysfs current_avg; valid 0 remains 0 mA | Source inspection PASS; requires device comparison |
| Charging | Classifier reduced to Android status only; slow/rapid labels and thresholds removed | Search confirms obsolete labels removed from code |
| Charge limit | Main page reads worker-cached charge-limit state; no root poll added to UI thread | Source inspection PASS; requires charge-limit runtime test |
| First launch | First Launch dialog; `su -c id -u` approval path shared by KSU/KSU Next/APatch/Magisk; non-root limited mode; notification permission separately | Kotlin parser PASS; requires manager-specific runtime tests |
| Header | APK version from PackageInfo; module version from root `module.prop`; Unknown fallback | Source inspection PASS; requires installed-module test |
| Glass Studio | LIQUID/FROSTED/SOLID selector; existing palettes/settings and performance mode retained | Kotlin parser PASS; requires visual/performance test |
| Toast Helper | `game_lib.sh` loads applet shim for every entry path; broadcast uses foreground explicit receiver and captures/logs result | Shell syntax PASS; real toast appearance cannot be proven without device test |
| AIO packaging | Script replaces APK, syncs four ROG runtime scripts, bumps root module metadata to V64/440, retains remaining V63 payload | Script syntax PASS; full package requires built APK |

## Penting: Toast Helper limitation

Toast Helper is only present as a bundled APK binary in AIO V63. Its Kotlin source and manifest are not part of the provided source archive. This fixpack improves the daemon-side applet path and broadcast diagnostics, but cannot prove that the receiver actually renders a toast until tested on the POCO X3 Pro. `TOAST_BROADCAST_OK` means Android accepted/completed the broadcast, not that the UI toast was visibly displayed.

## Validasi yang berhasil di lingkungan penyusunan

- `sh -n` seluruh shell scripts pada payload source: PASS.
- `bash -n` build/package scripts: PASS.
- XML parse manifest/layout/vector drawables: PASS.
- Kotlin parser checks on changed Kotlin files: no syntax diagnostics detected. This is not an Android compile; Android SDK and Gradle are not installed in this environment.
- Static requirement checks for collapsed FPS bubble, touchSlop, 3s collapse, and daemon termination: PASS.

## Belum dapat dinyatakan lulus

- Android Gradle build dan APK signature/version verification.
- Full visual/native UI regression.
- Runtime FPS daemon and overlay test.
- Real Toast Helper display on app/game switch.
- Charge-limit hold state and current mA comparison against FKM.
- KSU Next and Magisk root prompt tests.
- AIO install/boot regression on the device.

Tidak ada APK yang dibangun atau dipasang di perangkat pada tahap ini. APK version metadata pada source disiapkan sebagai versionCode 84 / `0.3.9-dev64-v85-fixpack`; AIO packaging script targets module V64 / versionCode 440.
