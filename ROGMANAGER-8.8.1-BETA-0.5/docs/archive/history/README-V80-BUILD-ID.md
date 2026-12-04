# ROG MANAGER V80 — Build on Termux

1. Extract this source archive into a new folder under `$HOME/ROGMANAGER-V80`.
2. Open Termux and enter the project directory:

```bash
cd ~/ROGMANAGER-V80/ROGMANAGER-V79-FPS-RECORDER-HISTORY-SOURCE
bash build-termux.sh
```

The script builds `app/build/outputs/apk/debug/app-debug.apk` and copies it to:
`/sdcard/Download/rog-manager-v80-battery-telemetry-glass-studio.apk`.

This archive does not install the APK or modify the phone. Keep the V79 project and APK as a rollback copy. The package name is unchanged and the version code is 80.
