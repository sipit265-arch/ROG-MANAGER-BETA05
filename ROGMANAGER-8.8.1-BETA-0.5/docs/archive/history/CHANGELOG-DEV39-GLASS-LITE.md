# DEV39 UI4 Glass Lite — version 59

Base: ROG MANAGER v58 (`0.3.9-dev39-ui4-fkm-integrated-home-fix1`).

## UI changes
- Applied a consistent dark blue/teal Glassmorphism palette to the app background, header, navigation, FKM dashboard cards, detail cards, ROG/Charge/FPS surfaces, controls, custom sheets, and AlertDialogs.
- Uses static gradient drawables, translucent fills, thin strokes, and restrained elevation.
- Deliberately does not use real-time blur, shader effects, continuous animation, or additional sensor/root polling.
- Retains the existing ROG accent identity with a cool teal glass highlight.

## Responsiveness and dashboard behavior
- Dashboard rendering now keeps a separate content signature for each card. A changing CPU frequency/load updates only the CPU card instead of rebuilding all five cards.
- CPU grid views are created only when the CPU card's displayed data changes.
- Removed the BatteryManager capacity query from `renderDashboard()`; the UI now uses the latest sensor snapshot and displays a dash until a valid level is available.

## System data presentation
- Load average display now shows only the three load-average windows from `/proc/loadavg`; scheduler task counts and last PID are no longer mixed into the Loadavg field.
- Entropy is labeled as available bits, not as a percentage.

## Preserved
- Root bridge, ROG tuning, Fast Charging backend, Device Faker, Toast Helper, FPS recorder, BatteryMonitorService, session metrics, notification layouts, and payload module files were not intentionally changed.
- No KernelSU module is replaced by this source update.

## Build / validation note
- Source versionCode: 59
- Source versionName: `0.3.9-dev39-ui4-glass-lite`
- XML resources and ZIP integrity are checked in the supplied archive. An Android Gradle build and on-device performance validation still need to be run in the user's Termux/device environment.
