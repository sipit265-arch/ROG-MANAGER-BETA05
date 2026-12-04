# CHANGELOG — ROG MANAGER 8.8.1 Beta-0.3 (audit pass, Stage 0–3)

Baseline: `ROGMANAGER-8.8.1-BETA-0.3-SOURCE-CLEANUP-FC-HARDENED.zip`.
Status: source only. Gradle build and every on-device test are NOT done (see TEST-REPORT-BETA-0.3.md).

## Stage 0 — foundations
- Re-applied the FPS QS overlay fix (`FpsRecordTileService.kt`, `FpsRecorderService.kt`, `tests/qs-overlay-regression.sh`): the QS tile toggles overlay visibility only, reads live overlay state instead of a persisted pref, and the recording Stop control survives hiding the HUD. 14/14 checks pass.
- `build-termux.sh`: version gate corrected to 888 / `8.8.1 Beta-0.3`; output APK named `ROGMANAGER-8.8.1-BETA-0.3.apk`.
- `scripts/package-aio-hf15-r2.sh` moved back from `scripts/archive/` (it is the only AIO packager and a build dependency); expectations updated to the Beta-0.3 identity.
- README.md / README-BUILD-AND-RELEASE.md updated to 888 / AIO 456 / Beta-0.3.
- `fc/integrity.sha256` regenerated after the last FC edit (backend.sh did not match the old manifest).
- Stale test expectations aligned (version strings, welcome MediaPlayer, thermal snapshot).

## Stage 1 — shell fixes
- #2 `fps_daemon.sh fg_pkg()`: the `dumpsys activity top` fallback printed a literal 0x01 byte instead of the captured package; now `\1`.
- #3 `fps_daemon.sh`: an expired FPS lease no longer becomes `auto`. The stale target is removed, timestats disabled, FPS polling stops, and the battery-only path continues. The lease is checked before any foreground `dumpsys`.
- #4 `preset.sh detect_mode()`: the Battery GPU fallback is accepted when the live max equals the OPP picked at/below the request (OPP-adjusted); a value above the request is accepted only when it is the lowest OPP.
- #6 `mode.sh`: removed the `tuning_engine.sh apply_mode` call (adaptive-only; it could write legacy MANUAL values over the preset). `tuning_engine.sh` is kept (restore paths, tests). `last_apply_mode.log` still receives `SKIPPED|adaptive_only`.
- #7 `spoof.sh`: new `cfg_has_pkg()` does an exact fixed-string match of the quoted package token (comments ignored); replaces `grep -q "$pkg"`.
- #8 `fc/backend.sh`: removed the duplicate `thermal_verify()` (the QCOM-aware one stays), the dead `cap_node_verified()`, and the loop over the undefined `$MODE_NODES`.

## Stage 2 — lifecycle
- #1 `aio-hf15-r2-template/uninstall.sh` rewritten: `.uninstalling` marker first; stop FC/ROG/game/FPS daemons (TERM, wait, KILL); `fc/backend.sh shutdown_restore` before anything is removed; if restore fails the journals and ownership markers are kept and the failure is logged; FPS temp dir cleaned; APK removed; idempotent. Nothing under `/data/adb/rogbattery` is deleted. After a successful restore the module ownership markers (`.aio-module-version`, `.aio-module-id`) are removed so the standalone installer is not blocked.
- #5 `aio-hf15-r2-template/service.sh`: the legacy `com.kynos88.rogbattery` cleanup moved into a background worker that waits (bounded, 12 x 5 s) for PackageManager, never touches the current package, and retries.

## Stage 3 — identity (details in docs/VERSION-IDENTITY.md)
- AIO module 450 -> 456 (earlier sources documented 455), ROG engine 438 -> 439, `STAGE_VERSION` 28 -> 32 (documented 31), install-root `VERSION` and Kotlin `PAYLOAD_VERSION` 27 -> 28, `FC_PAYLOAD_VERSION` 31 -> 32; user-facing version `8.8.1 Beta-0.3` on both modules; `fc_policy_version` stays 2.
- New tests: `tests/beta03-audit-fixes-tests.sh` (68 checks), `tests/version-consistency-check.sh` (36 checks); `stage-test.sh` extended to prove marker 0/27/28/31 all re-stage to 32.

## Not changed on purpose
APK id/namespace, versionCode 888, MainActivity (no refactor), UI, migration paths (`LEGACY_PKG`, service.d hook retirement, `fc_policy_version`, `rollback-root.sh`).
