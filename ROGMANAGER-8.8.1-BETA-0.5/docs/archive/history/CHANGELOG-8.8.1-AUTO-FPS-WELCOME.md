# ROG MANAGER 8.8.1 Beta — Automatic FPS Overlay & Welcome Intro

## FPS → Overlay Settings
- Added an **Automatic FPS Overlay** master switch and a multi-select launcher-app picker directly inside the existing Overlay Settings page.
- The foreground package is read from the existing FPS daemon's atomic telemetry snapshot; no second `dumpsys` or Usage Access polling loop was added.
- The HUD appears only while one of the selected packages is foregrounded. It hides when the selected app leaves the foreground, including returning to the launcher.
- Disabling automatic mode stops auto-launch behavior. The manual FPS start/record path remains available; an active manual recording is not discarded when automatic mode is switched off.
- The setting and selected packages are restored at boot when overlay permission is still granted, and the saved mode resumes when returning from the overlay-permission screen.

## Welcome intro
- Rebuilt the bundled 1280x720 welcome video using the supplied wide banner and square emblem.
- Added the requested title: `Welcome To Republik Of Gosong [ R • O • G ]`.
- Retained the existing first-launch-only flow and changed its actions to **Continue** and **Skip**.
- Original image sources are preserved under `app/src/main/assets/welcome/`.

## Validation scope
- Static contract tests cover the settings placement, package persistence, daemon reuse, foreground/background visibility, manual path, boot restore, and no duplicate polling path.
- Existing FPS core/parser/HUD, telemetry IPC, CPU selector, UI regression, and welcome-flow tests are run separately.
- Android build and device interaction still require the Android SDK/Gradle environment and a real device; static checks are not represented as device validation.
