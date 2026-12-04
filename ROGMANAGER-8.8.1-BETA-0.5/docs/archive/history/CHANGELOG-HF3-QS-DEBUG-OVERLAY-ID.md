# HF3 — Quick Settings, Debug Report Actions, Automatic Overlay Stabilization

## Quick Settings
- Added a ROG MODE tile that cycles the existing AIO mode engine: Battery → Balance → Gaming → Battery.
- Added a dedicated FPS RECORD tile that starts/stops a recording session without opening the floating overlay.
- FPS tile state is persisted and refreshed when the recording gate changes. First use initializes the FPS daemon without displaying the manual bubble.

## Debug reports
- The ready dialog exposes Save to Downloads…, Share, and History as visible dialog actions.
- Existing report ZIP history retains per-report Share, Save, and Delete actions. Export uses the Storage Access Framework; sharing uses the read-only DebugReportProvider.

## Automatic FPS overlay
- Missing daemon snapshots no longer force the overlay into a background/hidden state.
- Visibility transitions require two consecutive matching foreground decisions, preventing transient one-second samples from repeatedly adding/removing the overlay window.
- Manual overlay and recording behavior remain separate from automatic app-triggered visibility.

## Validation
- Run `tests/qs-overlay-regression.sh` and `tests/debug-report-contract.sh`.
- Android APK compilation and device verification are still required; static tests do not prove OEM Quick Settings behavior or real foreground-package stability.
