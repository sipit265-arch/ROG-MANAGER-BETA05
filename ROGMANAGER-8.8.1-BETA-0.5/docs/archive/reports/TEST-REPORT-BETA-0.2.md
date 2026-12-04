# ROG MANAGER 8.8.1 Beta-0.2 — Source Validation Report

**Date:** 2026-12-01  
**Source basis:** original `8.8.1 Beta-0.1` full source, not HF5 or the rolling-window telemetry hotfix.  
**Target:** POCO X3 Pro (vayu), Android 16 / KernelSU.

## Screenshot review
All 12 supplied ImgBB screenshots were opened and visually reviewed. Confirmed visible issues:
- Statistics Capacity dialog displayed Indonesian text (`Kapasitas diset 6000 mAh`).
- Charge Limit dialog displayed mixed Indonesian/English text.
- Fast Charging dialog displayed mixed Indonesian/English text.
- ROG/notification temperature MIN/AVG/MAX represented accumulated samples rather than all relevant sensors in one instantaneous snapshot.
- Fast Charging summary used `verified` after FCC limit read-back, which could be interpreted as proof of fast-charge protocol negotiation despite low measured current/power.
- CPU detail displayed repeated/current per-core frequency values; CPU card and detail needed a faster live current-frequency path and stale-value clearing.
- Home Diagnostics exposed a Generate Debug Report action but did not expose a compact persistent history card in the page itself; history was available only through a dialog action.

## Changes implemented in source
- Added `ThermalSnapshotReader` for one-pass, independent CPU/GPU sensor aggregation.
- Added 1-second thermal snapshot refresh on a worker thread.
- ROG temperature rows and notification now use same-snapshot NOW/MIN/AVG/MAX values.
- CPU current-frequency polling now runs on a 500 ms worker schedule; failed samples clear stale per-core NOW values.
- Added legacy Indonesian backend response normalization and expanded localization audit cases.
- Clarified FCC status semantics; an applied/read-back limit is not represented as negotiated fast charging.
- Added Home Diagnostics Recent Debug Reports card with local count/latest report summary and history action.
- Bumped APK source metadata to Beta-0.2 / versionCode 887.

## Executed checks
- Localization Kotlin audit: **21/21 PASS**.
- Same-snapshot telemetry contract: **12/12 PASS**.
- English localization regression: **15/15 PASS**.
- Debug Report UI/history contract: **17/17 PASS**.
- UI regression audit: **14/14 PASS**.
- Merged dashboard contract: **20/20 PASS**.
- FKM integrated Home contract: **20/20 PASS**.
- Logging/release contract: **8/8 PASS**.
- CPU frequency selection audit: **6/6 PASS**.
- FC logic mock regression: **39/39 PASS**.
- Charge Limit CE verification mock: **4/4 PASS**.
- Quick Settings overlay regression: **10/10 PASS**.
- **Total selected static/mock assertions: 186 PASS / 0 FAIL.**
- New ThermalSnapshotReader + UiLocalization Kotlin compilation with a minimal Android Context stub: **PASS**.
- `sh -n` syntax validation for APK payload and AIO template shell scripts: **PASS**.

## Not executed / release blockers
- Full Android Gradle build: **NOT RUN** — Gradle executable is not installed in this environment.
- APK install/runtime on POCO X3 Pro: **NOT TESTED**.
- CPU 500 ms, GPU 1 second and thermal 1 second timing under real device load: **NOT DEVICE-VERIFIED**.
- Thermal sensor accessibility/completeness on the target ROM: **NOT DEVICE-VERIFIED**; inaccessible sysfs zones are ignored rather than fabricated.
- Fast-charge protocol negotiation: **NOT TESTED**; UI wording is deliberately limited to FCC limit read-back.
- Companion AIO Beta-0.2 package and embedded APK: **NOT BUILT / NOT INSTALLABLE**. Do not flash the previous AIO Build05 package as a Beta-0.2 pair.

Static/mock checks do not prove hardware behavior. A matching Beta-0.2 APK and AIO package still require a proper Android build environment, source/payload synchronization, installation, reboot, and rollback tests.
