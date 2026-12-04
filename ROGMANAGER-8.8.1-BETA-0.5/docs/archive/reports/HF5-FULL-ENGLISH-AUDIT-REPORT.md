# HF5 Full English Audit Report

## Baseline and scope

- Baseline: HF5 Full English Candidate, derived from HF4 TERMUXFIX.
- Android application version: 8.8.1 Beta HF5 Full English (versionCode 885).
- UI language policy: all user-visible application text, dialogs, toasts, alerts, notification text, and backend responses consumed by the app are English.
- Fastcharging requested-current choices: 1A, 2A, 3A, 4A, 5A, 6A.

## Changes in this audit pass

1. Kept `UiLocalization.toEnglish()` as a pass-through; it no longer performs token-level translation that can mutate English words such as `in` or `out`.
2. Converted remaining Fastcharging backend response strings from Indonesian to English.
3. Updated `MainActivity.formatActionResult()` to parse the English backend protocol for Requested Current and Charge Limit responses.
4. Converted remaining ROG backend/mode diagnostic messages intended for display or logging to English.
5. Regenerated the Fastcharging payload integrity manifest after backend changes.
6. Updated stale source regression expectations to versionCode 885 / HF5 Full English.
7. Kept the AIO ownership journal, readback verification, rollback, Charge Limit coordinator, and OEM/kernel thermal protections unchanged.

## Automated checks

- Localization regression: 15/15 PASS.
- Fastcharging fake-sysfs smoke test: 29/29 PASS.
- QS and FPS overlay regression: 10/10 PASS.
- Debug Report contract: 14/14 PASS.
- HF5 merge regression: 17/17 PASS.
- HF2-derived UI fixes audit: 11/11 PASS.
- 8.8.1 UI regression audit: 14/14 PASS.
- Shell syntax checks: PASS for FC and ROG backend scripts.
- FC integrity manifest: PASS.
- XML resource scan for common Indonesian UI labels: no matches.
- Kotlin UI string scan for known Indonesian user-facing phrases: no matches.
- Backend message scan for known Indonesian response phrases: no matches.

## Limitations

- This environment has Java 21 but no Gradle executable and no Gradle wrapper in the project. An Android Gradle build was therefore not run.
- No APK was produced and no device runtime test was performed in this pass.
- Fake-sysfs Fastcharging tests validate command logic and rollback behavior, not charging current on physical hardware.
- This audit targets user-visible strings and app-consumed backend messages. Developer comments and historical documentation may still contain Indonesian text; they are not displayed to users.
