# ROG MANAGER V89 — Audit & Patch Update

Baseline: uploaded `ROGMANAGER-V87-HOTFIX05-APK87-SOURCE.zip` (versionCode 87). This package is a source patch baseline, not a verified device build.

## Applied source changes

1. **Game task / Recent Apps detection** — `gamed.sh::game_task_in_recents()` now parses only the `Recent tasks:` section and compares the exact package from each `Recent #N` task's `A=` field. It no longer searches the entire `dumpsys activity recents` output, where `mHiddenTasks` can retain a swiped-away package and block Game Ended restoration.
2. **Glass Studio custom wallpaper palette** — `glassAppBackground()` now keeps the custom wallpaper as its base layer and composes the selected palette gradient, glow layers, and optional dot texture above it. The previous early return skipped all palette effects whenever custom wallpaper mode was active.
3. **Version metadata** — bumped source metadata to versionCode 89 / `0.3.9-dev69-v89-hotfix07-recents-glass-palette`.

## Audit findings not yet implemented

- **Real-time telemetry IPC**: no unified Telemetry Repository / `FileObserver` / `StateFlow` integration exists in this baseline. Dashboard refresh is still scheduled every second; `DeviceDashboardReader.read()` still performs a root shell snapshot. A daemon IPC migration needs explicit lifecycle, permissions/SELinux validation, heartbeat/lease handling, schema/versioning, and device tests before it can safely replace current readers.
- **FPS daemon**: already exists separately at `assets/fps/fps_daemon.sh`; it has its own lock and atomic tick publication. It should not be replaced by a second generic daemon until the existing FPS lifecycle and consumers are mapped.
- **Service singleton**: `service.sh` has a directory lock, and `gamed.sh` has a data-directory lock. However, a process audit on the target device is still required to determine why two historical `gamed.sh` processes were observed (including their executable paths, parents, and shared `DATA` path). Do not kill processes based only on an old PID file.
- **Glass Studio transaction behavior**: palette-on-custom-wallpaper is fixed in source. Wallpaper picker/reset currently writes preferences before Apply, so Cancel may not fully roll back wallpaper selection/reset. That transactional behavior remains a separate outstanding issue.
- **Dashboard CPU/GPU sampler and selective UI updates**: not migrated to IPC or per-metric StateFlow; must be measured and integrated without rebuilding the dashboard or adding main-thread sensor/root work.
- **FPS HUD requested redesign**: the existing overlay is not yet audited against the full modular HUD specification (pill layouts, per-metric toggles, thermal thresholds, auto-hide, and session peak summary).

## Validation performed in this package

- Shell syntax validation and fixture tests for the new Recent Apps parser are required before device deployment.
- Android Gradle build is not certified by this package; build requires JDK, Gradle, Android SDK platform 36, and Android Gradle Plugin resolution.
- No APK install or on-device test is claimed.
