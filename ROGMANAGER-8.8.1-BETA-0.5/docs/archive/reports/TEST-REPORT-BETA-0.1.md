# ROG MANAGER 8.8.1 Beta-0.1 — Full Source Audit & Test Report

**Audit date:** 2026-12-01  
**Release identity:** APK and KernelSU AIO both `8.8.1 Beta-0.1`  
**Target device:** POCO X3 Pro (vayu), Android 16 / KernelSU  
**Scope:** Source metadata, README/changelog alignment, Debug Report log collection, shell syntax, static and mock suites.

## 1. Release identity

| Item | Value |
|---|---|
| APK display version | `8.8.1 Beta-0.1` |
| APK package | `com.kynos88.rog` |
| APK versionCode | `886` |
| AIO display version | `8.8.1 Beta-0.1` |
| AIO module ID | `rog_manager_aio` |
| AIO versionCode | `455` |
| AIO stage version | `31` |
| FC payload version | `31` |

APK and AIO display labels now match exactly. Android and KernelSU version codes remain independent and must increase monotonically in their respective systems.

## 2. Changes and fixes documented in this release

### Fast Charging
- Fast Charging ON/OFF sends an immediate backend command; there is no separate FC APPLY action.
- Requested Current presets cover 1A–6A and apply immediately while Fast Charging is enabled.
- Charge Limit OFF is immediate; enabling and threshold edits remain APPLY-based.
- Dashboard distinguishes measured NOW current, requested Fast Charging current, and Charge Limit percentage.
- Charger detection uses the coordinator's `ST_RAW` state.

### Charge Limit / HOLD
- New HOLD operations use `battery_charging_enabled=0` (`ce`) only; no `input_suspend` fallback for new holds.
- Verification runs for up to 8 seconds and requires two consecutive low-current samples.
- Failed verification rolls back the ownership journal and logs failure.
- An owned HOLD survives ambiguous `Not charging` state and is reapplied during daemon recovery.
- Unplug release requires three confirmed Discharging ticks with USB/DC external-power signals absent.
- Configuration values are range-checked and safe defaults are used for invalid values.

### UI / diagnostics
- Header banner height is fixed at 132dp; the image is stored under `drawable-nodpi`.
- GPU live polling avoids repeated non-root devfreq reads.
- Debug Report now collects AIO supervisor, ROG service, FC service, FC daemon, FC backend, runtime config, ownership journals, last tick and error logs.
- Missing/unreadable log files are explicitly marked instead of silently being treated as collected.
- Debug Report collection retains per-section status and timeout handling; reports are user-exported only.

### Logging reliability
- Primary log paths are documented in both APK and AIO READMEs.
- AIO supervisor, FC daemon and FC backend primary logs rotate after 2,000 lines and retain the newest 800 lines.
- If appending to a primary AIO/FC daemon/backend log fails, the writer attempts a `/data/local/tmp/` fallback log.
- AIO child stdout/stderr remains captured in `rog-service.log` and `fc-service.log`.
- Debug Report includes the primary and fallback log locations.

### Documentation / release management
- APK `versionName` and AIO `module.prop` version are unified to `8.8.1 Beta-0.1`.
- Build script and UI regression assertion check the same APK version label.
- APK README, AIO README, changelog, build manifest and test report use the paired-release rule.
- New changes must be recorded in `CHANGELOG-BETA-0.1.md` and reflected in both READMEs and the audit report during the same source update.
- Next paired build must be `8.8.1 Beta-0.2` for both APK and AIO.

## 3. Test results

| Suite | Result |
|---|---:|
| UI regression audit | 14/14 PASS |
| Debug Report contract | 16/16 PASS |
| Logging / paired-release contract | 8/8 PASS |
| FC / Charge Limit mock regression | 39/39 PASS |
| CE verification-window mock | 4/4 PASS |
| English localization regression | 15/15 PASS |
| AIO staging test | 24/24 PASS |
| AIO uninstall static test | 8/8 PASS |
| AIO release-pairing test | 1/1 PASS |
| **Total counted assertions** | **129 PASS / 0 FAIL** |

Additional checks (not included in the 129 count):
- POSIX shell syntax check passed for all APK payload and AIO `.sh` files.
- FC payload `sha256sum -c` passed for backend and service scripts.
- APK FC backend/service/integrity files match the AIO copies byte-for-byte.

## 4. What these tests prove — and do not prove

The 129 assertions are source/static/mock checks. They do not establish physical hardware behavior. Specifically:

1. **APK compilation: NOT TESTED.** This container does not have the required Android Gradle build environment. The source metadata targets versionCode 886, but this audit did not create a Beta-0.1 APK.
2. **Physical device installation/runtime: NOT TESTED.** Beta-0.1 has not been installed on the POCO X3 Pro as part of this audit.
3. **CE hardware behavior: NOT TESTED.** Mock tests do not prove the real PMIC stops and resumes charging reliably through `battery_charging_enabled`.
4. **Reboot while HOLD active: NOT TESTED on device.** Daemon reapply behavior passed mock coverage only.
5. **Uninstall and rollback: NOT TESTED on device.** The uninstaller passed static assertions only; real sysfs restoration has not been demonstrated on the phone.
6. **AIO ZIP: NOT INSTALLABLE.** The embedded `rog-manager.apk` is still the supplied HF5 APK, versionCode 885. Replace it with the built and verified Beta-0.1 APK, then rebuild and re-test the installable AIO ZIP. Do not flash the current source archive.

## 5. Safety constraints

- No thermal vendor overlay or Next Ultimatum thermal-disable script is included.
- OEM thermal protections remain enabled.
- Do not write USB ICL or `constant_charge_current` on the target vayu device.
- FC restore must use ownership journals and must not overwrite values changed by third-party tools.
- Do not manually delete `/data/adb/rogbattery` during uninstall/rollback testing.

## 6. Release assessment

**Source-level Beta-0.1 changes and 129 static/mock assertions pass. This is not yet an installable or device-validated release.** Next gates: build APK in Termux, verify package/version/signature, embed that exact APK into AIO, rebuild installable ZIP, run install/update, verify HOLD and reboot on device, then test uninstall/rollback on device.
