# Changelog — V89.1 Hotfix11 P1–P4 (Reconstructed)

- Rebuilt P1 IPC stale-snapshot rejection, missing-file clearing, and FileObserver directory recovery.
- Added P2 schema-v2 envelope and per-field validity/source/error metadata while retaining legacy schema-v1 parsing.
- Added P3 root sysfs battery telemetry producer using shell builtins, with current, average current, voltage, charge counter, learned/design capacity, temperature, and status fields.
- Connected BatterySensorReader to consume fresh IPC values as a fallback, while preserving direct sysfs priority and existing BMS/root/Android fallbacks.
- Retained P4 independent Battery Monitor/FPS consumer leases and FPS target lease.
- Bumped daemon protocol marker to `ipc.version=3`; payload remains `schema=2`.
- Added a fake-sysfs producer test and expanded IPC contract checks.

This reconstruction is based on the available Hotfix10 source and technical notes. It is not a recovered copy of an undelivered earlier P1–P3 ZIP.
