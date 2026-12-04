# CHANGELOG — V89.1 Hotfix09 FPS HUD

- Scope: update only the pre-existing FPS recorder and overlay. No second recorder/daemon.
- Added independently configurable HUD metrics and behavior toggles.
- Added frame-time display from the exact SurfaceFlinger per-tick `present2present` histogram, validating tick sequence and package.
- Added GPU temperature to the daemon telemetry payload and shortened sensor telemetry cadence from four seconds to two seconds.
- Added CPU maximum core clock display, battery temperature, live/session peak temperatures, thermal warning colors and background auto-hide.
- Retained one cached daemon snapshot per second; no per-metric `su` calls or extra root loops.
- Bumped app metadata to versionCode 91 / `0.3.9-dev71-v89.1-hotfix09-fps-hud`.
- Did not modify Battery Monitor, ROG Switcher, Fast Charging, Device Faker, Toast Helper, Glass Studio behavior, or non-FPS UI flows.
