# ROG MANAGER v79 — FPS Recorder & History

Baseline: source V76 (`ROGMANAGER-V76-UI-CPU-ROG-AUDIT-SOURCE`).
Version: `versionCode=79`, `versionName=0.3.9-dev59-fps-recorder-history`.

## Audit findings corrected

1. **Root command timeout was ineffective.** The old `rootOut()` called `readText()` before `waitFor()`, so a blocked root command could block indefinitely. V79 drains stdout on a separate daemon thread and enforces a process timeout.
2. **Daemon cleanup could disable SurfaceFlinger timestats without checking ownership.** V79 disables it on cleanup only if this daemon enabled it, removes stale stats, and no longer uses broad `pkill -f` matching. Stop targets the PID recorded by this daemon and verifies its command line.
3. **Daemon could remain indefinitely in standby.** It now avoids `dumpsys` while idle, clears stale target state after the client heartbeat expires, and self-exits after 300 seconds of standby. A subsequent start recreates it.
4. **FPS and frame-time stats were disconnected.** The daemon now retains the latest timestats dump for the app to parse; the existing `FpsTimeStatsParser` is wired into session recording for dropped frames, janky frames, and histogram-based frame-time P1/P0.1 low when the dump contains sufficient samples. Unknown counters are stored as `-1`, not falsely reported as zero.
5. **Active duration counted paused/background time.** Session duration now uses elapsed realtime between valid samples, caps long gaps, and closes active intervals when FPS pauses or recording stops.
6. **Missing telemetry was falsely stored as 0.** Missing battery/CPU/SoC temperatures, GPU clocks, and watts use `-1` sentinels. Voltage/current are range-checked before deriving watts.
7. **History writes could report success when SharedPreferences commit failed.** Save success now reflects the actual synchronous commit result. History retains at most seven sessions and performs non-destructive migration from legacy `fps_history/records`.
8. **Android 13+ dynamic receiver registration needed an explicit export flag.** History receiver is registered `RECEIVER_NOT_EXPORTED` on API 33+.

## Delivered FPS changes

- Single-instance shell daemon with heartbeat, stale target recovery, standby, and five-minute idle self-exit.
- Foreground package tracking and SurfaceFlinger timestats capture.
- Root process timeout and PID-scoped stop/cleanup.
- Session metrics: min/max/average, variance, standard deviation, P5/P1/P0.1 FPS sample lows, frame-time P1/P0.1 lows when available, jank/drop counters when available, active duration, temperatures, CPU/GPU clocks, and power.
- Seven-session history, legacy migration, native history activity, multi-panel telemetry graph, and PNG export to `Pictures/ROG_MANAGER`.
- Main UI entry: `RIWAYAT FPS & GRAFIK`.

## Scope protection

Only FPS-related Kotlin, FPS daemon, manifest activity declaration, MainActivity FPS history entry, app version metadata, and FPS audit tests/docs are changed. ROG Switcher, Fast Charging, Device Faker, Toast Helper, Battery Monitor, root bridge, and unrelated UI/backend files remain identical to V76. GPU governor behavior is untouched.

## Validation performed

- `sh -n app/src/main/assets/fps/fps_daemon.sh`: PASS.
- `FpsTimeStatsParser.kt` standalone Kotlin compile: PASS.
- Synthetic parser audit (two package layers, dropped/jank counts, P1/P0.1 histogram): PASS.
- XML manifest parse and ZIP integrity: PASS.
- Fast Charging logic tests: 26/26 PASS.
- Tuning tests: 64/64 PASS.
- Device Faker tests: 42/42 PASS.
- Localization audit: PASS.
- UI dashboard checks: five existing failures reproduced identically on unmodified V76 baseline (Battery card assertions, kernel-backed zRAM assertion, and APK UI4 version assertion); these are not new V79 regressions.

## Not yet verified

- Full Gradle/Android compilation and APK build were not possible in this environment because Gradle and Android SDK `android.jar` are not installed here.
- No device runtime test has been performed. Build on Termux and validate on the POCO X3 Pro before installing.
- FPS collection remains a shell daemon, not a native C daemon.
- This revision uses the existing root `su` execution path; Shizuku UserService fallback is not included.
- Frame-time low/jank/drop metrics remain unavailable (`-1` in JSON and `—` in UI) if SurfaceFlinger does not emit the required histogram/counters.
