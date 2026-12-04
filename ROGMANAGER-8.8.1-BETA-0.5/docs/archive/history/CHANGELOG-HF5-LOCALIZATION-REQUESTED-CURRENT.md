# HF5 Source Patch — Requested Current & English Localization

Baseline: ROGMANAGER-8.8.1-BETA-HF4-SOURCE-TERMUXFIX.zip

## Implemented in this source patch
- Fastcharging preset choices changed to 1A, 2A, 3A, 4A, 5A, and 6A.
- Requested Current chip label replaces the old LIMIT label.
- UI selection is stored/transmitted in mA (1000–6000, 1000 mA steps).
- Backend accepts 1000–6000 mA in 1000 mA steps.
- App default selection aligned to the backend default (3A).
- Removed the dangerous Indonesian-to-English mapper entries whose replacement token was the English word `in` or `out`; those entries corrupted already-English sentences.
- Added regression cases for `in notification`, `plugged in`, `input`, `output`, `ON`, and `OFF`.
- Replaced several visible Indonesian hardcoded labels in Fastcharging and related screens; Battery Monitor service channel label now uses English directly.

## Validation performed
- Localization audit: PASS (18 cases, including the two reported regressions).
- Fastcharging backend shell syntax (`sh -n`): PASS.
- Full Android Gradle build: NOT RUN. Gradle is not installed in this build environment; no APK/device runtime test is claimed.

## Important remaining audit work
This is a source patch, not a declaration that every Indonesian source literal has been removed. MainActivity still contains legacy Indonesian first-argument strings in some `en(Indonesian, English)` calls and diagnostic log text. They do not normally render because the helper selects English, but they remain in source and require a complete source-wide cleanup pass before claiming the strict zero-Indonesian-source requirement.

## Fastcharging safety notes
The existing AIO ownership journal, readback, rollback, Charge Limit coordinator, and thermal protections are retained. This patch does not import Ultimate's thermal-disabling behavior and does not change the Qualcomm `restrict_chg` polarity pending device-driver verification. Requested current is a target ceiling, not a promise of actual battery current.
