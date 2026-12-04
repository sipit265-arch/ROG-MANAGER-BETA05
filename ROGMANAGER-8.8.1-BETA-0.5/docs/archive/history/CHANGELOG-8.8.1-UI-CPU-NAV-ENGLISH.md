# ROG MANAGER 8.8.1 Beta — UI, Navigation, English & CPU Telemetry Fixes

## Changes
- Enforced English-only visible UI copy for FPS recorder/history and normalized root action result messages.
- Replaced verbose `Updating ...` / `Enabling ...` action titles with concise labels and professional success summaries for Charge Limit, statistics capacity, Fast Charging and performance modes.
- Removed the duplicate Battery Session card and its history/reset controls from HOME; session information remains under Battery Monitor Stats & Options.
- Fixed Battery Monitor Statistics dismissal so Close, Back and outside-swipe return to the HOME dashboard overview rather than leaving a hidden detail page selected.
- Fixed Device Faker child-sheet navigation: Close, Android Back and swipe dismissal return to the Device Faker app list.
- Added a final empty-container cleanup for the ROG and FPS pages.
- Redesigned the FPS overlay with a compact dark gradient panel, cyan outline, stronger FPS value hierarchy, denser telemetry and temperature-state indicator.
- Improved CPU live-clock selection: prefer hardware current/average frequency nodes; reject a `scaling_cur_freq` value that merely echoes `scaling_max_freq` rather than falsely displaying the cap as actual frequency.
- Bumped APK version to 8.8.1 Beta / versionCode 881.

## Validation
- CPU frequency selection unit audit: 6/6 PASS.
- HOME dashboard UI audit: 20/20 PASS.
- Localization audit: PASS.
- App Profile restore: 17/17 PASS.
- Game supervisor: 32/32 PASS.
- Device Faker: 42/42 PASS.
- FC logic and Patch17 smoke: 29/29 each PASS.
- FPS core: 132/132 PASS; HUD metrics: 7/7 PASS; parser and IPC contract: PASS.
- Tuning: 64/64 PASS.
- Installer guard: 6/6 PASS; root-check output audit: PASS.
- Glass Studio and QS isolation audits: PASS.
- V89.1 merge regression: 17/17 PASS.

## Not verified in this environment
- Android Gradle compilation / APK assembly: Gradle and Android SDK are not installed in this environment.
- Physical-device validation of all navigation gestures and the FPS overlay.
- Actual CPU frequency node availability on the POCO X3 Pro. The new logic avoids reporting a cap as a live frequency; if the kernel exposes no trustworthy instantaneous source, the cell will show `—` rather than a fabricated value.
- AIO ZIP was not repackaged because it embeds the previous APK. Root payload is unchanged by this UI-only patch.
