# DEV39 UI4 — FKM Integrated Home

Version: `57` / `0.3.9-dev39-ui4-fkm-integrated-home`

## Applied

- Removed the standalone Live Monitor destination, its floating action button, refresh loop, reader/page source files, and dedicated test.
- Simplified main navigation to Home, Charging, ROG, and FPS. Home remains the merged HOME/Dashboard destination.
- CPU and GPU cards open their dedicated read-only detail pages.
- Memory card opens a Memory detail page. RAM values now use `ActivityManager.MemoryInfo` (`totalMem` and `availMem`) on the dashboard worker, matching FKM's RAM measurement method. zRAM continues to use kernel `mm_stat` and `disksize` data.
- System card opens a System detail page and displays available load average, entropy, uptime, Deep sleep, WireGuard version, kernel release, full `/proc/version`, build user/host, compiler, build date (when present), and architecture.
- Battery dashboard card keeps the FKM layout: capacity, percentage, status, health, temperature, and one Battery Monitor button.
- Battery Monitor opens an in-Home monitor detail page with Screen on/off, Active drain, Deep sleep, Idle awake/drain, current session information, Options, and Reset Statistics.
- The existing Battery Monitor Options dialog remains available from the monitor page; its statistics shortcut now opens the monitor detail page rather than session history.
- Existing ROG-specific Home controls, root engine, charging, ROG profiles, FPS recorder, and tuning/backend sources are retained.
- APK version bumped to 57 / `0.3.9-dev39-ui4-fkm-integrated-home`.

## Performance / safety

- `ActivityManager.MemoryInfo` is read on the existing dashboard worker, not the main thread.
- Root/proc/sysfs dashboard reads remain on the dashboard worker.
- The existing one-second UI refresh uses cached snapshots; it does not perform root or sensor reads directly on the main thread.
- No tuning, Fast Charging, GPU governor, KernelSU module, or device configuration writes were added.

## Validation

- UI4 integrated Home checks: 20/20 passed.
- Device Faker regression suite: 42 passed, 0 failed.
- Tuning Engine regression suite: 64 passed, 0 failed.
- Fast Charging logic/smoke suite: 26 passed, 0 failed.
- Installer root guard: 6 passed, 0 failed.
- Localization audit passed.
- DeviceDashboardReader Kotlin compile check passed using minimal Android API stubs.
- Full Android APK build was not run in this environment because Android SDK / Gradle build environment is unavailable. Build on Termux with `bash build-termux.sh`.
- Legacy Fast Charging v1.52 mass-node test was attempted but did not pass in this environment (fixture/test harness failures); no Fast Charging source was changed in this UI4 patch.

## Scope boundary

This archive is a source package, not a compiled APK or installable AIO ZIP. No device installation, module replacement, root write, or reboot was performed.
