# ROG MANAGER 8.8.1 Beta-0.5 — changelog

## Release identity
- Application: `com.kynos88.rog`, version `8.8.1 Beta-0.5`, versionCode `891`.
- KernelSU AIO: `rog_manager_aio`, version `8.8.1 Beta-0.5`, versionCode `460`.
- APK and AIO must be built and paired from this same source tree.

## Fastcharging
- Integrates the reviewed safe subset of The Next Ultimatum v14 Fastcharging behavior into the AIO-owned FCC backend.
- QCOM `restrict_cur`/`restrict_chg` is used only when the expected node pair is verified; otherwise the backend uses one verified FCC fallback.
- Supported `step_charging_enabled` ownership is journaled. OFF and RESET release only ROG-owned values.
- Charge Limit, capacity statistics, session history, AICL, JEITA, Thermal HAL, thermal engine and cooling devices remain independent. No thermal protections are disabled.

## Toast Helper
- Adds a narrow `post-fs-data.sh` hook that attempts `restorecon`/`chcon` to `system_file` only for the bundled Toast Helper source/mount directory and APK.
- Removes automatic uninstall of a data-app/update copy; existing user copies are preserved.
- PackageManager visibility and AVC result still require device verification after reboot. Source regression checks pass 7/7.

## FPS
- Compact bubble expands on tap or drag and preserves its position.
- Expanded-panel tap restarts the idle timer; idle auto-collapse remains three seconds.
- Recording continues through the existing recording state gate.

## Welcome
- Slide 1 bundles the user's uploaded animated GIF and the exact Qog_K infinity-chip/digital-mask artwork from the source archive.
- `WelcomeGifView` uses Android `Movie`, scales with FIT_CENTER and animates only while attached.
- The ASUS ROG eye logo is not used in this composition. Asset/renderer checks pass 8/8 and slideshow checks pass 10/10.
- Requested text: `WELCOME TO REPUBLIK OF GOSONG` and `【 Ｒ • Ｏ • Ｇ 】`. Slide 2 retains the static banner.

## CPU / QS
- CPU dashboard avoids presenting `scaling_cur_freq == scaling_max_freq` as a measured live clock when no hardware telemetry is available.
- QS theme code remains app-local; actual tile-size regression reproduction still requires the target ROM.

## Release gates still required
- Android/Kotlin compile, APK build, signer continuity, APK/AIO byte pairing and ZIP package test.
- POCO X3 Pro checks for Toast Helper SELinux/PackageManager, charging, CPU mode behavior, FPS overlay/recorder, Welcome rendering and QS dimensions.
