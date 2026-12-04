# ROG MANAGER 8.8.1 Beta-0.5

**Product:** ROG MANAGER  
**Release:** `8.8.1 Beta-0.5`  
**Android package:** `com.kynos88.rog`  
**APK versionCode:** `891`  
**KernelSU module ID:** `rog_manager_aio`  
**AIO module versionCode:** `460`  
**Author:** Kynos88

## Release identity and pairing

The APK and KernelSU AIO module are one paired release and MUST carry the same user-facing version string: **8.8.1 Beta-0.5**. Their platform-specific version codes are independent and must only increase within their own platform. Never pair an APK and AIO package from different beta numbers. The next source/build iteration is Beta-0.6, Beta-0.7, and so on. Do not label a build FINAL until all release gates in this README pass.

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

## Beta-0.5 implementation notes
- Reviewed safe subset of The Next Ultimatum v14 Fastcharging behavior with ownership journaling and independent Charge Limit policy.
- Dedicated Fastcharging RESET releases only ROG-owned FCC controls to ROM/kernel management.
- Toast Helper has a scoped post-fs-data SELinux relabel attempt; data-app copies are preserved.
- FPS compact bubble expands on tap/drag; idle collapse remains three seconds.
- Welcome slide 1 combines the uploaded GIF with the Qog_K artwork.
- CPU dashboard avoids presenting policy caps as measured live clocks.

## Beta-0.4 implementation notes
- English-only normalization for legacy Indonesian backend messages.
- CPU current-frequency worker target 500 ms; failed reads clear stale NOW values.
- CPU/GPU temperature MIN/AVG/MAX are calculated from the same one-second sensor snapshot; NOW equals MAX.
- ROG Performance and notification use same-snapshot thermal ranges.
- FCC read-back wording no longer implies fast-charge protocol negotiation.
- Home Diagnostics includes a visible Recent Debug Reports history card.

See `CHANGELOG-BETA-0.5.md` for the current release change log. The companion AIO package must be updated with the matching Beta-0.5 APK before release pairing is complete.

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

The app's **Generate Debug Report** action must include these logs (when present), show unavailable/missing files explicitly, and retain collection status per section. It must not silently report a log section as successful when root collection fails. Debug reports are user-exported only; no automatic upload is performed.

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

Run the relevant scripts under `tests/`, including FC logic, CE verification, UI regression, Debug Report contract, localization, and AIO staging/uninstall tests. Shell scripts must pass `sh -n`. APK compilation, APK/AIO pairing, install/update, physical-device HOLD/reboot, and uninstall/rollback must be reported separately; mock/static PASS is not device PASS.

**Current status:** Beta-0.5 source integration only. Gradle and Android SDK platform 36 are not available in this workspace, so APK compilation, signer continuity, paired AIO ZIP generation, and POCO X3 Pro runtime tests remain NOT PERFORMED. The Termux build script outputs `ROGMANAGER-8.8.1-BETA-0.5.apk`; the AIO packager expects APK versionCode 891 and module versionCode 460.

## Safety

- Do not disable OEM thermal protections.
- Do not write USB ICL or `constant_charge_current` on the target vayu device.
- FC changes must use ownership journals and restore only values still owned by this backend.
- Do not manually delete `/data/adb/rogbattery` during rollback testing.
