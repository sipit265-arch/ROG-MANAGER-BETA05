# ROG MANAGER AIO — Migration Status Report

Baseline identity retained:
- applicationId: `com.kynos88.rogbattery`
- versionName: `0.3.9-dev33-rev5-cards`
- versionCode: `48`
- minSdk: `26`
- targetSdk: `36`

Baseline roles:
- DEV33 REV5 source: Android/Kotlin project base.
- FIX32 AIO ZIP: authority for root payload/runtime behavior.
- ROG Switcher v2.32.48 ZIP: authority for visual design and artwork.

## Work completed in this source copy

### 1. ROG Switcher visual migration — initial implementation
- Replaced the blue/teal palette with the legacy ROG Switcher dark green, mint, and glass palette.
- Replaced the plain header with a banner using the supplied `rog-header-bg.jpg` and `rog-header.png` artwork. Artwork is loaded from local app assets; no network dependency.
- Converted shared dashboard cards to a reusable green glass gradient with mint border and subtle elevation.
- Updated buttons, mode tiles, navigation colors, and shared app cards to the new palette.
- Converted App Profiles / Device Faker toolkit sheets to bottom sheets with handle, dark green gradient, rounded top corners, scrolling content, and close action.
- Converted the app picker to a searchable ROG-style bottom sheet with explicit Cancel/Save actions and original Android app icons.
- This remains a source-level migration; final visual inspection on the POCO device is still required.

### 2. Device Faker v1.7.0 — binary synchronized
- Supplied binary: `/mnt/data/rog-device-faker-v1.7.0.so`.
- SHA-256: `2882d1f9e81ba94659bb48c55a604cf3bb1c7e103facde17fa0b34db5109574b`.
- ELF: 64-bit, little-endian, AArch64, shared object, Android 24 target.
- Dependencies: `libdl.so`, `libc.so`; no RPATH/RUNPATH reported.
- Exported Zygisk entrypoints verified: `zygisk_companion_entry`, `zygisk_module_entry`.
- Replaced the source payload at `app/src/main/assets/payload/rog/zygisk/arm64-v8a.so`.
- Replaced both FIX32 AIO archive copies: `payload/rog/zygisk/arm64-v8a.so` and `zygisk/arm64-v8a.so`.
- Both packaged archive copies and the source payload have the exact same SHA-256 listed above.
- Preserved the previous source payload as `migration-backup-device-faker-v1.7.0/arm64-v8a.so.original` (excluded from distributable source ZIP).
- This validates binary format and packaging consistency, not runtime behavior on the user's device. On-device Zygisk load and app-spoof tests remain required.

### 3. Per-app Force Stop — implemented
- Added an allowlisted `rog_spoof_restart` route in `MainActivity.backendCommand`.
- Added a Force Stop action to each selected Device Faker app's action sheet.
- Added a confirmation dialog showing app label and package name.
- The UI invokes only the selected package. It does not call the legacy empty-argument mass-stop form.
- Hardened `spoof.sh restart` to reject an empty target, validate the package, verify that the package is installed with `pm path`, and return explicit `OK|force_stopped|package` or `ERR|...` output.
- Mocked shell verification passed for both a valid installed package and a missing package.

### 4. Toast Helper auto-switch delay — source fix applied
- Synchronized `gamed.sh` from FIX32 first, preserving its rule that profile toasts occur only after a real mode transition successfully applies.
- Reduced the daemon's default foreground polling interval from 3 seconds to 1 second. The loop still checks foreground apps only while the screen is on and per-app profiles are enabled.
- Replaced the global 5-second toast suppression with a 2-second debounce for the exact same package/template event, so a different app/profile transition is not suppressed by the previous event.
- Added a foreground re-check after applying a mode; if a different non-empty foreground package is already active, the stale toast is skipped.
- Manual mode switching code was not changed.
- Shell syntax passes. Actual device latency, CPU impact, and toast display still require on-device testing.

### 5. FIX32 regression protection — source payload synchronized
- Synchronized the ROG runtime shell scripts from FIX32 into the Android app payload assets, including `util.sh` and `gamed.pre-shim.sh`.
- Updated `install-root.sh` validation and copy lists so the FIX32 helper scripts are installed alongside the runtime scripts.
- Verified that Fast Charging payload files `backend.sh`, `service.sh`, and `integrity.sha256` are byte-identical between DEV33 source and FIX32 ZIP.
- Battery, Fast Charging, FPS, service, and other Kotlin implementation files were not rewritten as part of the UI patch.

## Verification performed

- `sh -n` passed for every ROG payload shell script and `install-root.sh`.
- Force Stop shell mock: valid package returned `OK|force_stopped|com.example.target`.
- Force Stop shell mock: missing package returned `ERR|package_not_installed|com.example.missing`.
- Device Faker binary format, architecture, dependencies, and exported Zygisk entrypoints verified using ELF inspection.
- SHA-256 matched across the source payload and both AIO ZIP binary locations.
- Both generated ZIP files passed `unzip -t` integrity checks.
- Kotlin parser scan found no Kotlin syntax diagnostics. Full Android compilation was not possible because this workspace has no Android SDK (`android.jar`), Gradle executable, or Gradle wrapper.
- Existing Fast Charging smoke test passed its first six checks, then exited when it attempted the `smart` command. FIX32's actual backend explicitly returns `ERR|Smart Fast Charging telah dihapus (UNSUPPORTED)`, while this older test still expects Smart Fast Charging. This is a stale test expectation, not evidence that the synchronized FC backend changed.
- The legacy v1.52 multi-node test is also stale/incompatible with FIX32: it references missing `mock.sh` from its own relative path and expects removed Smart FC / older multi-node behavior. It was not treated as a valid FIX32 regression test.

## Remaining blockers before release

1. Build the APK using Android SDK 36 and Gradle on the user's Termux environment or another Android build environment.
2. Run the APK and root scripts on the POCO device; visually inspect all screens and exercise all five workstreams.
3. Verify Device Faker v1.7.0 loads through Zygisk after installation/reboot and test per-app spoofing on selected apps.
4. Verify Toast Helper latency, CPU impact, and no duplicate/stale toasts during real app/game switching.
5. Produce and validate the final installable AIO ZIP with the new APK, if the APK build succeeds. The updated FIX32 package ZIP currently contains the synchronized Device Faker binary but still contains the pre-existing APK.

No APK was installed, no module was installed, and no user device files were modified.
