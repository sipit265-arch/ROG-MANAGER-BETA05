# PAYLOAD DECISION — ROG MANAGER 8.8.1 Beta-0.4

- APK identity: `com.kynos88.rog`, versionCode `891`, versionName `8.8.1 Beta-0.5`.
- AIO module: `rog_manager_aio`, versionCode `460`.
- ROG engine: versionCode `440`.
- AIO staging marker: `STAGE_VERSION=34` (AIO service lifecycle and staging behavior changed).
- Standalone payload: `VERSION=29` and Kotlin `PAYLOAD_VERSION="29"` (FC payload files changed).
- FC payload: `FC_PAYLOAD_VERSION=33`; `fc_policy_version=2` remains unchanged because its configuration schema did not change.

The Beta-0.3 values (APK 888, AIO 456, ROG engine 439, stage 32, standalone 28, FC 32) are all below this release identity. Historical AIO 455 / stage 31 records are retained as migration evidence. The AIO package must include the verified matching APK; the source archive is not a flashable module.

The recovery hook is copied to `/data/adb/service.d/rogmanager-fc-recovery.sh` only when FC restoration fails. It retries once per boot, keeps HOLD/journals/ownership markers while unresolved, and defers APK removal until restoration and PackageManager confirmation succeed.
