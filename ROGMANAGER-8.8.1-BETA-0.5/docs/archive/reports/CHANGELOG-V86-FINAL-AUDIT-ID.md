# ROG MANAGER V86 — Final audit patch (source-level)

## Fixed in source
- FPS History: explicit list header, root status/navigation bar insets, larger accessible detail Back target, and Android 13+ OnBackInvokedCallback routing detail -> list.
- App Profiles: nested profile action/settings sheets return to App Profiles on system Back; Add Application refreshes the list after a successful bridge command.
- Restore mode: RESTORE is canonical; legacy SYS is migrated when RESTORE is absent and retained as a compatibility mirror/alias. UI reads/writes RESTORE; daemon continues reading RESTORE.
- Battery: BatteryManager capacity/counter/current fallback is merged after sysfs/root sources. FG estimate uses a short median window and conservative smoothing to suppress integer-SOC quantization jumps.
- Glass: stronger layered translucent surfaces, more visible specular sheen/rim/depth, more ambient elevation, and a preview label matching the selected style. Per-card bitmap blur is intentionally avoided to protect scrolling performance.

## Important limits
- This patch is source-only. Android Gradle build, APK signing, and device runtime tests must be performed in Termux/on the POCO X3 Pro.
- No dual-cell multiplier is applied. Battery topology must be established from actual sysfs/hardware evidence; this project targets POCO X3 Pro.
- Toast Switching to Gaming is considered already working per user confirmation; restore behavior is the changed path.
