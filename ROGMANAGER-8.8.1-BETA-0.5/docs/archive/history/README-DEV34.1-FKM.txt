ROG MANAGER DEV34.1 — FKM Dashboard + Live Monitor source overlay

Files to overlay into the existing Android project:
- app/src/main/java/com/kynos88/rogbattery/MainActivity.kt
- app/src/main/java/com/kynos88/rogbattery/DeviceDashboardReader.kt
- app/src/main/java/com/kynos88/rogbattery/LiveMonitorReader.kt (new)

Changes:
1. Dashboard restyled toward the supplied FKM reference: CPU, GPU, MEMORY, BATTERY, SYSTEM sections; charcoal panels; teal outlined frames and floating section labels.
2. Added sixth main navigation tab: Live Monitor.
3. Live Monitor contains Overview and ten detail pages in FKM order: CPU, CPU Frequency Stats, GPU, RAM, I/O, DDR Bus, ZRAM, Wakelocks, Thermal Zones, Kernel Log.
4. Live Monitor is read-only. It does not write sysfs, alter CPU/GPU tuning, enable tracing, or clear kernel logs.
5. Dashboard and Live Monitor use worker threads for root/procfs/sysfs reads. Live Monitor sampling is only scheduled while its main tab is selected.

Device-specific accuracy notes:
- Wakelocks: this device audit found no readable /sys/kernel/debug/wakeup_sources. The page reports unavailable rather than inventing zero wakelocks. Trace events being present does not create historical wakelock counts.
- CPU time_in_state: raw counters are shown; duration/percentage is not inferred because the unit has not been verified for this kernel.
- DDR/devfreq: devices and counters are shown separately; their different scales are not summed or mislabeled as MHz.
- I/O: physical sda counters are shown without inventing rates from one sample and without summing partitions/device-mapper layers.
- Thermal: invalid, zero, negative/sentinel and out-of-range values are skipped.
- Kernel Log: last 100 dmesg lines, read-only.

Validation performed in the editing environment:
- LiveMonitorReader.kt compiled standalone with kotlinc.
- Embedded Live Monitor and Dashboard shell scripts passed bash -n.
- The full Android app was NOT built: this editing environment has no Android SDK/ANDROID_HOME and no Gradle executable; the supplied source archive also does not include the full local Termux build wrapper/resources. A full Android compile on the existing Termux project remains required.
- No APK was built or installed. No device state was changed.

Apply these files over the existing full project source tree; do not replace the whole project with this overlay.
