# CHANGELOG — ROG MANAGER 8.8.1 Beta-0.4 (source iteration)

## P1 — FC uninstall recovery

- FC uninstall now writes a persistent `uninstall.pending` gate before stopping services. The FC daemon refuses to restart while that marker exists, and backend mutation commands are blocked except `shutdown_restore` and read-only diagnostics.
- Uninstall checks daemon shutdown before restoring. If any daemon cannot be stopped, restoration is deferred instead of racing a live writer.
- A failed `shutdown_restore` no longer proceeds to APK uninstall or temporary/ownership cleanup. APK, HOLD, ownership journals, AIO ownership markers and pending marker are preserved.
- Added `fc-recovery.sh`, copied outside the removable module to `/data/adb/service.d/rogmanager-fc-recovery.sh`. It uses a lock, bounded boot/PackageManager waits, one restore attempt per boot, journal/HOLD verification, and retains itself on failure.
- Recovery removes AIO ownership markers only after verified restoration. If PackageManager is not ready, the APK, hook and pending marker remain for the next boot; the hook is removed only after PackageManager confirms the APK is absent.
- `shutdown_restore` now verifies all ownership journals and HOLD are cleared before returning success; stale restore-failure state is cleared only after the journals are empty.

## P1 — package migration

- Reordered migration: install/update the new `com.kynos88.rog` package first, verify `pm path`, exact versionCode and installed APK SHA-256, then attempt legacy `com.kynos88.rogbattery` removal.
- Missing APK, unavailable PackageManager, install failure or verification failure retains the old package.
- Legacy cleanup is bounded, idempotent and deferred if the legacy process is active; the next boot retries.

## P2 — release metadata and tests

- APK `889 / 8.8.1 Beta-0.4`; AIO `459`; ROG engine `440`; AIO stage `34`; standalone payload `29`; FC payload `33`.
- `fc_policy_version` remains `2`; no policy schema change occurred.
- Regenerated FC `integrity.sha256` for the changed backend/service payload.
- Added FC uninstall recovery and package migration regression suites; expanded stage migration coverage to Beta-0.3 marker 32.
- Synchronized release identity and AIO template documentation.

## P2 — FPS/QS and theme investigation

- Existing FPS QS behavior remains overlay-only, label `FPS OVERLAY`, and reads live overlay visibility. No recording start/stop action is introduced.
- Static QS theme regression contract added. Source inspection found Glass Studio only writes app-local `rog_ui` preferences and recreates the app activity; it does not issue SystemUI overlay, density, resolution or font-scale commands. Actual QS tile sizing remains DEVICE TEST REQUIRED because SystemUI owns tile dimensions.

## Unchanged by design

- Native four-tab navigation and existing feature set are retained.
- No MainActivity rewrite, Sound Control, Auto Gaming, CPU/GPU tuning cards or unrelated feature additions.
- FC OFF default and `constant_charge_current` write prohibition remain unchanged.


## Build follow-up — Kotlin compile fixes (2026-12-03)

- Added the missing `android.os.Build` import used by Debug Report device/app metadata collection.
- Restricted `TemperatureStatsStore.formatSnapshot` to module-internal visibility because its `ThermalRange` parameter is internal. This aligns API visibility without changing runtime behavior or call sites.
- These fixes address the two Kotlin compiler diagnostics reported by the first Termux build. A successful APK build still requires a fresh Gradle run in the user's Termux environment.

## BUILD08 preparation fixes (source patch, not yet an installable release)
- Replaced the first-run video welcome dialog with a two-slide welcome banner slideshow using the existing `rog_header_banner` artwork. The original welcome title/mark and Skip/Continue actions remain; no `TextureView` or `MediaPlayer` is created.
- Removed the obsolete `welcome_intro.mp4` resource to prevent the old video path from being packaged again.
- Updated Toast Helper setup to resolve the actual `MAIN`/`LAUNCHER` component(s) through PackageManager and disable only those components. The package and broadcast receiver remain enabled; component state is logged for verification.
- Fixed AIO staging to create `/data/adb/rogbattery-backups` with mode `0700` before creating the versioned staging backup, preventing `STAGE_FAILED|backup_mkdir` on a fresh install.
- Updated the AIO packaging script to generate `BUILD-MANIFEST.txt` from the exact APK/module/payload artifacts rather than carrying forward stale metadata.
- Added `tests/build08-regression.sh` and `tests/welcome/welcome-slideshow-audit.sh` for welcome, Toast Helper, and backup-parent contracts.

**Release status:** source-level patch only. A matching APK must be rebuilt and device-tested before producing/installing a BUILD08 AIO ZIP. The current Beta-0.4 APK still contains the old welcome-video implementation and must not be repackaged as if these Kotlin changes were included.

## HF15-R2 synchronization repair

- Added tri-state PackageManager probing (PRESENT / ABSENT / ERROR) to the AIO uninstall and FC recovery source templates. Binder/PM errors are never interpreted as package absence.
- Aligned AIO runtime payload to the canonical app source assets. The supplied APK still differs in `assets/payload/rog/toast_install.sh`; the packager now rejects this stale APK instead of silently creating a mismatched pair.
- Retained the BUILD08 AIO service implementation, including creation and permissioning of the backup parent directory.
- Incremented APK versionCode from installed 889 to 890 because the embedded root payload changes; AIO module versionCode is 459 and AIO stage marker is 34 so the corrected runtime payload is restaged. ROG engine remains 440; standalone payload remains 29; FC payload remains 33.
- Device install/reboot/uninstall tests are not claimed by host validation.
