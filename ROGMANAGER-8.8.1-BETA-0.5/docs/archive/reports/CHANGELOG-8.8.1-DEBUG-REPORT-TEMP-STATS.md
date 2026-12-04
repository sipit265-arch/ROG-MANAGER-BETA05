# ROG MANAGER 8.8.1 Beta — Debug Report & Thermal Statistics

## HOME — Debug Report
- Added `GENERATE DEBUG REPORT` as the final action in the HOME overview.
- Collects app/build/device metadata, root manager response, ROG AIO module metadata, app service state, thermal zone readings, selected build properties, relevant logcat entries, and current CPU/GPU temperature statistics.
- Collection runs on a worker thread with per-command timeouts and bounded output.
- Creates a timestamped report in app cache and opens Android's share chooser with the report text.
- Missing root/commands are recorded as unavailable rather than causing a false success for individual sections.

## CPU/GPU temperature statistics
- Added persistent MIN / AVG / MAX aggregation for valid CPU and GPU thermal samples.
- Samples are recorded by BatteryMonitorService at its existing 5-second sampling cadence.
- Expanded battery monitor notification now includes current CPU/GPU temperatures and their MIN / AVG / MAX values.
- ROG tab status includes the same persistent MIN / AVG / MAX values.
- Values use the configured temperature unit; unavailable statistics remain `—` until valid samples arrive.

## Validation limits
- Static source inspection completed.
- Full Android/Gradle build and device-side verification were not possible in this workspace because Android SDK and Gradle are unavailable.
