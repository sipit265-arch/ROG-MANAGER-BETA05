# ROG MANAGER V87 — HOTFIX 04: App Profiles / Restore Mode

Basis: HOTFIX 03 (CPU/ZRAM/Battery telemetry preserved).

## Root cause found

`MainActivity` sends App Profile settings through `/data/adb/rogbattery/rog/backend.sh`, so the canonical settings file is `/data/adb/rogbattery/rog/config/app_profiles`. The watcher previously derived `MODDIR` from whichever module/service copy launched it and read that copy's `config/app_profiles`. If launched from a legacy/module path, its `RESTORE` setting could differ from the value displayed and written by the APK; missing values were initialized to `RESTORE=balance`, explaining the Balanced restore. The transitional `gamed.pre-shim.sh` also carried a second independent copy of old watcher logic.

## Changes

- `game_lib.sh`: resolve the canonical `/data/adb/rogbattery/rog` runtime when present; all copies then share the exact profile config, mode state, logs and runtime.
- `service.sh`: canonicalize before creating the service singleton lock; duplicate service entry points converge on the same lock.
- `gamed.sh`: add an atomic global watcher lock; resolve `RESTORE` live from the canonical config when leaving a profile (not a stale session snapshot); preserve precedence for an explicitly profiled foreground app; do not let `DEFAULT` override restore during exit from an active profile.
- `gamed.sh`: confirm the committed `current_mode` before sending an app-profile toast; failed or no-op changes do not emit a mode-change toast. `Game Ended` is sent only after a real, verified restore change and only when `TOAST=1`.
- `gamed.sh`: mode subtitle is selected from the resolved mode (`Battery Mode`, `Balanced Mode`, `Gaming Mode`); there is no Balanced fallback for an unknown restore value.
- `gamed.sh`: use a 700 ms monotonic `/proc/uptime` debounce for Recents/focus absence. If Recents cannot be read, preserve the current mode rather than restoring speculatively.
- `gamed.pre-shim.sh`: become a compatibility wrapper delegating to the single `gamed.sh` owner.
- Tests: add canonical-config, single-owner, dynamic restore, toast gating and debounce audits; update the previous restore test to live-config semantics.

`MainActivity.kt` is intentionally unchanged: it already routes `rog_profile_cfg` to the canonical backend at `/data/adb/rogbattery/rog/backend.sh`; changing it would duplicate the existing source of truth. The backend's `profile_cfg` command atomically updates `RESTORE` and its legacy `SYS` mirror in the same `app_profiles` file.

## Mode support note

This V87 mode engine currently accepts exactly `battery`, `balance`, and `gaming`. It does not implement a separate `performance` mode; no unsupported `performance` value is mapped or fabricated by this patch.

## Verification

- `tests/rog/run-app-profile-restore-audit.sh`: PASS 17 / FAIL 0.
- `tests/rog/run-v87-patch02-tests.sh`: PASS 11 / FAIL 0 (includes restore-to-Battery runtime check and no-op toast suppression).
- `sh -n` for every ROG payload shell script and both ROG test scripts: PASS.
- `now_ms()` extracted runtime smoke test against `/proc/uptime`: PASS.
- Full Android Gradle build and device test were not run. No APK was built or installed, per the current source-only workflow.

## Scope

No CPU/ZRAM/Battery telemetry code was changed. HOTFIX 03 remains the baseline for those fixes. No changes were made to the prebuilt `ROGToastHelper.apk`; the daemon now supplies the correct mode-specific subtitle to its existing renderer. Actual overlay accent rendering still needs device verification.
