# ROG MANAGER V89.1 Hotfix08 Merged

Baseline: V89 Hotfix07 source.

## Changes
- Restored V88 independent CPU/GPU live-frequency sampler and worker lifecycle in V89.
- Restored V88 selected bottom-navigation pill styling and fade transition.
- Glass Studio wallpaper import is staged as preview; Reset is staged; Apply commits; Cancel restores the previous backdrop and deletes the staged preview.
- Wallpaper commit uses same-filesystem atomic rename through android.system.Os.rename.
- Preserved V89 palette overlays on custom wallpaper.
- App versionCode 90 / versionName 0.3.9-dev70-v89.1-hotfix08-merged.
- Standalone payload version 26; AIO staging version 26; AIO module versionCode 444; APK marker 90.
- Updated build and AIO package scripts to validate the new versions.

## Not included
- Gemini Telemetry Core / tmpfs IPC / FileObserver integration is not implemented.
- Live on-device duplicate supervisor diagnosis is not possible from uploaded source archives.
- APK/AIO package generation and device installation are not claimed here.
