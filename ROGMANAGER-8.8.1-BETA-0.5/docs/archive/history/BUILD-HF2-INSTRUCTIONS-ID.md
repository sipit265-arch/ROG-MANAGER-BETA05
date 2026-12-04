# Build ROG MANAGER 8.8.1 Beta HF2 (Termux)

1. Extract this source archive in Termux storage, then enter the project root (`ROGMANAGER-8.8-BETA`).
2. Ensure JDK 21, Gradle, and Android SDK platform 36 are installed in Termux.
3. Run:

   ```bash
   chmod +x build-termux.sh
   ./build-termux.sh
   ```

4. The script validates APK `versionCode=882` and `versionName=8.8.1 Beta HF2`, verifies the APK signature when `apksigner` is available, and copies the APK to:

   `/sdcard/Download/rog-manager-8.8.1-beta-hf2.apk`

This source archive builds the Android APK only. It does not generate a new KernelSU module ZIP. To deploy as an AIO module update, the built APK must be inserted into the current Build05 HF1 module package with a separately reviewed module version/staging update. Do not use the older `aio-hotfix14-template` as a Build05 replacement; it predates Build05 and has different module/staging metadata.
