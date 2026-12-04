# ROG MANAGER 8.8.1 Beta HF4 — Welcome video fix

- Replaced the fixed-height, padded AlertDialog VideoView with an immersive full-screen Dialog and TextureView.
- Added center-crop transform to fill the display without distorting the 16:9 source video.
- Kept a single MediaPlayer instance and retained playback position when TextureView surface is recreated; surface reattachment resumes at the prior position instead of creating a new player from 0.
- Kept Skip and Continue controls as overlays that do not resize the video surface.
- Added keep-screen-on while the welcome intro is visible.

Version: 8.8.1 Beta HF4 (versionCode 884).

Validation note: source-level checks only. Device playback and Android Gradle compilation still need to be run in the project's Termux build environment.
