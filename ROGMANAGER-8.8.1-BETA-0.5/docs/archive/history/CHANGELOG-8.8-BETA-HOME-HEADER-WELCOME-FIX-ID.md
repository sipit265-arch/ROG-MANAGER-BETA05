# ROG MANAGER 8.8 Beta — HOME Header & Welcome Intro Fix

## Changes
- HOME header remains attached only to `pages[0]`; CHARGING, ROG, and FPS do not receive the header card.
- Removed the detached, unused `headerFrame`.
- Made the module/APK version label visible and attached it to the HOME header card. `refreshHeaderVersions()` now updates a view that is actually in the visible hierarchy.
- Wired the bundled `welcome_intro.mp4` into first-run startup.
- Serialized first-run dialogs: welcome intro is shown first; root/notification setup begins after the intro is completed or skipped.
- Welcome intro is informational only. It no longer launches a second root-based notification/overlay permission flow that could collide with the dedicated first-launch setup.
- Added safe handling for missing video resource and playback errors; both continue startup.

## Validation
- HOME header/welcome-flow audit: 10/10 PASS.
- Shell syntax: all scripts pass `bash -n`.
- Android XML parsing: all resource XML files pass.
- Glass Studio audit: PASS.
- QS isolation audit: PASS (static source isolation only; does not prove the device QS visual issue is fixed).
- UI merged dashboard tests: 20/20 PASS.
- V89.1 merge regression: 17/17 PASS.
- App Profile: 17/17 PASS.
- Device Faker: 42/42 PASS.
- FC logic and patch17 smoke: 29/29 each PASS.
- FPS core: 132/132 PASS; HUD metrics 7/7 PASS; parser and IPC contract PASS.
- Installer root guard: 6/6 PASS; root output audit PASS.
- Localization audit PASS; tuning suite PASS (see test report for full output).

## Not yet verified
- Gradle/Kotlin Android compilation and APK assembly were not run because Gradle is not installed in this execution environment.
- No physical-device playback/UI validation was possible.
- QS/SystemUI behavior after changing Glass Studio themes remains unverified on device.
- The FPS daemon tick integration test and legacy FC v1.52 mass-node test were not included in this pass; previous audit noted timeout/failure behavior in those legacy/integration scenarios.
