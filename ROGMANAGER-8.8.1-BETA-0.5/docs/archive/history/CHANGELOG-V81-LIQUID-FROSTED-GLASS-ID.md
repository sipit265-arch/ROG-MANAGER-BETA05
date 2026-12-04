# ROG MANAGER V81 — Liquid & Frosted Glass Studio

## Theme adaptation
- Extends the existing native Glass Studio with a persistent Liquid Glass / Frosted Glass surface-style switch.
- Liquid style uses a brighter specular top sheen and brighter fine rim. Frosted style uses a softer, more diffuse translucent surface.
- Existing palette, tint opacity, backdrop blur radius, outline, shadow and performance controls are retained.
- Preview changes are temporary until Apply; Cancel does not persist the style selection.
- Window backdrop blur remains Android 12+ and hardware/system dependent. Per-card surfaces use lightweight layered drawables rather than per-frame bitmap blur to preserve scrolling performance.
- Design inspiration: Pixel Launcher Enhanced feature concepts (frosted/liquid glass for dock, folders, widgets and icons). No Xposed hooks or PLEnhanced source code are imported; ROG MANAGER remains a native standalone app.

## ROG profile card
- Condenses CPU clusters to `Current/Cap MHz`, shortens Apply status, and keeps dynamic GPU governor disclosure.
- Temperature values continue to use the shared one-decimal temperature formatter.

## Battery dashboard
- Removes integer rounding from the Battery temperature row; it now uses the same selected °C/°F formatter and one-decimal precision as the notification.

## Preserved
- No changes to ROG/Fast Charging backend scripts, module settings, GPU governor, FPS recorder/history storage, or battery session preferences.

## Validation
- Static source assertions pass for style persistence, preview-only edits, compact profile output and one-decimal battery temperature.
- Android Gradle build and on-device rendering/performance checks must be run in Termux; this environment has no Gradle wrapper or Android SDK platform installation.
