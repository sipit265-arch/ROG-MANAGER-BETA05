# Beta-0.5 validation report

Scope: source/static/mock tests only. Not a POCO X3 Pro runtime test.

| Test | Result |
|---|---:|
| Version consistency | 40/40 PASS |
| FC OFF/default policy | 5/5 PASS |
| FC RESET isolation | 8/8 PASS |
| FC backend regression | 44/44 PASS (previous suite) |
| Ultimate safe integration | 26/26 PASS (previous suite) |
| Welcome media integration | 8/8 PASS |
| Welcome slideshow audit | 10/10 PASS |
| FPS TimeStats parser Kotlin test | PASS |
| Toast Helper install/SELinux source contract | 7/7 PASS |
| FPS core audit | 132/132 PASS |
| FPS HUD metrics | 7/7 PASS |
| FPS automatic overlay contract | 13/13 PASS |
| FPS telemetry IPC contract | 17/17 PASS |
| QS overlay regression | 14/14 PASS |
| QS theme static contract | PASS |
| AIO staging simulation | 36/36 PASS |

The FPS daemon tick/race harness did not complete in this execution environment: it was terminated during the long-running fake-daemon scenarios. This is a test-harness result, not evidence of a product failure; it remains unverified.

## Important limitations
- No Gradle executable or Android SDK platform 36 is available here. Android/Kotlin compilation and APK build were not performed.
- No signer continuity, APK/AIO pairing, or final AIO ZIP was generated.
- Toast Helper SELinux label, PackageManager scan and receiver delivery require device reboot/AVC verification.
- Fastcharging nodes and ownership restore require vayu device testing. Thermal protections remain kernel/ROM-owned.
- CPU cluster behavior, FPS overlay touch/recording interaction, Welcome animation rendering and QS tile dimensions require physical-device testing.

## Release handoff automation
- Added `scripts/release-beta05-termux.sh` to run the Android build, validate APK identity, compare every APK payload asset byte-for-byte with this source tree, verify signing-certificate continuity against the APK embedded in the Beta-0.4 base AIO, then package and hash the paired Beta-0.5 APK/AIO outputs.
- The handoff script passed `bash -n` syntax validation here. It has not been executed end-to-end because this environment lacks Gradle and Android SDK platform 36.
- A broad rerun in this environment confirmed the Beta-0.3 audit-fixes suite and Beta-0.5 FC CE verification-window suite pass. The daemon tick harness remains incomplete. The APK pairing test requires a freshly built APK and was therefore not run standalone.
