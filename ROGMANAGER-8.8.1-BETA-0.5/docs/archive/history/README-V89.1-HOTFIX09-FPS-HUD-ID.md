# ROG MANAGER V89.1 Hotfix09 — FPS HUD

## Baseline and version
- Baseline: uploaded V89.1 Hotfix08 merged source + matching APK (versionCode 90).
- App release: versionCode `91`, versionName `0.3.9-dev71-v89.1-hotfix09-fps-hud`.
- This update is scoped to the existing FPS recorder/HUD only. Battery Monitor, ROG Switcher, Fast Charging, Device Faker, Toast Helper, Glass Studio, and the existing native UI are preserved.
- Standalone root payload remains version 26. AIO stage marker remains 26; AIO module code remains 444.

## FPS HUD changes
1. Expanded the existing floating bubble into a compact multi-row pill; no parallel recorder or daemon was added.
2. Independent ON/OFF preferences: FPS, frame time, CPU/GPU/SoC/battery temperatures, GPU/CPU clocks, session peak temperatures, thermal warnings, and auto-hide while the target game is in the background.
3. FPS and frame-time values refresh on the one-second daemon tick. CPU/GPU/SoC telemetry refreshes every two seconds in the existing daemon.
4. Frame time is a weighted mean of the `present2present` histogram and is accepted only when the `# tick=<seq>` header and exact foreground package match the current snapshot.
5. Session peak temperatures are tracked while the HUD service is active. Thermal colors use configurable warning/critical thresholds (defaults 70°C / 85°C).
6. All metrics reuse one cached daemon snapshot per second; no additional per-metric root shell/sysfs polling was introduced.

## Validation performed
- FPS HUD pure metric audit: 7/7.
- FPS core audit: 132/132.
- FPS parser audit: PASS.
- FPS daemon tick test: 23/23, including six-field FULL telemetry and tick/window binding.
- V89.1 merge regression: 16/16.
- Dashboard regression: 20/20.
- Glass Studio audit: PASS.
- Fast Charging logic: 26/26.
- Device Faker: 42/42.
- APK build was not run in this execution environment: Gradle and Android SDK platform 36 are absent here. The uploaded V89.1 Hotfix08 APK is only the baseline and is not relabeled as a Hotfix09 APK.
- No device/runtime test is claimed; real thermal zone naming and overlay behavior must be confirmed on the POCO X3 Pro.

## Build on the device (Termux)
```sh
bash build-termux.sh
```
Requires JDK 17, a compatible Gradle installation, and Android SDK platform 36. The script validates versionCode/versionName and APK signature when the corresponding Android tools are installed.

## AIO packaging
```sh
bash scripts/package-aio-v66.sh \
  /sdcard/Download/rog-manager-v89.1-hotfix09-fps-hud.apk \
  /sdcard/Download/ROGMANAGER-AIO-V66-KSU-APK87-HOTFIX05-GLASS-STUDIO.zip \
  /sdcard/Download/ROGMANAGER-AIO-V66-KSU-APK91-HOTFIX09-FPS-HUD.zip
```
The packager still requires the validated V66 v4.6 base archive (module code 443 / APK marker 87). It refuses other bases to avoid downgrading existing AIO features.
