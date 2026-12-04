# Source cleanup and Fast Charging policy hardening

## Applied in this source package

- Archived 109 historical root-level documents and patch artifacts under `docs/archive/`.
- Moved superseded AIO package scripts to `scripts/archive/`.
- Removed Python bytecode cache (`tools/__pycache__`).
- Consolidated duplicated FC mock sysfs fixture by retaining root `fake/` and removing unused `tests/fc/fake/`.
- Moved original welcome source images outside APK assets while retaining provenance under `docs/archive/assets-source/`; updated welcome audit.
- Fast Charging OFF now only changes `cur_on`; it no longer silently disables Smart/thermal flags.
- Fast Charging ON no longer disables independent Smart/thermal flags.
- Replaced guessed vendor restore defaults with a live read of each node immediately before first ROG write.
- Added one-time FC policy migration: legacy `cur_on=1` is forced OFF and only journal-owned values are restored.

## Not claimed / pending

- `MainActivity.kt` remains 246,436 bytes. A staged extraction plan is included; no blind code movement was done.
- No APK build or POCO device test was run in this environment.
- Restore is conditional on ownership journals and live-value checks. If ROM/another module changes a node, ROG must not overwrite that external change or claim a universal ROM default was restored.
