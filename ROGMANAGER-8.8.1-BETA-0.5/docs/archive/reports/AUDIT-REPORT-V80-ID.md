# Audit report — ROG MANAGER V80

## Source inspected
`ROGMANAGER-V79-AUDIT-SOURCE.zip` (the V79 project source supplied in the Project).

## Findings and fixes

### Battery current / voltage / measured row
- The Battery card rendered from `latestSensors` every second, but the Fast Charging `Measured` row was only refreshed when a root snapshot callback arrived (normally on the slower root-poll cycle). This could leave Measured showing an older sample while Current had already updated.
- BatteryMonitorService could substitute `BatteryManager.CURRENT_NOW` when the sysfs current was missing. MainActivity did not use that fallback, so notification and dashboard could display different sources.
- MainActivity's Measured row had a separate sticky-intent voltage fallback. The dashboard and notification could therefore mix values sampled from different paths/times.
- V80 introduces one process-wide 4.5-second `BatterySensorReader` snapshot shared by MainActivity and BatteryMonitorService. The sticky battery intent is merged as a common fallback for level, voltage, temperature and status. The same canonical current/voltage sample feeds the Battery card, Measured row, notification electrical text and charge-speed classifier.
- BatteryManager current remains available only as an internal BatterySessionEngine fallback; it is no longer substituted into the user-visible notification current. If canonical current/voltage is unavailable, electrical display shows unavailable instead of mixing sources.
- Measured telemetry now refreshes on each one-second Activity UI tick from the same `latestSensors` snapshot as the Battery card. Current rounding and voltage mV conversion were aligned.

### Health 101.2%
- Learned full capacity can exceed the nominal design value due to fuel-gauge calibration. The old ratio could consequently report 101.2% as battery health.
- V80 caps the estimated health ratio at 100.0%. Learned capacity remains shown separately; the health figure is still an estimate, not a laboratory battery-health measurement.

### Theme crash and Glass Studio
- The old `recreate()` path could destroy `dashboardWorker` while a late root snapshot callback still called `requestDashboardRefresh()`. V80 marks the Activity destroyed before executor shutdown, guards callbacks and worker submission, catches executor rejection, and prevents the periodic refresh runnable from rescheduling after destruction.
- The three static palette cycle is replaced with Glass Studio: palette selector, tint opacity, backdrop blur, outline strength, shadow elevation, performance mode, and a live preview.
- Android 12+ window backdrop blur is used for the app's translucent backdrop and editor dialog. Performance mode (enabled by default) disables blur. Vendor blur failures are caught and fall back safely. The UI content itself is not blurred.
- This is an adaptation of the relevant PLEnhanced glass editor concepts; it does not import the Xposed launcher hooks or implement a full real-time refraction shader.

## Preserved
- FPS recorder, daemon, telemetry and seven-session history source files were not changed.
- ROG and Fast Charging root payload scripts/configuration were not changed.
- No GPU governor or frequency policy was changed.
- Existing preferences and session history are not reset.

## Validation
- Static audit assertions: 13/13 passed.
- Kotlin parser check: no syntax diagnostics. Android symbols could not be resolved by the standalone parser because this environment has no Android SDK classpath.
- Fast Charging logic: 26/26 passed.
- Patch17 smoke: 26/26 passed.
- Tuning: 64/64 passed.
- Device Faker: 42/42 passed.
- FPS parser audit: passed.
- Localization audit: passed.
- Installer root guard: 6/6 passed.
- Two existing UI audits each report five failures; the exact same five failures were reproduced on the unmodified V79 source, so they are baseline failures, not introduced by V80.
- The legacy v1.52 mass-node test did not complete successfully in this environment (fixture/test harness failures and timeout); Fast Charging payload files were not modified.
- Full Android Gradle build and device runtime test remain to be performed in Termux/on the POCO X3 Pro; Gradle and Android SDK platform 36 are unavailable in this build container.
