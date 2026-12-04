# ROG MANAGER V89.1 Hotfix12 — App Profile daemon

## Basis
- Source: ROGMANAGER-V89.1-HOTFIX11-P1-P4-RECONSTRUCTED-SOURCE.zip
- Input SHA-256: 95b6d684ef2a5c24954e43f63ef6b2f80e2ba62ba7e21dcb23bf0b9eb04ae1b3
- Preserves Hotfix11 P1–P4 source tree; only daemon scripts and app version/build validation are changed.

## Changes
1. `app/src/main/assets/payload/rog/service.sh`
   - Verify daemon process by exact command line/path instead of broad `grep gamed.sh`.
   - Treat `.gamed.lock/pid` as owner only after validating that process.
   - Repair `gamed.pid` from the verified lock owner.
   - Scan `/proc` for duplicate exact-path daemon processes; keep the verified lock owner and terminate duplicates (TERM, then KILL after bounded wait).
   - If no valid owner exists, remove orphan instances/stale lock and start one daemon, waiting up to 8 seconds for verified ownership.
2. `app/src/main/assets/payload/rog/gamed.sh`
   - EXIT performs cleanup; INT/TERM/HUP explicitly exit so EXIT cleanup runs and the daemon cannot remain alive after only releasing its lock.
3. `app/build.gradle.kts`, `build-termux.sh`
   - versionCode 94; versionName `0.3.9-dev74-v89.1-hotfix12-app-profile-daemon`.

## Scope protection
No edits to Fast Charging, Battery Monitor, telemetry IPC, FPS HUD, notification UI, CPU/GPU profiles or governor policy. In particular, `msm-adreno-tz` dynamic behavior is untouched.

## Checks performed in this environment
- Input ZIP integrity: PASS; SHA-256 matches recorded Hotfix11 source.
- Shell syntax: 44 shell files checked with interpreter matching shebang; 0 syntax failures.
- App Profile restore audit: 2 PASS lines emitted by supplied script.
- Telemetry IPC contract: 17 PASS, 0 FAIL.
- Battery producer test: PASS.
- Android/Termux build and device runtime tests: NOT RUN here. Build using `bash build-termux.sh` in Termux; do not treat this source audit as proof of APK build or runtime behavior.

## Build identity
- versionCode: 94
- versionName: `0.3.9-dev74-v89.1-hotfix12-app-profile-daemon`
- Output expected: `/sdcard/Download/rog-manager-v89.1-hotfix12-app-profile-daemon.apk`
