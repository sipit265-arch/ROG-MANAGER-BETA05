# Verification Report — Hotfix11 P1–P4 Reconstructed

## Completed checks

- `sh -n app/src/main/assets/fps/fps_daemon.sh`: PASS.
- `bash -n` for every `tests/**/*.sh`: PASS.
- `tests/fps/telemetry-ipc-contract.sh`: **17 PASS, 0 FAIL**.
- `tests/fps/battery-producer-test.sh`: PASS (fake sysfs values including negative current and `Not charging`).
- `tests/fps/run-core-audit.sh`: **132 PASS, 0 FAIL**.
- `tests/fps/run-parser-audit.sh`: PASS.
- `tests/fps/run-hud-metrics-audit.sh`: 7 assertions PASS; the combined command was terminated by the environment after printing the successful assertions, so clean wrapper completion is not claimed.
- `tests/fc/run-fc-logic-tests.sh`: **26 PASS, 0 FAIL**.
- Manual host daemon checks: Battery-only consumer kept telemetry snapshots advancing and daemon alive; stale FPS target was cleared while a fresh Battery consumer kept telemetry publication alive.

## Incomplete / not claimed

- `tests/fps/daemon-tick-test.sh` reached the FPS tick, atomic IPC, and Battery-only assertions in prior runs, but the full harness timed out while waiting for a background daemon process. The final stale-target assertions from that full script are not claimed; a separate focused stale-target check passed.
- `tests/v891-merge-regression.sh` and full UI regression were not completed.
- Android Gradle compilation, APK signing, APK installation, and physical-device tests were not performed.

## Required device validation

1. Battery Monitor active, close FPS HUD: daemon remains alive and telemetry continues without SurfaceFlinger sampling.
2. FPS HUD active, stop Battery Monitor: FPS continues.
3. Stop both consumers: daemon exits after its 30-second lease grace period.
4. Restart either consumer during grace: daemon is reused/restarted safely.
5. Expire FPS target lease while Battery Monitor lease is fresh: FPS stops, battery/system telemetry continues.
6. Delete/recreate app cache `ipc/` while monitoring: FileObserver reattaches and fresh snapshots recover.
7. Reboot and verify service/daemon recovery.
