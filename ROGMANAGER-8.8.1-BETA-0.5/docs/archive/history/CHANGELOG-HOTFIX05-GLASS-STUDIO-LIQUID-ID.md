# HOTFIX05 — GLASS STUDIO Liquid Glass

Basis: `ROGMANAGER-V87-HOTFIX04-APP-PROFILES-RESTORE-TOAST.zip` (SHA-256 verified before patching).

## Changes
- Added System Wallpaper / Custom Image backdrop selection in GLASS STUDIO.
- Added Android `ACTION_GET_CONTENT` image selection (`image/*`) without broad storage permissions.
- Selected images are decoded and center-cropped to the device display resolution on a worker thread, saved internally as `filesDir/glass_custom_wallpaper.jpg`, and referenced by SharedPreferences (`backdrop_mode`, `backdrop_custom_path`).
- Added Reset to return to the system wallpaper and delete the internal custom image.
- System wallpaper is exposed with `FLAG_SHOW_WALLPAPER`; `WallpaperManager.peekDrawable()` is snapshotted for the shader, with an abstract gradient fallback if the ROM does not expose a drawable.
- Added `LiquidGlassDrawable` with Android 13+ `RuntimeShader` AGSL, screen-space card offsets, refraction, RGB dispersion, depth/rim highlight, tint and vibrancy.
- Wired liquid shader backgrounds through the shared glass card/selected surface factories, including dashboard cards, bottom navigation surfaces and button surfaces.
- Added LIVE PREVIEW with wallpaper backdrop and two glass samples.
- Replaced the Liquid Glass controls with six sliders and per-row reset controls. Defaults: Blur 0 dp, Tint 10%, Refraction 100%, Depth 100%, Dispersion 100%, Vibrancy 0%.
- Added `Clear (Wallpaper)` as the first palette.
- Kept ordinary translucent glass fallback for Performance mode and Android versions below API 33. Existing Performance mode default remains ON to preserve HOTFIX04 behavior; turn it off to activate live AGSL rendering.

## Rendering note
The backdrop sampled by `BitmapShader` is pre-blurred off the UI thread using a separable box-blur pass so the shader samples a blurred source while preserving its refraction edges. `RenderEffect.createBlurEffect` is applied separately to the LIVE PREVIEW wallpaper layer on API 31+; it is not used to read pixels back from the main window because that output is not directly available as a `BitmapShader` input.

## Validation status
- Static Glass Studio audit: see `tests/glass/run-glass-studio-audit.sh`.
- Kotlin parser pass: no parser/syntax diagnostics were emitted by the local Kotlin compiler when checking the changed files; Android symbol resolution could not be completed because this workspace has no Android SDK `android.jar`.
- Full Gradle APK build and device runtime test: **not run** in this workspace (Gradle and Android SDK platform 36 are unavailable here).
- No APK installation or device modification was performed.
