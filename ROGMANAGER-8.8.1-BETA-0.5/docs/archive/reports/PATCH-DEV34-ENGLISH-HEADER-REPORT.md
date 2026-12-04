# ROG MANAGER DEV34 — English-only UI and header update

## Source changes

- English is now the only selectable/runtime UI language.
- Removed the language selector from the native header.
- Removed the language preference toggle and FPS language-change broadcast/receiver.
- Replaced the former two-way UI language helper with an English-only selector; legacy Indonesian text from persisted summaries/backend output is normalized one-way to English for compatibility.
- Updated the native header:
  - Title: `ROG MANAGER`
  - Subtitle: `Republic of Gosong • Installed Version`
  - Removed `AIO CONTROL CENTER` / `PUSAT KONTROL AIO` wording.
- Updated session status/history/duration labels and the Fast Charging status/error labels to English.
- Updated version metadata to `versionCode 49`, `versionName 0.3.9-dev34-dashboard-en`.
- The root payload language file already contains `en`; it remains unchanged.

## Validation performed

- English-only localization audit: 12/12 cases passed, including legacy Indonesian labels, battery drain labels, duration suffixes, and previously persisted `xx% ke yy%` summaries.
- Fast Charging logic test: 6/6 checks passed.
- Shell syntax validation: 17/17 payload scripts passed `sh -n`.
- Static source checks passed: no language button/preference/broadcast remains; header title/subtitle are present; old AIO Control Center subtitle is absent.

## Known validation failure / limitation

- `tests/fc/run-patch17-smoke.sh` exits with status 2 at `sh backend.sh smart on` after its first six checks pass. This smoke test is not considered passed and requires separate investigation.
- Full Android APK build and runtime UI testing were not possible in this environment: Gradle and Android SDK Platform 36 are not installed here. The project build script `build-termux.sh` must be run in the user's Termux environment with JDK, Gradle, and `$ANDROID_HOME/platforms/android-36` available.
- No APK was built, installed, or tested on-device as part of this source-only update. No device changes or reboot were performed.

## Important

This report describes source-level changes and the tests actually executed. It does not claim that the APK has been built or that every native screen has passed runtime visual testing.
