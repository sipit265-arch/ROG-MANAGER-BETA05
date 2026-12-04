# ROG MANAGER DEV39 UI4 — Source Bundle

This is the complete project source for DEV39 UI4 FKM Integrated Home.

## Build on the Android device (Termux)

1. Extract this archive to a writable Termux directory.
2. Ensure JDK, Gradle, Android SDK platform 36, and Android build tools are installed.
3. Run:

```bash
bash build-termux.sh
```

The script runs `:app:assembleDebug` and copies the resulting debug APK to `/sdcard/Download/rog-manager-dev39.apk` when that directory exists.

## Version

- `versionCode`: 57
- `versionName`: `0.3.9-dev39-ui4-fkm-integrated-home`
- Package: `com.kynos88.rogbattery`

## Notes

- This is a source bundle, not a prebuilt APK or installable KernelSU module ZIP.
- No device install, module replacement, root write, or reboot was performed while preparing this source.
- See `CHANGELOG-DEV39-UI4-FKM-INTEGRATED-HOME.md` for implementation and validation details.
