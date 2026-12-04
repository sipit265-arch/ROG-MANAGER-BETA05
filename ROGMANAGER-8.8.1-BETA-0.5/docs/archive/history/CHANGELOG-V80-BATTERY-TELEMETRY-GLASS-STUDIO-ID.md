# ROG MANAGER V80 — Battery Telemetry & Glass Studio

## Battery telemetry audit
- MainActivity and BatteryMonitorService now use the same process-wide BatterySensorReader snapshot with a 4.5-second shared sampling window.
- Current, voltage, status and battery temperature are merged into one canonical snapshot. ACTION_BATTERY_CHANGED is used only as a common fallback for level, voltage, temperature and status.
- The notification no longer substitutes BatteryManager CURRENT_NOW for the electrical current shown to users. BatteryManager current remains a fallback for internal battery-session integration only.
- The Fast Charging Measured row no longer reads a separate sticky voltage sample. If canonical current or voltage is unavailable, the UI reports unavailable instead of mixing different sources.
- Dashboard current and Measured/notification current use the same rounded mA convention; voltage uses the same integer mV convention; power is derived from the same current and voltage sample.
- Health percentage is capped at 100.0%. Learned capacity may exceed nominal design capacity because of gauge calibration; that does not mean battery health exceeds 100%. The displayed value remains an estimate, not a laboratory battery-health test.

## Glass Studio
- Replaces the one-tap palette cycle with a Glass Studio dialog and live preview.
- Palette, tint opacity, backdrop blur radius, outline strength and shadow elevation can be adjusted and saved.
- Android 12+ window backdrop blur is applied to the translucent app backdrop and Glass Studio dialog; Performance mode disables window blur and is enabled by default to protect responsiveness. Cards retain lightweight translucent surfaces so text and charts are not blurred.
- Settings persist in `rog_ui`; applying them recreates MainActivity.

## Lifecycle crash fix
- MainActivity marks itself destroyed before shutting down workers.
- Late root snapshot callbacks are prevented from touching destroyed views.
- Dashboard/sensor/kernel worker submissions guard lifecycle state and handle executor rejection.
- Refresh runnable no longer reschedules after Activity destruction.

## Preserved
- FPS recorder, daemon and 7-session history logic are unchanged.
- ROG/Fast Charging backend scripts and module configurations are unchanged.
- GPU governor behavior remains untouched.
- Battery session history and preferences are not reset.

## Validation status
- Static source inspection and Kotlin parser pass attempted.
- Full Android Gradle build and device runtime verification must still be run in Termux/on-device; this environment does not have Android SDK platform 36 or Gradle installed.
