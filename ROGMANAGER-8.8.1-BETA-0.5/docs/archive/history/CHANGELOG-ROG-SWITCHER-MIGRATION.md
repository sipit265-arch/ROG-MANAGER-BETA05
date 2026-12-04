# Changelog — ROG Switcher v2.32.48 UI Migration

## Source-only migration pass

- Added original ROG Switcher header artwork to app assets.
- Applied the dark green / mint / glass visual system to native Kotlin UI.
- Added green glass cards and rounded bottom sheets for toolkit pages.
- Added searchable app picker bottom sheet.
- Added per-app Force Stop action with confirmation and explicit backend result.
- Synced ROG runtime payload from FIX32 and added required helper-file installation.
- Improved automatic profile toast latency and stale-event handling in `gamed.sh`.

## Not included yet

- Device Faker v1.7.0 binary replacement: not included because the verified binary was not present in supplied archives/workspace.
- APK/AIO ZIP release build: not produced because Android SDK 36 and Gradle are unavailable in the build workspace.
