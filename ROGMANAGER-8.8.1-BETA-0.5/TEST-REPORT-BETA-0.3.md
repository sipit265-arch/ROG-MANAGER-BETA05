# TEST REPORT — ROG MANAGER 8.8.1 Beta-0.3 (audit pass Stage 0–3)

Environment: Linux cloud container, host shell (bash/dash), fake dumpsys/pm/sysfs. No Android device, no kotlinc, no Android SDK, no network.
Nothing below is a device test.

## PASS (executed, exit 0)
| Suite | Result |
|---|---|
| tests/beta03-audit-fixes-tests.sh (fg_pkg 8, FPS lease 7, GPU OPP 7, exact spoof 10, FC backend 10, uninstall+HOLD 21, PackageManager order 5) | 68/68 |
| tests/version-consistency-check.sh | 36/36 |
| aio-hf15-r2-template/stage-test.sh, run in a mock AIO module layout (marker 0/27/28/31 -> 32, up-to-date at 32) | 33/33 |
| tests/qs-overlay-regression.sh (FPS QS FIXED) | 14/14 |
| tests/fc/run-patch17-smoke.sh (= run-fc-logic-tests.sh) | 44/44 |
| tests/fc/run-off-default-policy-tests.sh | 5/5 |
| tests/fc/run-ce-verification-window.sh | 4/4 |
| tests/fps/daemon-tick-test.sh | 32/32 |
| tests/tuning/run-tests.sh | 64/64 |
| tests/v891-merge-regression.sh | 17/17 |
| tests/ui/hf2-fixes-audit.sh | 11/11 |
| other suites, exit 0 (counts in raw output): fps auto-overlay, battery-producer, telemetry-ipc; faker; installer guard + root-check-output; rog hotfix13-supervisor, v87-patch02, profile-delete, app-profile-restore; glass studio + qs-isolation; ui 8.8.1-regression, header-welcome-flow, merged-dashboard, ui4-fkm; logging-release-contract; localization-english; temperature-live; debug-report; welcome-video | PASS |
| `sh -n` on every modified shell script | PASS |

Mutation check: the new beta03 suite was also run against the UNPATCHED baseline: 27 assertions failed there (fg_pkg, lease, OPP, spoof, duplicate thermal_verify, uninstall), 39 passed. (D2/D6/D8 fail on the baseline only because `cfg_has_pkg` did not exist yet.)

## FAIL
None among executed suites.

## BLOCKED
- kotlinc missing: tests/cpu/run-audit.sh, tests/fps/run-hud-metrics-audit.sh, run-core-audit.sh, run-parser-audit.sh, tests/localization/run-audit.sh.
- tests/fc/run-legacy-v1.52-mass-node-tests.sh: exits 0 but prints PASS=30 FAIL=56. It needs its own backend/mock in the working directory and writes into `fake/` in the source tree. NOT counted as a pass; do not trust its exit code.
- Gradle debug/release build, APK metadata/contents verification: no Android SDK, no network. Packager (`scripts/package-aio-hf15-r2.sh`) end-to-end: needs a built APK and the base AIO zip.

## NOT TESTED
- Everything on a device: FC ON/OFF on real nodes, HOLD + uninstall on a real charger, reboot/interrupted-operation recovery, QS tile with live theme change, FPS HUD/recording, GPU OPP table of vayu, PackageManager timing at boot.
- Kotlin compilation of the re-applied QS patch (FpsRecordTileService.kt, FpsRecorderService.kt) and of `PAYLOAD_VERSION = "28"`.
- ZIP integrity: see delivery message (checked after packaging).

## Known open items
- QS theme shrink and the full Kotlin audit (MainActivity, BatteryMonitorService, SessionEngine) are the next phase.
- `fake/` directory at the source root is a test artifact of the legacy mass-node test; candidate for removal.
