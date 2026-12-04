# Test Report — ROG MANAGER 8.8.1 Beta

## Passed

| Suite | Result |
|---|---:|
| 8.8.1 targeted UI/navigation/action audit | 14/14 PASS |
| CPU frequency source-selection unit audit | 6/6 PASS |
| Localization audit | PASS |
| Merged HOME dashboard audit | 20/20 PASS |
| Header / welcome flow audit | 10/10 PASS |
| V89.1 merge regression | 17/17 PASS |
| App Profile restore | 17/17 PASS |
| Game supervisor | 32/32 PASS |
| Device Faker | 42/42 PASS |
| FC logic | 29/29 PASS |
| FC Patch17 smoke | 29/29 PASS |
| FPS JVM core | 132/132 PASS |
| FPS HUD metrics | 7/7 PASS |
| FPS parser | PASS |
| FPS telemetry IPC contract | 17/17 PASS |
| FPS battery producer | PASS |
| Installer root guard | 6/6 PASS |
| Root-check output audit | PASS |
| Tuning | 64/64 PASS |
| Glass Studio audit | PASS |
| QS isolation audit | PASS |
| Shell syntax | 57/57 files PASS |

## Build / device limitations

- This environment has Java 21 but does not have Gradle or an Android SDK. `assembleDebug` could not be run; this archive is the patched source, not a rebuilt APK.
- No Android runtime is attached, so touch gestures, dialog return behavior, and FPS HUD appearance still need device validation.
- CPU frequency selection is unit-tested. The actual vayu kernel node set must be verified on-device. When no trustworthy instantaneous node exists, the UI now shows `—` instead of falsely presenting a cluster cap as a live clock.
- The AIO ZIP is intentionally not repacked: it contains the previous versionCode 880 APK. The root payload was not changed by this UI-only patch.

## Follow-up — Automatic FPS Overlay & Welcome Video (29 Nov 2026)

| Added validation | Result |
|---|---:|
| Automatic FPS Overlay contract (FPS settings placement, package picker, daemon reuse, foreground/background behavior, manual path, boot restore) | 13/13 PASS |
| Welcome video asset audit (H.264/AAC, 1280×720, decode, source image retention, English first-run actions) | 6/6 PASS |
| Shell syntax across source scripts | 59/59 PASS |
| FPS core regression | 132/132 PASS |
| FPS HUD metrics | 7/7 PASS |
| FPS telemetry IPC | 17/17 PASS |
| FPS battery producer | PASS |
| FPS parser | PASS |
| CPU frequency selection | 6/6 PASS |
| UI regression | 14/14 PASS |
| HOME dashboard | 20/20 PASS |
| Welcome first-launch flow | 10/10 PASS |
| Localization audit | PASS |
| Device Faker | 42/42 PASS |
| ROG app-profile restore | 17/17 PASS |
| ROG game supervisor | 32/32 PASS |
| FC logic | 29/29 PASS |
| FC Patch17 smoke | 29/29 PASS |
| Tuning | 64/64 PASS |
| Installer root guard | 6/6 PASS |
| V89.1 merge regression | 17/17 PASS |
| Glass Studio / QS isolation | PASS |

### Remaining validation limitations
- No Gradle executable or Android SDK is installed in this workspace; no APK was rebuilt.
- No Android runtime/device is attached; automatic foreground transitions, overlay permission behavior, boot restore, and touch interaction still require device testing.
- The older `run-legacy-v1.52-mass-node-tests.sh` is not a valid regression gate for this source: it expects a working directory containing legacy `mock.sh`/`backend.sh` fixtures and exercises retired mass-node behavior. Current FC logic and Patch17 suites pass.
- `daemon-tick-test.sh` reached its FULL/MINIMAL/package/background assertions, but the script did not exit before the execution timeout; it is not counted as a complete pass.
