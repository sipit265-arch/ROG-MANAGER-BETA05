# ROG MANAGER BUILD08 preparation status

This directory contains source changes for the next build, not a signed/installable BUILD08 release.

## Implemented
- Welcome video replaced with a two-slide banner slideshow. Existing banner artwork and welcome wording are reused. No video surface/player remains in `MainActivity`.
- Toast Helper launcher hiding now resolves the actual launcher component(s) and disables only those components, leaving the package and `ToastReceiver` enabled.
- AIO staging creates and protects the backup parent directory before making a stage backup.
- AIO packaging script generates the build manifest from final artifacts.
- Static regression test added at `tests/build08-regression.sh`.

## Verified in this workspace
- `tests/build08-regression.sh`: PASS.
- AIO staging regression suite: 35 PASS, 0 FAIL.
- Shell syntax: updated AIO `service.sh`, Toast Helper `toast_install.sh`, and packaging script parse successfully.

## Not yet verified / release blockers
- APK has not been rebuilt: this workspace has no Gradle executable, Android SDK `android.jar`, `aapt`/`apkanalyzer`, or Android build-tools. Existing Beta-0.4 APK is stale for the changed Kotlin welcome flow.
- No physical POCO X3 Pro runtime test has been performed for the new slideshow or PackageManager component hiding.
- AIO runtime path migration from `/data/adb/rogbattery` to `/data/adb/rogmanager` is not included in this patch; it requires a compatibility/rollback migration and dedicated recovery tests. Existing legacy paths must remain readable during that migration.
- Ultimatum coexistence remains a separate ownership audit; do not silently disable or uninstall it.

Do not flash/install this source patch as a BUILD08 release. First build APK version metadata and verify the installed app and AIO payload together, then package the AIO ZIP and run device tests.
