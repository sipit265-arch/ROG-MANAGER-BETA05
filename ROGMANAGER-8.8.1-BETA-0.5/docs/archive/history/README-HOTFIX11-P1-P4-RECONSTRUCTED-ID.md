# ROG MANAGER V89.1 Hotfix11 — P1–P4 Reconstructed Source

## Status and provenance

This is a **new reconstruction**, not a recovery of a previously delivered P1–P3 ZIP. No such ZIP was delivered to the user. The source base is the available V89.1 Hotfix10 Telemetry IPC source, with P1–P3 rebuilt from the recorded technical requirements and then combined with the P4 heartbeat/lifecycle work.

Do not treat this archive as byte-for-byte equivalent to any earlier in-progress P1–P3 draft or to an unavailable hash. The source and tests in this archive are the authoritative reconstruction from this point forward.

## Patch groups

- **P1 — IPC resilience:** clear cached snapshots when the IPC file is absent/unreadable/invalid; reject stale data after 5 seconds; recover FileObserver when the IPC directory is deleted or moved; keep parsing off the service/UI thread.
- **P2 — Schema v2:** atomic snapshot with `schema=2`, `seq`, `uptime_ms`, `timestamp_ms`, `end_marker`, and per-field `.valid`, `.source`, `.error` metadata. The reader accepts legacy schema v1 and validates schema v2.
- **P3 — Battery sysfs producer/consumer:** root daemon reads battery sysfs nodes with shell `read` builtins (no `cat` process per node), publishes level/current/average current/voltage/charge counter/full/design/temp/status, and `BatterySensorReader` consumes fresh IPC values as fallback before launching the legacy root sampler. Direct app-readable values retain priority; BMS/root/API fallback remains available.
- **P4 — Heartbeat lifecycle:** Battery Monitor and FPS HUD have separate consumer leases; FPS target has its own lease; the daemon stays alive for either consumer, does telemetry-only work for Battery-only operation, and stops FPS work when the target lease expires.

## Protocol versioning

- `ipc.version=3` identifies the combined lifecycle/transport protocol.
- `schema=2` identifies the telemetry snapshot payload format.
- These are intentionally separate version numbers. P4 does not downgrade the protocol marker.

## Build and device status

No APK was built, signed, installed, or tested on the POCO device in this reconstruction. No destructive package operation was performed. Build and device validation remain required before replacing the currently installed Hotfix10 APK.

## Android build identity

- `versionCode`: 93
- `versionName`: `0.3.9-dev73-v89.1-hotfix11-p1-p4-reconstructed`
- Termux build helper: `./build-termux.sh`
- Expected debug APK: `app/build/outputs/apk/debug/app-debug.apk`
- Copy target when building on-device: `/sdcard/Download/rog-manager-v89.1-hotfix11-p1-p4-reconstructed.apk`
