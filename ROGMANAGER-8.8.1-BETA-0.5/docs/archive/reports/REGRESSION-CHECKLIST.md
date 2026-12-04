# Regression Checklist

## Required on-device checks

- [ ] App starts and keeps package/version identity.
- [ ] Home, Charging, ROG, and FPS navigation.
- [ ] Header artwork aspect ratio and banner crop on the device.
- [ ] Glass cards, buttons, dialogs, and bottom sheets render without clipping.
- [ ] App Profiles list, add, change mode, delete, and settings.
- [ ] Device Faker list, add, change profile, delete identity.
- [ ] Force Stop selected app; cancel confirmation; verify success and missing-package error.
- [ ] Manual Battery / Balance / Gaming switching unchanged.
- [ ] Auto-switch toast appears after successful mode apply, with no stale or duplicate toast.
- [ ] Toast delay and CPU impact measured with per-app profiles enabled.
- [ ] Fast Charging settings and daemon unchanged.
- [ ] Battery Monitor service, statistics, and notification unchanged.
- [ ] FPS recorder and overlay controls unchanged.
- [ ] Root bridge, companion, daemon, config paths, and KernelSU integration.
- [ ] Device Faker v1.7.0 binary hash/ELF/dependency verification after binary is supplied.

## Environment checks already completed

- [x] Shell syntax check for ROG runtime scripts and install-root.sh.
- [x] Force Stop mock: success path.
- [x] Force Stop mock: missing package path.
- [x] Kotlin syntax parser scan (without Android type checking).
- [ ] Android Gradle build.
- [ ] On-device UI / functional regression.
