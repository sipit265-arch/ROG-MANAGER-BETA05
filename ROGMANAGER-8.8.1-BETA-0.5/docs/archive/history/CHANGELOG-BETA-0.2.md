# ROG MANAGER 8.8.1 Beta-0.2 Changelog

- Existing Charge Limit HOLD verification still waits up to 8 seconds and requires two consecutive low-current samples.
## English-only UI
- Added normalization for legacy Indonesian responses from Capacity, Charge Limit, FCC, and mode/backend messages.
- Added localization regression cases for the exact mixed-language messages observed in the December 1 screenshots.

## CPU/GPU telemetry
- CPU per-core current frequency is sampled every 500 ms on an isolated worker.
- Missing CPU current-frequency samples clear the affected NOW value instead of preserving a stale reading.
- Added one-pass thermal snapshot aggregation for all valid matching CPU and GPU thermal zones.
- NOW and MAX are both the highest sensor temperature in the same snapshot; MIN and AVG use that same valid sensor set.
- Thermal snapshots refresh every second off the UI thread.
- ROG Performance and battery notification now render the same-snapshot ranges rather than session-accumulated ranges.

## Fast Charging status accuracy
- Replaced ambiguous `verified` wording with `FCC limit read back`.
- Success messaging now explicitly states that a requested FCC limit read-back does not prove fast-charge protocol negotiation or guarantee actual current.

## Debug Report history UI
- Added a compact Recent Debug Reports card under Home > Diagnostics.
- Card displays saved ZIP count, latest report name, local timestamp, and file size.
- Added direct history access from the card; existing local ZIP history retains share, export, and delete actions.
- History refreshes after report generation and deletion. No cloud upload was added.

## Release identity
- APK source metadata advanced to `8.8.1 Beta-0.2`, versionCode `887`.
- Companion AIO must be advanced and rebuilt with the matching Beta-0.2 APK before this becomes a paired installable release.
