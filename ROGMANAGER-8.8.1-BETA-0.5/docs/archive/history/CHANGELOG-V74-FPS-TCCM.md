# v74 — FPS Record TCCM-style bubble

Scope: FPS Record only. Other application pages and root backends are unchanged.

- FPS Recorder foreground service now owns live overlay, recording session, stop/save, and close lifecycle.
- Start opens a live FPS bubble without automatically creating a recording.
- Bubble controls: red `Rec` starts sampling; `Stop` finalizes and saves the current session while live FPS remains visible; `×` finalizes an active session and closes the overlay.
- Bubble is freely draggable by dragging the FPS readout; its position is persisted. REC/STOP/X remain independently clickable.
- Existing SurfaceFlinger daemon and `FpsSession` JSON/statistics schema are retained.
- Activity destruction no longer kills the daemon behind a still-running foreground overlay service.
- APK version: 74 (`0.3.9-dev54-fps-tccm`).

Validation note: source-level checks only in this environment; Android Gradle build and on-device behavior still need to be run in Termux.
