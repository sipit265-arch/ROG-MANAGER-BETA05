# HF5 English Localization Cleanup — Work Update

Baseline: HF5 Source Patch (derived from HF4 TERMUXFIX).

## Changes applied
- Replaced the Indonesian first argument in 123 `en(legacyId, english)` calls in `MainActivity.kt` with the English argument, removing those Indonesian fallback literals.
- Replaced the phrase-based Indonesian translation table with an English-only pass-through mapper. This prevents short English tokens such as `in` and `out` from being rewritten.
- Updated identified Indonesian user-facing/service/backend strings in Battery Monitor, FPS, Fastcharging, ROG and related Kotlin/shell sources.
- Added `tests/localization-english-regression.sh` for the reported notification/plugged-in regressions, mapper behavior, Requested Current label and 1A–6A backend targets.
- Preserved the HF5 Fastcharging 1A–6A target range, ownership journal, Charge Limit coordinator, rollback and thermal protections.

## Validation
- Localization regression: 10/10 PASS.
- Fastcharging logic tests: 29/29 PASS.
- Patch17 Fastcharging smoke tests: 29/29 PASS.
- Shell syntax check for shipped asset scripts: PASS.
- Existing Debug Report contract tests: 14/14 PASS.
- Existing QS/overlay regression tests: 10/10 PASS.
- Existing v891 merge regression: 15 PASS, 2 FAIL due to stale test expectations (expected app versionCode 881 but source is 884; expected old FC integrity hash after source changes). These are reported, not silently changed.
- Android Gradle build: NOT RUN (Gradle executable/wrapper unavailable in this environment).
- Device runtime test: NOT RUN.

## Scope qualification
This is an updated HF5 source candidate, not a verified final 100%-English release. The automated regression checks cover known issues and identified user-facing strings, but a full manual review of every dynamic backend response and every user-visible string is still required before claiming zero Indonesian remains. No APK or installable AIO ZIP is included.
