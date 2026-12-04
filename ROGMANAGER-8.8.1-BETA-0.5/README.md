# ROG MANAGER 8.8.1 Beta-0.5

**Product:** ROG MANAGER  
**Release:** `8.8.1 Beta-0.5`  
**Android package:** `com.kynos88.rog`  
**APK versionCode:** `891`  
**KernelSU module ID:** `rog_manager_aio`  
**AIO module versionCode:** `460`  
**Author:** Kynos88

## Release identity and pairing

The APK and KernelSU AIO module are one paired release and MUST carry the same user-facing version string: **8.8.1 Beta-0.5**. Their platform-specific version codes are independent and must only increase within their own platform. Never pair APK Beta-0.1 with an AIO package from another beta number. The next source/build iteration is Beta-0.6, Beta-0.7, and so on. Do not label a build FINAL until all release gates in this README pass.

## Features in this source line

- Native Battery, Charging, ROG, and FPS sections.
- Battery monitor and session telemetry.
- Battery / Balance / Gaming modes and per-app profiles.
- Device Faker integration.
- Fast Charging requested-current controls (1A–6A) and Charge Limit.
- FPS overlay, recording, history, and Quick Settings tiles.
- Welcome slideshow and root Debug Report export with section status and recent service/backend logs.

## HF6-derived changes included in Beta-0.1

- Fast Charging ON/OFF and Requested Current changes are immediate; no FC APPLY action is required.
- Charge Limit OFF is immediate; enabling/changing thresholds remains APPLY-based.
- Dashboard distinguishes measured NOW current, requested Fast Charging current, and Charge Limit percentage.
- HOLD uses the `battery_charging_enabled` (`ce`) node only for new holds; `input_suspend` fallback is not used.
- HOLD verification waits up to 8 seconds and requires two consecutive low-current samples.
- Failed HOLD verification rolls back its ownership journal and reports failure.
- Owned HOLD is preserved through ambiguous `Not charging` state and daemon reapply; unplug release is debounced.
- Debug Report collects daemon identity, payload version, FC config, ownership journals, last tick, and root service/backend logs.
- Header banner height is fixed at 132dp and its image is stored under `drawable-nodpi`.
- GPU live polling avoids repeated non-root devfreq reads.

## Beta-0.5 updates

- Added a dedicated Fastcharging RESET / ROM DEFAULT action. It disables only the manual FCC cap and restores only ROG-owned FCC nodes; Charge Limit settings/reasons, configured capacity and session history are not changed.
- Toast Helper preserves any existing data-app/update copy. The AIO adds a narrowly scoped post-fs-data `restorecon`/`chcon` attempt for the bundled helper directory and APK; PackageManager scan and SELinux AVC still require device validation.
- Dragging the compact FPS bubble now expands it on release while preserving the new position and restarting the 3-second idle-collapse timer.
- Welcome slide 1 combines the uploaded animated GIF with the exact Qog_K infinity-chip/digital-mask artwork from the source archive; the ASUS ROG eye logo is not used. Slide 2 retains the static banner; both slides use FIT_CENTER and the requested title/ROG typography.

## Beta-0.4 updates

- FC uninstall now blocks daemon restart and FC mutations while restoration is pending. Failed restore preserves the APK, HOLD, ownership journals and AIO markers, then installs a persistent boot recovery hook. APK removal waits for verified restoration and PackageManager confirmation.
- Recovery is idempotent, lock-protected and bounded to one attempt per boot. It keeps the hook and journals on failure and does not touch nodes that no longer match ROG's owned value.
- Legacy package migration now installs and verifies `com.kynos88.rog` (PackageManager path, exact versionCode and SHA-256) before removing `com.kynos88.rogbattery`. Missing APK, PM/install/verification failures and active old processes defer cleanup.
- FPS QS remains overlay-only with label `FPS OVERLAY`; hiding the overlay does not stop recording. Added a QS theme contract test.
- Source review found Glass Studio only updates app-local preferences and recreates the app activity. No global SystemUI overlay, display density, resolution or font-scale command was found. Live QS tile dimensions still require device verification.
- Release identity: APK 891, AIO 460, ROG engine 441, stage 34, standalone payload 29, FC payload 34; `fc_policy_version` remains 2.

See `CHANGELOG-BETA-0.5.md`, `CHANGED-FILES-BETA-0.5.md`, and `TEST-REPORT-BETA-0.5.md` for the current implementation and validation status. Beta-0.4 records remain historical references.

## Logging contract

The runtime uses distinct logs so a missing daemon log is not confused with an empty backend event log:

| Log | Purpose |
|---|---|
| `/data/adb/rogbattery/logs/aio-service.log` | AIO staging, APK install/verification, module startup and conflict decisions |
| `/data/adb/rogbattery/logs/fc-service.log` | FC service stdout/stderr capture |
| `/data/adb/rogbattery/logs/rog-service.log` | ROG service stdout/stderr capture |
| `/data/adb/rogbattery/logs/bootstrap.log` | Legacy-module guard decisions from standalone boot hook |
| `/data/adb/rogbattery/fc/daemon.log` | FC daemon lifecycle, startup, coordinator and retry messages |
| `/data/adb/rogbattery/fc/fastcharge.log` | FC backend actions, HOLD verification, restore and error events |

The FC backend, FC daemon, and AIO supervisor keep bounded primary logs (rotate after 2,000 lines, retaining the newest 800 lines). If a primary log cannot be appended, the writer attempts a fallback under `/data/local/tmp/`. The app's **Generate Debug Report** action must include these logs (when present), show unavailable/missing files explicitly, and retain collection status per section. It must not silently report a log section as successful when root collection fails. Debug reports are user-exported only; no automatic upload is performed.

## Build on Android / Termux

Requirements: JDK 17+, Gradle compatible with the project, Android SDK platform 36, and build-tools with `apkanalyzer` / `apksigner` recommended.

```sh
cd /path/to/ROGMANAGER-8.8.1-BETA-0.5
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
bash build-termux.sh
```

Expected APK: `app/build/outputs/apk/debug/app-debug.apk`; the script copies a named build to `/sdcard/Download/ROGMANAGER-8.8.1-BETA-0.5.apk` when available and validates version metadata when `apkanalyzer` exists.

## Validation and release gates

Run the relevant scripts under `tests/`, including FC logic, CE verification, UI regression, Debug Report contract, logging/release contract, localization, and AIO staging/uninstall tests. Shell scripts must pass `sh -n`. APK compilation, APK/AIO pairing, install/update, physical-device HOLD/reboot, and uninstall/rollback must be reported separately; mock/static PASS is not device PASS.

**Current status:** Beta-0.5 source integration only. No APK or final AIO ZIP has been built in this workspace. Gradle and Android SDK platform 36 are unavailable here; build on Termux, verify signer continuity, then package the AIO from the exact APK. Physical-device tests remain pending.

## Safety

- Do not disable OEM thermal protections.
- Do not write USB ICL or `constant_charge_current` on the target vayu device.
- FC changes must use ownership journals and restore only values still owned by this backend.
- Do not manually delete `/data/adb/rogbattery` during rollback testing.
