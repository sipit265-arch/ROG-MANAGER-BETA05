# ROG MANAGER 0.3.9-dev42-ui4-glass-lite (versionCode 62)

Base: v61 (0.3.9-dev41-ui4-glass-lite, versionCode 61). Scope: five approved fixes from the v61 source audit. Nothing else changed.

## P1: CPU snapshot validity (DeviceDashboardReader.kt, read())
- A snapshot replaces `lastGood` only if `endSeen` is true AND at least one core has `mhz != null || maxMhz != null`.
- `hwMaxMhz` alone does not count as an active frequency.
- A read in which every frequency failed keeps the previous valid snapshot (within the 10 s hold window).

## P2: Sensor cache expiry (BatterySensorReader.kt, read / combine / nextExpiry)
- Each field keeps its own `fieldAt` timestamp, set only when that field was actually read.
- A held field is valid while `now - fieldAt < GOOD_HOLD_MS` (10 s); at 10 s it is dropped.
- The cache is served only while `now - cachedAt < CACHE_MS` AND `now < cachedUntil`.
- `cachedUntil` = earliest `fieldAt + GOOD_HOLD_MS` among fields currently held (0 when none).
- A partial later read does not extend the life of other fields.
- Unchanged: root fallback throttle (15 s), retry when a call reads nothing, same `BatterySensorReader.read()` API for MainActivity and BatteryMonitorService.

## P3: ROG apply classification (MainActivity.kt, renderRog)
- "Applied" only when the last apply line starts with `OK|applied|`.
- `OK|applied_partial|...` (GPU skipped): "Partial (not fully applied)".
- `ERR|...` and `ROLLBACK|...`: "Failed".
- Anything else: "Not confirmed". The previous regex (`ERR|LIMITED|fail` anywhere in the line) is removed.

## P4: Apply detail tail (MainActivity.kt, ROOT_SNAPSHOT_SCRIPT)
- `apply_detail` now reads the last 900 bytes of `tuning/last_apply_detail.log` (`tail -c 900`) instead of the first 900 characters.
- The final summary line of the apply output is kept.
- Log writer in mode.sh is not changed.

## P5: Dashboard refresh scheduling (MainActivity.kt, refreshDashboardAsync)
- Periodic refresh returns early when `dashboardBusy` is set; it does not queue another read.
- Forced refresh (`requestDashboardRefresh`, used after mode change and root snapshot) is unchanged: it always sets the flag and starts the worker if idle.
- Single dashboard worker (CAS on `dashboardBusy`) and lost-wakeup-safe re-check in `finally` are unchanged.

## Version
- app/build.gradle.kts: versionCode 62, versionName "0.3.9-dev42-ui4-glass-lite".
- payload/rog/module.prop (module version 438) is not changed.

## Not changed
- Fast Charging backend, ROG Switcher / ROG backend scripts, kernel config, sysfs, KernelSU modules, device config.
- Glass Lite, Native UI, layout, colors, notifications, BatteryMonitorMetrics, BatterySessionEngine, drain format `%/h`, "Deep sleep" wording.

## Not verified on device
- Gradle build (no Android SDK in the audit environment).
- Runtime behavior of the cache expiry and root fallback timing.
- Real apply results (partial/rollback) and their log line order.
