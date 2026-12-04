# ROG MANAGER V87 — CPU Telemetry & FPS UI Cleanup

## CPU telemetry
- CPU current frequency now prefers each `cpuN/cpufreq/scaling_cur_freq` node independently.
- `cpuinfo_cur_freq` is used only as a fallback when the scaling current node is unavailable or invalid.
- Policy-level current frequency is used only on kernels without per-core cpufreq nodes.
- Maximum-frequency nodes are never substituted for current frequency.
- LITTLE (0–3), BIG (4–6), PRIME (7) mapping is preserved.

## FPS page
- Removed the MINIMAL/FULL mode selector. FULL telemetry is retained internally because FPS history charts consume CPU/GPU/temperature samples; MINIMAL only suppresses those telemetry fields and is not useful as a user-facing option here.
- Removed CSV export action and its unused export helper.
- Removed Overlay Quick Position menu. Overlay remains draggable by touch; drag position continues to be saved automatically.
- Overlay size and opacity settings remain.

## Compatibility
- Existing FPS recordings and preferences are preserved.
- Existing overlay x/y values remain valid; users can reposition by dragging the bubble.
- No governor, CPU policy, GPU policy, or sysfs tuning writes were added.

## Validation
- Static shell/XML/Kotlin source checks only. Android Gradle build and device runtime tests must be performed in Termux/device environment.
