# ROG MANAGER V87 HOTFIX05 — AIO V66 release handoff

## Release identity
- APK package: `com.kynos88.rogbattery`
- APK versionCode: `87`
- APK versionName: `0.3.9-dev67-v87-hotfix05-glass-studio`
- AIO module version: `0.4.0-aio4.6-V66-V87-HOTFIX05`
- AIO module versionCode: `443`
- Base module: `ROGMANAGER-AIO-V66-KSU-APK86-MODULAR-HUD-FINAL.zip`

## Source selection and integration
- HOTFIX05 is the authoritative application source because it contains the newer Glass Studio implementation and newer Device Dashboard implementation.
- The REV4 DeviceDashboardReader compile fix is already present in HOTFIX05: SCRIPT_BASE uses the `§` placeholder and restores shell `$` via `.replace('§', '$')`. HOTFIX05 also extends that reader with direct CPU telemetry and ZRAM readings; do not replace it with the older, shorter REV4 file.
- AIO V66 remains the module/package base. Its ROG payload scripts match the HOTFIX05 source payload byte-for-byte for all 11 checked runtime files (util, backend, game_lib, gamed, gamed.pre-shim, mode, preset, customize, spoof, tuning_common, tuning_engine).
- The packaging script now defaults to the uploaded AIO V66 ZIP, validates APK version 87/name, sets the APK marker to 87, and bumps module versionCode 442 -> 443.

## Build / release gate
- Build command in Termux: `bash build-termux.sh`.
- Package command in Termux: `bash scripts/package-aio-v66.sh`.
- The scripts validate APK metadata, signature when apksigner exists, AIO module identity, archive integrity, embedded APK SHA-256, marker 87, and module versionCode 443.
- This workspace does not contain Gradle or Android SDK platform 36, so no APK was compiled here. Consequently, no installable HOTFIX05 AIO ZIP is claimed or produced yet. Do not install the old APK86 archive as the HOTFIX05 release.

## Preserved requirements
- AIO V66 runtime payload remains the base; no downgrade to V64.
- Existing `/data/adb/rogbattery` user config and runtime state are handled by the existing V66 installer.
- Native UI regression protections, background sensor/root polling, FKM `%/h` display behavior, and `Deep sleep` terminology remain audit requirements for the final on-device validation.
