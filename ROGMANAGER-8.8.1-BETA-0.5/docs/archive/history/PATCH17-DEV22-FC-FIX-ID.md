# ROG MANAGER DEV22 — Fast Charging Patch17 backend correction

## Scope
Only Fast Charging backend, FC status display, payload version, and FC regression tests are changed. Native UI layout and all non-FC features remain unchanged.

## Implementation
- FCC control now follows Patch17's adaptive strategy: prefer the complete QCOM pair `qcom-battery/restrict_cur` + `restrict_chg`; otherwise use exactly one verified battery/main `constant_charge_current_max` fallback.
- QCOM restriction vote is `restrict_chg=1`, consistent with the Patch17 integration report and the pre-legacy backup implementation.
- USB ICL nodes and mass legacy node writes are not used for FCC.
- No sysfs `chmod` and no SELinux policy changes.
- QCOM current and enable vote use separate ownership journals. The vote is released first, then the original current value is restored.
- Existing owned target values remain APPLIED when Smart FC changes the requested target; PREEXISTING values are reported without claiming ROG ownership.
- Restore retains journals for missing/invalid nodes, pending writes, and failed writes. Values changed by another actor are not overwritten.
- `charge off`, Smart FC off, reset, and boot reapply report restore/apply failures instead of returning false success.
- UI reports the selected backend separately from the requested limit and readback.
- Original Charge Limit/HOLD coordinator and hard thermal safety logic are preserved.

## Validation in sandbox
- Shell syntax: backend, service, installer, rollback, boot service.
- Patch17 adaptive FCC fake-sysfs regression: 27/27 PASS (QCOM, 6A target, Smart FC, fallback, PREEXISTING, exact restore, external-change preservation, restore failure/journal retention).
- Existing legacy FC suite: timed out at S4 during unplug/replug timing; it is not counted as passing.

## Not verified
- No physical POCO X3 Pro test was possible in this environment.
- No Android APK build was performed; Android SDK/Gradle toolchain is not available here.
- 6000 mA is a requested FCC ceiling, not a promise of 6 A actual input/charge current. USB-PD negotiation, charger/cable capability, kernel policy, and thermal controls still determine actual current.
- SELinux policy was not modified.
