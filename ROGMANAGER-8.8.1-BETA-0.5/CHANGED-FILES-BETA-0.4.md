# Changed files — ROG MANAGER 8.8.1 Beta-0.4

- Added: **9 files**
- Modified: **28 files**

## Added
- `AUDIT-REPORT-BETA-0.4.md`
- `CHANGED-FILES-BETA-0.4.md`
- `CHANGELOG-BETA-0.4.md`
- `SOURCE-TREE-SHA256.txt`
- `TEST-REPORT-BETA-0.4.md`
- `aio-hf15-r2-template/fc-recovery.sh`
- `tests/fc-uninstall-recovery-test.sh`
- `tests/package-migration-regression.sh`
- `tests/qs-theme-regression.sh`

## Modified
- `README-BUILD-AND-RELEASE.md`
- `README-ID.txt`
- `README.md`
- `aio-hf15-r2-template/PAYLOAD-DECISION.md`
- `aio-hf15-r2-template/README-ID.txt`
- `aio-hf15-r2-template/module.prop`
- `aio-hf15-r2-template/service.sh`
- `aio-hf15-r2-template/stage-test.sh`
- `aio-hf15-r2-template/uninstall.sh`
- `app/build.gradle.kts`
- `app/src/main/assets/payload/fc/backend.sh`
- `app/src/main/assets/payload/fc/integrity.sha256`
- `app/src/main/assets/payload/fc/service.sh`
- `app/src/main/assets/payload/install-root.sh`
- `app/src/main/assets/payload/rog/module.prop`
- `app/src/main/java/com/kynos88/rogbattery/RootEngineInstaller.kt`
- `build-termux.sh`
- `docs/VERSION-IDENTITY.md`
- `scripts/package-aio-hf15-r2.sh`
- `tests/beta03-audit-fixes-tests.sh`
- `tests/fc/run-legacy-v1.52-mass-node-tests.sh`
- `tests/fps/run-core-audit.sh`
- `tests/installer/install-root-guard-test.sh`
- `tests/logging-release-contract.sh`
- `tests/ui/8.8.1-regression-audit.sh`
- `tests/ui/hf2-fixes-audit.sh`
- `tests/v891-merge-regression.sh`
- `tests/version-consistency-check.sh`

## Preserved

- `MainActivity.kt` is unchanged; no large UI refactor.
- `applicationId` remains `com.kynos88.rog`; Kotlin namespace remains `com.kynos88.rogbattery`.
- Native Battery / Charging / ROG / FPS tabs and existing features remain in source.


### Build follow-up (2026-12-03)
- `app/src/main/java/com/kynos88/rogbattery/MainActivity.kt` — add missing `android.os.Build` import.
- `app/src/main/java/com/kynos88/rogbattery/TemperatureStatsStore.kt` — make `formatSnapshot` internal to match the internal `ThermalRange` parameter.
- `CHANGELOG-BETA-0.4.md` — record the compile follow-up.
