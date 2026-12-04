# ROG MANAGER 0.3.9-dev6 — Full native UI redesign

## Design intent
An original ROG visual language informed by broad interface principles observed in the supplied Moha Lab screenshot: a strong dashboard hierarchy, grouped modular information, compact metric tiles, generous spacing, a persistent capsule navigation bar, and clear feature-specific screens. No Moha Lab source code, assets, wording, logo, branding, or exact screen composition is reused.

## UI changes
- Rebuilt the application shell with a dark navy canvas, aqua accent system, rounded layered panels, and persistent four-tab capsule navigation.
- Reworked the Battery page into a telemetry dashboard with a prominent battery hero, progress indicator, two-column metric grid, session actions, and Root Engine status panel.
- Reworked Charging into a dedicated control center with separate cards for Current Limit, Charge Limit, Thermal Protection, and capacity configuration.
- Reworked ROG into a performance profile page with three mode actions and a separate App Profiles / Device Faker toolkit.
- Reworked FPS into a focused recorder panel with a clear permission and measurement explanation.
- Preserved existing feature callbacks and bridge commands.

## Safety / preserved behavior
- Baseline: uploaded ROG MANAGER 0.3.9-dev4 source.
- BatteryMonitorService, BatterySessionEngine, BatterySensorReader, ChargeSpeedClassifier, root bridge payloads, and backend scripts are unchanged from DEV4.
- Sensor/root polling cadence and worker-thread behavior are unchanged.
- No sysfs writes, SELinux changes, charging-node changes, module disable markers, or root payload migration changes are introduced by this UI pass.

## Build identity
- Application ID: `com.kynos88.rogbattery`
- Version code: `17`
- Version name: `0.3.9-dev6`
- Compile / target SDK: `36`

## Validation status
- Source changes and package metadata reviewed.
- Shell build script syntax check: run before delivery.
- Android Gradle build and device runtime regression: not run in this environment. Build and verify on the user's Termux / Android SDK 36 environment before installation.
