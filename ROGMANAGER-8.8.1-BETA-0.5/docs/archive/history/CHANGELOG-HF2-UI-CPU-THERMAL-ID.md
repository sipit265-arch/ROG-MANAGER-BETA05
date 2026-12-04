# ROG MANAGER 8.8.1 Beta HF2 — UI, CPU Clock & Thermal Refresh Fixes

## Fixes
- CPU per-core clock selection now accepts a valid `scaling_cur_freq` value even when it equals `scaling_max_freq`. Qualcomm OSM policy nodes can report the active clock at the current cap; suppressing that value caused blank core slots. Hardware `cpuinfo_cur_freq` / `cpuinfo_avg_freq` remains preferred.
- GPU identity card no longer repeats the complete GLES model string after Vendor, Renderer and Version.
- RAM percentage display now rounds Used once and calculates Free as `100 - Used`, so the two displayed percentages always total 100%.
- HOME header is a full-bleed banner with a bottom dark gradient, Telegram glass button at top-right, two-line module/APK version at bottom-left, and THEMES pill at bottom-right. The former separate rows and excess gap below the banner are removed.
- ROG status temperature and MIN/AVG/MAX text is refreshed by the existing one-second UI loop. The actual CPU/GPU extrema and average continue to be accumulated by the Battery Monitor service at its five-second sample cadence.

## Validation
- CPU frequency selection audit: 6/6 PASS.
- UI regression audit: 14/14 PASS.
- Header/welcome audit: 10/10 PASS.
- Merged dashboard audit: 20/20 PASS.
- Debug report contract: 14/14 PASS.
- Full Android APK build and device verification remain pending; this environment does not contain Gradle or an Android SDK.
