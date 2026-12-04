# HOTFIX 14 — FC Journal Parsing & Ownership Verification

Basis: ROGMANAGER V89.1 HOTFIX13 APP PROFILE DAEMON source.

## Root cause
On the target POCO Android 16 `/system/bin/sh`, parameter expansions such as `${value#*|}` and `${value%%|*}` did not split pipe-delimited records as the backend expected. Device trace showed `QCE=3500000|6000000` and `QEE=0|1` surviving the attempted prefix removal. This made journal value comparisons fail.

## Changes
- Added `field_get()` using `cut -d'|'` for deterministic pipe-delimited field extraction.
- Replaced pipe-pattern parameter expansions in FC backend journal/spec parsing, including `own_take`, `cap_node_verified`, `thermal_verify`, `cap_apply`, and `applied`.
- QCOM `applied` ownership now requires a valid current-limit journal whose target matches the live `restrict_cur`, plus enabled `restrict_chg` and a matching enable journal. The paired backend is not claimed from an unrelated single journal.
- Removed the false-positive fallback that reported `cur_state=APPLIED` merely because live QCOM values happened to equal the configured target. Such values are classified as `PREEXISTING` unless ownership is verified.
- Preserved safety boundaries: no writes to `constant_charge_current`, USB ICL nodes, or thermal protection controls.
- Added QCOM ownership and pre-existing-state regression assertions.

## Validation
- `sh -n` on patched `backend.sh`: PASS.
- `tests/fc/run-fc-logic-tests.sh`: PASS 29 / FAIL 0.
- `tests/fc/run-legacy-v1.52-mass-node-tests.sh`: NOT A VALID PASS for this branch. It expects legacy multi-node/thermal behavior that this backend intentionally retires, and it was launched without its required mock setup (`mock.sh`), so it emitted failures and timed out. Do not use this legacy suite as a gate for this hotfix.
- No APK build performed.
- No device writes, daemon changes, installation, or AIO cutover performed.

## Deployment caution
This is a source-only patch package. Do not install the source ZIP as a KernelSU module. Do not run `install-root.sh` or replace the active AIO payload yet. First build an APK from this source and perform a controlled read-only verification; deployment requires a separate explicit handover plan.
