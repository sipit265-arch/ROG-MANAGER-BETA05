# ROG MANAGER Hotfix10 — Build & Install (Termux)

This source is based on Hotfix09. Hotfix10 implements Phase 1 FPS IPC only; battery and Fast Charging root reads are not yet migrated.

## Build

```sh
cd ~/ROGMANAGER-V89.1-HOTFIX10-TELEMETRY-IPC
chmod +x build-termux.sh
./build-termux.sh
```

The script expects JDK, Gradle, and Android SDK platform 36. Expected output:

`app/build/outputs/apk/debug/app-debug.apk`

The script copies the APK to:

`/sdcard/Download/rog-manager-v89.1-hotfix10-telemetry-ipc.apk`

## Install without clearing app data

```sh
su -c 'cp /sdcard/Download/rog-manager-v89.1-hotfix10-telemetry-ipc.apk /data/local/tmp/rog-manager-v89.1-hotfix10-telemetry-ipc.apk && chmod 644 /data/local/tmp/rog-manager-v89.1-hotfix10-telemetry-ipc.apk && pm install -r /data/local/tmp/rog-manager-v89.1-hotfix10-telemetry-ipc.apk'
```

Do not uninstall the existing app and do not clear its data.

## IPC verification after installation

Start the FPS HUD, then run:

```sh
su -c 'ls -lZ /data/data/com.kynos88.rogbattery/cache/ipc/telemetry.state; head -n 12 /data/data/com.kynos88.rogbattery/cache/ipc/telemetry.state'
```

Expected: file exists, mode `-rw-r--r--`, owner/group numeric UID of the ROG MANAGER app, and fields beginning with `fps_tick=`, `fps_line=`, `fps_pkg=`, `fps_stats_b64=`. If the file is absent or the app cannot read it, stop testing and send the command output; do not remove existing root modules.
