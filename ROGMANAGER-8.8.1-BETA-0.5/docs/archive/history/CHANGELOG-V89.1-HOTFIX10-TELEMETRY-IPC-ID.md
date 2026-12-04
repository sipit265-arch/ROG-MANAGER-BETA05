# ROG MANAGER V89.1 Hotfix10 — FPS Telemetry IPC (Phase 1)

**Version code:** 92  
**Version name:** `0.3.9-dev72-v89.1-hotfix10-telemetry-ipc`  
**Base:** V89.1 Hotfix09 FPS HUD

## Implemented

- Added app-side `TelemetryIpc` repository using `FileObserver` on the app cache `ipc` directory.
- FPS daemon publishes one `telemetry.state` snapshot per tick using a same-directory temporary file followed by atomic `mv -f`.
- Snapshot currently carries FPS tick/line/package, matching per-tick SurfaceFlinger stats (Base64), CPU temperature, SoC temperature, GPU temperature, GPU frequency, and CPU core frequencies.
- Daemon sets snapshot mode to `0644` and changes ownership to the app UID supplied at launch.
- App reads FPS snapshots from the in-memory `AtomicReference`; `FpsDaemon.readLatest()` no longer invokes `su -c` or `RootShellSession` during each FPS poll.
- App writes its own heartbeat in the IPC directory, so the daemon's stale-client check no longer requires a root command on every FPS sample.
- Existing Hotfix09 daemon instances are detected using `ipc.version` and restarted cleanly to enable IPC.
- Version metadata and Termux build validation updated to versionCode 92.

## Deliberately not migrated in this phase

- Battery sensor fallback still uses `RootShellSession` in `BatterySensorReader`.
- `DeviceDashboardReader` still uses its existing root read path.
- Fast Charging notification status still reads the FC backend using `su -c`.
- Battery/current/voltage/charge-limit/GPU-governor fields are not yet added to `telemetry.state`.
- Vector LSPosed module metadata and Device Faker hook replacement are not included. The existing Zygisk binary and root payload remain unchanged.

These are intentionally deferred rather than represented as completed. The next phase should extend the same snapshot contract to battery and Fast Charging, then migrate dashboard readers. Only after that should the LSPosed Device Faker port be attempted.

## Validation performed in this workspace

- FPS daemon regression: **27/27 PASS**, including IPC publication, 0644 mode, and app-UID ownership.
- IPC source contract: **7/7 PASS**.
- Hotfix09 merge regression: **16/16 PASS**.
- Native UI checks: **20/20 PASS** (both merged dashboard and UI4 checks).
- Installer root guard: **6/6 PASS**.
- Fast Charging logic: **26/26 PASS**.
- FPS parser audit: **PASS**.
- Kotlin syntax compile of `TelemetryIpc.kt` against minimal Android API stubs: **PASS**.
- Full Gradle APK build was **not run**: this workspace has no Gradle executable and no Android SDK `platforms/android-36`. The complete app build must be run in Termux using `build-termux.sh`.
- FPS core/HUD JVM audit commands did not complete within the execution window; they are not claimed as passed.

## On-device verification still required

1. Build and install on the POCO X3 Pro.
2. Start the FPS HUD and verify `/data/data/com.kynos88.rogbattery/cache/ipc/telemetry.state` is updated every tick.
3. Verify file owner equals the ROG MANAGER app UID, mode is `0644`, and SELinux permits the app to read it.
4. Verify FPS HUD and FPS history still receive matching tick/package/stats data.
5. Check daemon restart/stop and app-cache cleanup behavior.

Do not remove or disable any legacy module or Zygisk payload during this phase.
