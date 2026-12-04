# Beta-0.5 source change inventory

- `app/src/main/java/com/kynos88/rogbattery/MainActivity.kt` — Fastcharging RESET UI and Welcome composition.
- `app/src/main/java/com/kynos88/rogbattery/WelcomeGifView.kt` — view-scoped Android Movie GIF renderer.
- `app/src/main/res/raw/welcome_intro.gif` — user's uploaded animated GIF.
- `app/src/main/res/drawable-nodpi/welcome_qogk_artwork.jpg` — exact Qog_K artwork from source archive.
- `app/src/main/java/com/kynos88/rogbattery/FpsRecorderService.kt` — compact bubble tap/drag expansion and idle timer behavior.
- `app/src/main/java/com/kynos88/rogbattery/DeviceDashboardReader.kt` and `CpuFrequencySelection.kt` — active CPU cap-aware live-clock selection.
- `app/src/main/assets/payload/fc/backend.sh` — reviewed safe Ultimate v14 Fastcharging subset and journaled step-charging ownership.
- `app/src/main/assets/payload/rog/toast_install.sh` — preserves existing data-app/update copies; no automatic uninstall.
- `aio-hf15-r2-template/post-fs-data.sh` — scoped Toast Helper SELinux relabel attempt.
- `scripts/package-aio-hf15-r2.sh` — packages the post-fs-data hook and labels output Beta-0.5.
- `aio-hf15-r2-template/stage-test.sh` — verifies the hook and derives module version dynamically.
- `tests/rog/toast-helper-install-regression.sh` — verifies the narrow SELinux hook, data-app preservation, and AIO hook inclusion.
- Welcome/FPS regression test scripts updated for current behavior; stale Beta-0.4 welcome/version assertions were corrected.

No APK or final AIO ZIP is included in this source patch.
