# Changelog — ROG MANAGER 8.8.1 Beta-0.1

This is the paired APK + KernelSU AIO release label. Both packages must display exactly `8.8.1 Beta-0.1`.

## Included changes (carried forward from the HF6 / AIO r4 source baseline)

### Fast Charging
- Fast Charging ON/OFF now dispatches immediately; no separate APPLY action.
- Requested Current presets are 1A–6A and changes apply immediately while Fast Charging is enabled.
- Charge Limit OFF is immediate; enabling or changing thresholds remains an APPLY operation.
- Dashboard separates measured current, requested current, and Charge Limit percentage.

### Charge Limit / HOLD
- New HOLD operations use only `battery_charging_enabled=0` (`ce`); no `input_suspend` (`is`) fallback for new holds.
- HOLD verification window is 8 seconds with two consecutive low-current samples required.
- Failed verification rolls back ownership and logs failure.
- Owned HOLD survives ambiguous `Not charging` state and is reapplied after daemon initialization/restart.
- Unplug release requires three confirmed Discharging ticks with USB/DC external power absent.

### UI and diagnostics
- Header banner fixed at 132dp; header bitmap uses `drawable-nodpi`.
- GPU live polling avoids repeated non-root devfreq reads.
- Debug Report includes daemon identity, payload version, configuration, ownership journals, last tick, and recent AIO/ROG/FC service and backend logs.
- AIO supervisor, FC daemon, and FC backend primary logs are bounded (rotate after 2,000 lines, retain newest 800) and attempt `/data/local/tmp/` fallback when primary append fails.
- Log collection reports missing/unreadable log files explicitly and does not silently claim unavailable log data was collected.

### Release consistency and documentation
- Unified APK and AIO display version to `8.8.1 Beta-0.1`.
- Independent Android APK and KernelSU module version codes are retained; they must increase monotonically within each platform.
- README, changelog, build metadata, AIO manifest, and audit report use the same release label.
- Future code fixes must be recorded in this changelog and reflected in both APK and AIO documentation in the same update.

## Validation status

- Previous HF6/AIO r4 source baseline: 118 static/mock checks passed (see test report for breakdown).
- Beta-0.1 version/README/log-report changes require the regression checks to be rerun.
- APK build and physical device verification remain separate release gates.
- Companion AIO archive remains NOT INSTALLABLE while its embedded APK is still HF5.
