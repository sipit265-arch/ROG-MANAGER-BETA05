ROG MANAGER DEV7 — REDESAIN UI MENYELURUH

DEV7 dibuat dari source ROG MANAGER DEV4, bukan dari DEV5.
Fokus perubahan adalah tata letak dan pengalaman setiap halaman:
- HOME: dashboard baterai, tile metrik dua kolom, sesi, Root Engine.
- CHARGING: control center Fast Charging berbasis kartu fitur.
- ROG: pemilih mode Battery / Balance / Gaming dan toolkit.
- FPS: panel recorder khusus.

Identitas build:
Package: com.kynos88.rogbattery
Version code: 17
Version name: 0.3.9-dev7
Compile SDK / Target SDK: 36

Backend, root bridge, BatteryMonitorService, BatterySessionEngine,
BatterySensorReader, ChargeSpeedClassifier, dan payload DEV4 dipertahankan.
Tidak ada perubahan sysfs, SELinux, daemon, atau node charging.

Build di Termux:
cd ~/ROGMANAGER-039-DEV7
bash ./build-termux.sh

APK output:
app/build/outputs/apk/debug/app-debug.apk
Salinan otomatis:
/sdcard/Download/rog-manager-dev7.apk

Status: source package. Build Gradle dan pengujian perangkat tetap wajib
sebelum instalasi. DEV4 jangan ditimpa atau dihapus.
