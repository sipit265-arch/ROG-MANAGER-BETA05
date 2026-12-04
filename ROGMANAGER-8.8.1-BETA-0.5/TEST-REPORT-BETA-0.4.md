# TEST REPORT — ROG MANAGER 8.8.1 Beta-0.4 SOURCE

## Ringkasan

- **39 test script PASS** (semua suite host yang selesai dieksekusi).
- **2 test BLOCKED / incomplete**: FPS daemon lifecycle runner dan legacy FC v1.52 mass-node runner. Legacy FC runner menunjukkan beberapa assertion FAIL sebelum timeout; hasilnya tidak dihitung PASS.
- **Shell syntax: 74/74 PASS** (bash -n atau sh -n sesuai shebang).
- **Gradle build: BLOCKED** karena Gradle dan Android SDK platform 36 tidak tersedia di environment ini.
- **Device tests: DEVICE TEST REQUIRED** untuk POCO X3 Pro / ROM target.

## Regression suites PASS

| Suite | Hasil |
|---|---:|
| `tests/beta03-audit-fixes-tests.sh` | 72/72 PASS |
| `tests/fc-uninstall-recovery-test.sh` | 34/34 PASS |
| `tests/package-migration-regression.sh` | 18/18 PASS |
| `tests/version-consistency-check.sh` | 40/40 PASS |
| `aio-hf15-r2-template/stage-test.sh` (mock module layout) | 35/35 PASS |
| `tests/fc/run-fc-logic-tests.sh` | 44/44 PASS |
| `tests/fc/run-off-default-policy-tests.sh` | 5/5 PASS |
| `tests/fc/run-ce-verification-window.sh` | 4/4 PASS |
| `tests/fc/run-patch17-smoke.sh` | 44/44 PASS |
| `tests/cpu/run-audit.sh` | 6/6 PASS |
| `tests/fps/run-core-audit.sh` | Core 132/132, parser PASS, HUD 7/7 PASS |
| `tests/fps/run-parser-audit.sh` | PASS |
| `tests/fps/run-hud-metrics-audit.sh` | 7/7 PASS |
| `tests/fps/auto-overlay-contract.sh` | 13/13 PASS |
| `tests/fps/battery-producer-test.sh` | PASS |
| `tests/fps/telemetry-ipc-contract.sh` | 17/17 PASS |
| `tests/qs-overlay-regression.sh` | 14/14 PASS |
| `tests/qs-theme-regression.sh` | 4/4 static contract checks PASS; DEVICE TEST REQUIRED |
| `tests/glass/run-glass-studio-audit.sh` | PASS |
| `tests/glass/run-qs-isolation-audit.sh` | PASS |
| `tests/debug-report-contract.sh` | 17/17 PASS |
| `tests/faker/run-tests.sh` | 42/42 PASS |
| `tests/installer/install-root-guard-test.sh` | 6/6 PASS |
| `tests/installer/root-check-output-audit.sh` | PASS |
| `tests/localization-english-regression.sh` | 15/15 PASS |
| `tests/localization/run-audit.sh` | PASS |
| `tests/logging-release-contract.sh` | PASS |
| `tests/rog/profile-delete-regression.sh` | PASS |
| `tests/rog/run-app-profile-restore-audit.sh` | 17/17 PASS |
| `tests/rog/run-hotfix13-supervisor-tests.sh` | 32/32 PASS |
| `tests/rog/run-v87-patch02-tests.sh` | 11/11 PASS |
| `tests/temperature-live-refresh-contract.sh` | 12/12 PASS |
| `tests/tuning/run-tests.sh` | 64/64 PASS |
| `tests/ui/8.8.1-regression-audit.sh` | 14/14 PASS |
| `tests/ui/header-welcome-flow-audit.sh` | 10/10 PASS |
| `tests/ui/hf2-fixes-audit.sh` | 11/11 PASS |
| `tests/ui/merged-dashboard-check.sh` | 20/20 PASS |
| `tests/ui/ui4-fkm-integrated-home-check.sh` | 20/20 PASS |
| `tests/v891-merge-regression.sh` | 17/17 PASS |
| `tests/welcome/welcome-video-audit.sh` | 6/6 PASS |

## BLOCKED / incomplete tests

1. `tests/fps/daemon-tick-test.sh`: 17 assertions were observed PASS (FULL mode, package binding, race window integrity, MINIMAL, background target) before the test stopped during the restart phase. No final `RESULT` line was produced. It is **BLOCKED**, not PASS. The separate FPS lease expiry/reopen coverage in `beta03-audit-fixes-tests.sh` passed B1–B7.
2. `tests/fc/run-legacy-v1.52-mass-node-tests.sh`: the legacy harness was redirected to a temporary copy of the current backend and fake sysfs. Several S1 assertions passed, but multiple thermal/coordination and mass-node expectations failed; the run did not reach its final result before timeout. This old v1.52 suite is **BLOCKED with observed FAIL assertions** and is not counted as PASS. Current FC logic, OFF-default, CE verification, patch17 smoke, and uninstall recovery suites all passed.
3. `gradle :app:assembleDebug`: **BLOCKED** — `gradle` is not installed and `ANDROID_HOME` / `ANDROID_SDK_ROOT` platform 36 are absent. Java 21 and `kotlinc` are present. No APK was built or signed in this environment.

## Mutation tests

- FC uninstall mutation: deliberately bypassing the failed-restore early exit caused the FC recovery suite to fail (12 assertions failed), proving the APK/journal/HOLD preservation checks detect the unsafe path.
- Package migration mutation: deliberately moving legacy cleanup before `apk_install_worker` caused `service_orders_install_before_cleanup` to fail.

## Device tests still required

- POCO X3 Pro vayu: FC HOLD active → module uninstall → restore failure → reboot recovery → restore verification → app uninstall.
- Repeat with PM unavailable at restore completion, then PM-ready recovery.
- Confirm foreign sysfs changes remain untouched on-device.
- Verify AIO package migration with the actual APK installed, including PM readiness and active legacy process cases.
- QS tile dimensions/icon/text before and after repeated theme changes, app recreation, reboot and ROM theme change. The source does not contain SystemUI density/overlay mutation; tile dimensions are owned by SystemUI.
- FPS overlay, recording, history and QS overlay-only behavior on the device.

## Build status

**Not BUILD VERIFIED.** This ZIP contains source only. The paired AIO flashable ZIP is not generated until the matching Beta-0.4 APK can be built and embedded.

## HF15-R2 targeted host validation

- AIO stage test: 35/35 PASS.
- Uninstall static PM guard test: 7/7 PASS.
- FC uninstall/recovery dynamic test: 38/38 PASS, including Binder error retention.
- Version consistency test: 40/40 PASS.
- BUILD08 source regression: PASS.
- APK payload byte-for-byte pairing: BLOCKED; supplied APK differs from current source `toast_install.sh`. Packager now rejects this mismatch instead of creating a falsely synchronized module.
- APK rebuild/signing and physical-device reboot/uninstall tests: NOT PERFORMED in this host environment.
