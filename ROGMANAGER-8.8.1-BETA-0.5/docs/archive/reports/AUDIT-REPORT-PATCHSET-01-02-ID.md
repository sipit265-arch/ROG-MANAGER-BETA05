# ROG MANAGER V87 — PATCHSET 01 + 02 MERGED

> **Koreksi R1 (baseline):** default Glass untuk instalasi baru dikembalikan ke konfigurasi performa V87 original
> (`glassPerformanceMode = true`, `glassTintPercent = 100`, `glassBlurRadius = 22`, gradient asli). Preferensi yang sudah
> tersimpan tidak pernah berubah. Bagian Glass di bawah ini menjelaskan kondisi Patch 02 sebelum koreksi.
> Ketentuan UI4 test dan backlog hardening: lihat `HARDENING-BACKLOG-V87.md` dan `tests/ui/ui4-fkm-integrated-home-check.sh`.


## Status
- Base source: ROGMANAGER-V87-SOURCE-ONLY.zip (versionCode 86, versionName 0.3.9-dev66-v87-cpu-fps-cleanup)
- Patch 01 and Patch 02 applied sequentially to a separate working copy.
- Original uploaded V87 archive was not modified.
- No APK/AIO build and no device installation were performed.

## Patch 01 changes
1. Updated UI4 integrated-home audit assertions to match V87's current Battery card, zRAM source, and version metadata.
2. Hardened `scripts/package-aio-v66.sh`: APK metadata must be independently read; package/version identity, AIO base identity, payload presence and shell syntax are checked; packaged APK hash and module/marker versions are verified.

## Patch 02 changes
1. Game Restore: capture restore target at profile-session start; prefer RESTORE with SYS compatibility fallback; verify `current_mode` after mode command before success toast; add diagnostic logging.
2. ROG CPU cluster current: average per-core `scaling_cur_freq`, fallback to per-core `cpuinfo_cur_freq`, then policy node. No governor or min/max tuning changes.
3. Liquid/Frosted Glass: default backdrop blur and material tuning adjusted for fresh installs; saved Performance preference is preserved. This is not proof of actual blur rendering on the target device.
4. FPS: no code removal was necessary; MINIMAL/FULL selector, CSV export, and Overlay Quick Position were already absent from V87. FULL telemetry remains for FPS history.

## Tests run on merged source
- Patch 02 restore/CPU tests: PASS=9 FAIL=0
- UI4 integrated-home audit: PASS=20 FAIL=0
- Fast Charging logic: PASS=26 FAIL=0
- Patch17 smoke: PASS=26 FAIL=0
- FPS parser audit: PASS (layers=3, selectedFrames=120, dropped=2, jank=4)
- Device Faker: 42 passed, 0 failed
- Tuning engine: 64 passed, 0 failed
- Installer root guard: passed=6 failed=0
- Localization audit: PASS (compiler emitted unused-parameter warnings only)
- Merged dashboard audit: PASS=20 FAIL=0
- Shell syntax: util.sh, backend.sh, game_lib.sh, gamed.sh, gamed.pre-shim.sh PASS
- AIO packager Bash syntax: PASS
- Both original patch files applied cleanly to the V87 source tree.

## Not verified / remaining work
- MLBB/game restore behavior on the actual POCO X3 Pro is not runtime-verified.
- CPU per-core values and refresh latency have not been measured against FKM on-device.
- Glass blur appearance/performance has not been visually tested on-device.
- FG Estimated Capacity algorithm was not changed; it remains a separate audit item.
- Full AIO consistency has not been established. The V66 packager still uses the supplied V64 AIO base with selected payload replacements; this patch only hardens validation and does not convert it into a full fresh AIO build.
- No Android Gradle build, APK signing, installation, or runtime UI test was performed.

## Versioning
The app version metadata remains versionCode 86 / 0.3.9-dev66-v87-cpu-fps-cleanup. This patchset does not bump the app version.
