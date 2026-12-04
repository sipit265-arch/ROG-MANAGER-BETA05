# ROG MANAGER 8.8.1 Beta — Debug Report ZIP

## Changes
- Kept the existing Debug Report action as the final item on the HOME overview; no duplicate button was added.
- Replaced temporary plain-text sharing with a ZIP diagnostic bundle.
- Added per-section collection status (`OK`, `PARTIAL`, `TIMEOUT`, `UNAVAILABLE`) and a summary manifest so missing diagnostics are explicit.
- Added bounded root command collection, thermal and battery sysfs snapshots, service/module status, filtered recent error logs, app/device information, app preferences, and CPU/GPU temperature statistics.
- Added best-effort redaction for serial/IMEI/MEID/Android ID, MAC addresses, and credential-like log values.
- ZIP archives are retained in the app's Debug Reports directory. Users can export a copy through Android's Storage Access Framework, share the ZIP, browse generated reports, or delete an old report.
- Added a read-only, grant-only content provider for ZIP sharing. It rejects path traversal and write access.
- No diagnostic report is uploaded automatically.

## Validation
- Static Debug Report contract checks: see `tests/debug-report-contract.sh`.
- Android Gradle build and on-device storage/share validation remain required; this workspace does not currently include Gradle or Android SDK.
