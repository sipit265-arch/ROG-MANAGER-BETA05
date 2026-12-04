ROGBattery standalone backend migration - 2026-11-06

This source bundle embeds the Fast Charging and Anymore ROG runtime payloads in app assets.
On the first FC/ROG WebUI command, WebUiKsuBridge stages the payload into:
  /data/adb/rogbattery/fc
  /data/adb/rogbattery/rog
and installs a KernelSU/Magisk-style /data/adb/service.d/rogbattery.sh boot hook.

Charging migration scope:
- Only charging-related features from Fast Charging v1.52 are migrated: FCC Current Limit/Boost preset path, Charge Limit HOLD/RELEASE with exact ownership journals, Thermal Control, capacity setting, live charging monitor, session/power-range telemetry, reset, diagnostics and boot persistence.
- FCC backend prefers the matching qcom-battery restrict_cur/restrict_chg interface when present; otherwise it probes FCC constant_charge_current_max candidates. It never mass-writes candidate nodes, never chmods sysfs, and never treats USB ICL nodes as FCC.
- Every owned sysfs change is journaled, read back, and restored to its exact prior value only while ROG still owns that value. Kernel AICL/JEITA and other independent kernel votes remain in place.
- The original app UI is retained unchanged by this charging-only patch. Non-charging ROG features are not changed by this patch.
- Manual tuning actions and the 8-second tuning enforcement watcher are disabled.
- Existing ROG config is copied only when destination files do not exist. Existing module folders are not deleted or automatically disabled.
- The Zygisk provider (e.g. Zygisk Next) is still required to load the bundled Device Faker Zygisk payload; this APK does not replace the Zygisk provider.

Important:
- This is a source migration build, not a claim of fully verified device runtime. QCOM backend source compatibility is implemented; actual current-limit effect still requires device validation.
- Test the app with root granted, open FC/ROG WebUI once to stage the payload, then reboot and verify logs under /data/adb/rogbattery/logs.
- Do not uninstall old modules until standalone behavior is verified. Their existing data is preserved.

Device Faker packaging note:
- The APK stages the Device Faker engine payload as a small Zygisk module named rogbattery_devicefaker so the installed Zygisk Next provider can load it at boot. This is not the old Anymore ROG Switcher module and contains no ROG CPU/GPU backend/service. Zygisk Next remains a required provider.

Legacy module handling:
- On first standalone payload installation, existing Anymore ROG and Fast Charging config/session files are copied into /data/adb/rogbattery.
- The old module directories are retained but receive a `disable` marker so their boot services do not race the app-owned services after the next reboot. To roll back, remove the `disable` marker from the old module directory in KernelSU and reboot. No module data is deleted.
