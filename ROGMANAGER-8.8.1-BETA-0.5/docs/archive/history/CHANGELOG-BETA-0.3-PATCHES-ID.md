# ROG MANAGER 8.8.1 Beta-0.3 — Patch Notes (Draft)

Source changes prepared from Beta-0.2 based on device findings.

## Fixes and changes
- Remove Profile: default MLBB profile is seeded only once; profile key operations use literal key matching; backend confirms deletion before returning success.
- ROG Mode QS: show a success toast only after the requested mode is read back as active; retain failure feedback.
- QS FPS tile: renamed to FPS OVERLAY; toggles the existing live overlay only and does not start/stop recording or create FPS History sessions.
- QS icons: replace clock/gallery artwork with mode/performance and FPS HUD artwork.
- Temperature summaries: remove duplicated NOW from CPU/GPU statistics in Battery and ROG views; keep current CPU/GPU readings in their separate live summary.

## Validation status
- Profile shell regression test: PASS.
- Shell syntax checks: PASS.
- QS icon XML parsing: PASS.
- Android Kotlin/Gradle build: NOT RUN in this environment.
- Device runtime tests: PENDING.

This source patch is not a verified APK release.
