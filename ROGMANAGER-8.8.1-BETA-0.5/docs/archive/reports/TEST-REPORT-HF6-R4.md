# HF6 / AIO r4 — Audit and Test Report

Date: 2026-12-01
Scope: source/static and fake-sysfs tests only.

| Test | Result | Detail |
|---|---|---|
| POSIX shell syntax | PASS | All `.sh` files in AIO tree and APK payload assets passed `sh -n`. |
| FCC / Charge Limit regression | PASS | 39 PASS, 0 FAIL. Includes QCOM current set/restore, 1A–6A, third-party ownership preservation, Charge Limit hold/resume, restart, unplug, and corrupt config. |
| CE verification window | PASS | Delayed-current-drop mock; HOLD verified only after two consecutive low-current samples within 8s; explicit no-`is` fallback assertion. |
| APK UI regression audit | PASS | Inherited 8.8.1 regression suite updated to HF6 versionCode/name. |
| Debug Report contract | PASS | 14/14 checks. |
| English localization regression | PASS | 15/15 checks. |
| AIO staging test | PASS | 24 PASS, 0 FAIL; stage marker 31 and module versionCode 455. |
| AIO uninstall static test | PASS | 8/8 checks. |
| APK/AIO FC payload identity | PASS | backend.sh, service.sh and integrity.sha256 byte-identical. |
| APK compilation | NOT TESTED | Gradle executable and Android SDK are not available in this build container. |
| Device runtime | NOT TESTED | No HF6 installation or physical-device test was performed. |

## Charge Limit design in this patch

- New HOLDs use `battery_charging_enabled=0` (`ce`) only.
- `input_suspend` (`is`) fallback is disabled for new HOLDs.
- Verification window is 8 seconds, sampled once per second; two consecutive samples must show current below the active-current threshold before HOLD is reported active.
- If verification fails, ownership is rolled back and the failure is logged; the backend does not claim HOLD success.
- Existing owned HOLD is retained through ambiguous `Not charging` status and daemon reapply.
- Unplug release requires three confirmed `Discharging` ticks while USB/DC presence is absent.

## Known limitations / release blockers

1. CE method has only passed fake-sysfs tests. The POCO vayu device must confirm that `battery_charging_enabled=0` reliably stops charge current and that resume restores charging.
2. The 8-second verification window is not proof of hardware current cessation; device logs are required.
3. APK build has not been run. The source tree targets APK versionCode 886, but no HF6 APK artifact is supplied by this report.
4. The AIO source tree still contains the supplied HF5 APK (versionCode 885) as a placeholder. It is NOT an installable release. Do not flash it until replaced with a verified HF6 APK and packaged with release checks.
5. No physical-device test, reboot test, or uninstall-on-device test was performed.


## Beta-0.1 documentation/version/logging delta

- Unified user-facing APK and AIO release label to `8.8.1 Beta-0.1`; platform-specific versionCode values remain unchanged.
- Updated APK/AIO README, changelog, and build manifest to the paired-release rule.
- Extended Debug Report source to collect AIO, ROG, FC daemon, FC service, and FC backend logs, including explicit missing/unreadable markers.
- The 118 PASS count belongs to the previous HF6/r4 source baseline. It is not a test result for these new documentation/version/log-collection changes; rerun the relevant suites before claiming Beta-0.1 regression PASS.
