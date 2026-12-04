# Beta-0.4 version and staging identity

| Identifier | Beta-0.4 value | Beta-0.3 predecessor | File |
|---|---:|---:|---|
| Release string | `8.8.1 Beta-0.4` | `8.8.1 Beta-0.3` | `app/build.gradle.kts`, module props |
| APK versionCode | 889 | 888 | `app/build.gradle.kts` |
| AIO module versionCode | 459 | 456 | `aio-hf15-r2-template/module.prop` |
| ROG engine versionCode | 440 | 439 | `payload/rog/module.prop` |
| AIO `STAGE_VERSION` | 34 | 32 | `aio-hf15-r2-template/service.sh` |
| Standalone payload `VERSION` / Kotlin `PAYLOAD_VERSION` | 29 | 28 | `payload/install-root.sh`, `RootEngineInstaller.kt` |
| FC `FC_PAYLOAD_VERSION` | 33 | 32 | `payload/fc/service.sh` |
| `fc_policy_version` | 2 | 2 | `payload/fc/backend.sh` |

## No-downgrade history reviewed

- `docs/archive/reports/TEST-REPORT-HF6-R4.md` records AIO module versionCode 455 and stage marker 31.
- `docs/archive/reports/TEST-REPORT-BETA-0.1.md` records AIO 455, APK 886 and stage 31.
- Beta-0.3 source identity and audit documents record AIO 456, ROG engine 439, stage 32, standalone payload 28 and FC payload 32.
- The Beta-0.4 active values are strictly above the immediately preceding Beta-0.3 values where the corresponding runtime payload changed. APK 890 > 888, AIO 459 > 456, ROG engine 440 > 439, stage 34 > 32, standalone payload 29 > 28 and FC payload 33 > 32.
- `fc_policy_version` remains 2 because no configuration schema change is made. It must not be bumped merely because the FC executable payload changed.

## Migration paths retained

- Legacy package `com.kynos88.rogbattery` is removed only after the new `com.kynos88.rog` APK has been installed and verified by PackageManager path, versionCode and SHA-256.
- `/data/adb/service.d/rogbattery.sh` retirement remains backed up by the AIO staging flow.
- FC policy migration `fc_policy_version=2` remains intact.
- `rollback-root.sh`, root ownership journals, and legacy module conflict guards remain present.
- The active template is `aio-hf15-r2-template`; historical HOTFIX14 references remain only in archived history.
