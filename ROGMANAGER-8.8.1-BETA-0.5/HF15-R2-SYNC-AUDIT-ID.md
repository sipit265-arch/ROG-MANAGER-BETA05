# HF15-R2 synchronization audit (2026-12-03)

## Canonical inputs

- BUILD08 source archive supplied in this conversation.
- Device staging backup `ROGMANAGER-HF15-STAGING-BACKUP.tar.gz` supplied in this conversation.
- APK embedded in that staging backup (package `com.kynos88.rog`, versionCode 889).

## Source changes

- AIO template moved to `aio-hf15-r2-template`; active packager moved to `scripts/package-aio-hf15-r2.sh`.
- AIO module versionCode is 459; user-facing module version remains `8.8.1 Beta-0.4` to pair with APK versionName.
- APK versionCode target is 890 because the embedded payload source is changed relative to the installed APK 889.
- AIO `STAGE_VERSION` is 34 so a corrected module forces runtime payload restaging.
- PM probe in `uninstall.sh` and `fc-recovery.sh` is tri-state. A failed/empty `pm path` result is cross-checked with `pm list packages`; Binder/PM errors remain UNKNOWN and preserve APK/pending marker/recovery hook.
- AIO service template retains BUILD08 backup-parent creation and mode 0700 safeguards.
- App payload source remains canonical. The source toast launcher resolver uses `query-activities` and component-only disabling.
- The companion `ROGToastHelper.apk` is carried as an opaque prebuilt input because its original source is absent from the supplied BUILD08 archive; its SHA-256 is recorded in `vendor/prebuilt/README.md`.

## Exact blocker preventing a flashable release

The supplied device APK (versionCode 889) differs from the current source in exactly one app payload asset: `assets/payload/rog/toast_install.sh`. The current source dynamically resolves launcher components; the supplied APK uses a fixed `MainActivity` component. The packager now checks every payload asset and rejects any mismatch. A new APK versionCode 890 must be built from this source and signed with the same certificate as the installed app before an AIO ZIP can be generated safely.

No new flashable AIO ZIP is included in this source patch. Do not flash the earlier HF15-R1 package as a substitute.

## Host validation

- AIO stage harness: 35/35 PASS.
- Uninstall static PM-guard test: 7/7 PASS.
- FC uninstall/recovery dynamic test: 38/38 PASS, including simulated Binder transaction failure.
- Version consistency: 40/40 PASS.
- BUILD08 source regression: PASS.
- V891 merge regression: 17/17 PASS.
- Package migration regression: 18/18 PASS.
- POSIX/Bash shell syntax: 77/77 files PASS.
- APK/source payload pairing against supplied APK: 26 matching, 1 mismatch (`rog/toast_install.sh`) — intentionally BLOCKED.

## Not performed

- Android APK compilation.
- APK signature-certificate continuity verification.
- Flashable AIO ZIP generation from the rebuilt APK.
- Physical POCO X3 Pro installation, reboot, FC operation, uninstall, and rollback tests.
