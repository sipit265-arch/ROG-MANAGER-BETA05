# ROG MANAGER 0.3.9-dev37-fkm-behavior (versionCode 53)

Basis: FKM 7.0.48 JADX audit (AUDIT-FKM-7.0.48-JADX-v2.md, decompiled resources). FKM code is not copied.

## Dashboard
- CPU card -> CPU page (read-only): per-core frequency, load, governor, min/max, grouped by cluster. Opens only if CPU data was read.
- GPU card -> GPU page (read-only): usage, current/max freq, governor. Opens only if GPU data was read; otherwise a message is shown.
- Back on a Dashboard sub-page returns to the Dashboard overview.
- Battery card: "BATTERY MONITOR" button opens the existing Battery Monitor history view; "OPTIONS" opens the options dialog.
- Dashboard refresh 1 s (was 5 s).

## FAB (dev36, unchanged here)
- "LIVE MONITOR" FAB on the Dashboard tab only; opens Live Monitor CPU page; Back returns to the Dashboard scroll position.

## Live Monitor (FKM order)
- 11 pages: PerfMon, CPU, CPU Frequency Stats, GPU, RAM, ZRAM, DDR Bus, I/O, Wakelocks, Thermal Zones, Kernel log. No Processes.
- Conditional pages (hidden when the device lacks the node):
  - CPU Frequency Stats: policy0 stats/time_in_state readable.
  - GPU: /sys/class/kgsl/kgsl-3d0 exists.
  - ZRAM: /dev/block/zram0 exists, initstate = 1, and /proc/swaps lists zram (FKM ZramFragment condition).
  - DDR Bus: at least one known devfreq node exists.
  - Wakelocks: /sys/kernel/debug/wakeup_sources readable.
  - Thermal Zones and Kernel log: hidden when the section is empty.
  - PerfMon and CPU are always listed.
- PerfMon: read-only status from ROG preferences (overlay permission, size, opacity, position). Nothing is changed.
- Pages are rebuilt only when the set of visible pages changes; otherwise only text values are updated.
- Refresh 1 s (was 2 s).

## Not identical to FKM (stated, not hidden)
- Live Monitor pages are text panels. FKM uses MonitorView graphs and stat tiles per page; these are not reproduced.
- Per-category intervals (FKM: 250 ms to 5 s) are not reproduced. ROG reads all pages in one root script every 1 s.
- CPU and GPU pages are read-only. FKM's CPU and GPU pages write governor and frequency values; those writes are not implemented.
- Kernel Settings structure (FKM's conditional I/O, Memory, Vibration, Sound, LEDs, Scheduler, Misc, Custom tabs) is unchanged.
- Remaining time on the Battery card is not shown (no validated source).

## Files
- New: app/.../LiveMonitorPages.kt (page model, parser, visibility rules), tests/livemonitor/LiveMonitorPagesTest.kt.
- Changed: LiveMonitorReader.kt (conditional root sections), MainActivity.kt (Live Monitor, Dashboard sub-pages, FAB routing, back, refresh, Battery buttons), app/build.gradle.kts (versionName).

## Tests run in the build environment
- LiveMonitorPagesTest (kotlinc 2.0.21): parser, visibility, page order, notes.
- Root script: `sh -n` syntax check on the extracted script.
- Full Android build was not run here (no Android SDK in this environment); run build-termux.sh.
