# HF6 / AIO r4 source changes

- Fix banner height override to 132dp and move header bitmap into drawable-nodpi.
- Separate measured telemetry, Fast Charging requested current, and percentage Charge Limit labels.
- Make Fast Charging ON/OFF and requested-current presets immediate actions.
- Make Charge Limit OFF immediate while ON/threshold changes remain APPLY-based.
- Refresh FC/Charge Limit form values from backend snapshots instead of treating UI cache as source of truth.
- Align backend requested current range to 1A–6A.
- Correct charger-state detection to use the tick's ST_RAW value.
- Use CE (`battery_charging_enabled=0`) as the only new Charge Limit HOLD method; disable `is` fallback.
- Extend CE verification to an 8-second window and require two consecutive low-current samples.
- Preserve owned HOLD through ambiguous Not charging and daemon reapply.
- Require three confirmed unplug ticks before releasing Charge Limit HOLD.
- Validate numeric threshold configuration.
- Avoid repeated non-root GPU devfreq reads and extend Debug Report runtime details.
- Synchronize APK payload assets and AIO payload, FC payload version 31.

See `TEST-REPORT-HF6-R4.md` for test outcomes and release blockers.
