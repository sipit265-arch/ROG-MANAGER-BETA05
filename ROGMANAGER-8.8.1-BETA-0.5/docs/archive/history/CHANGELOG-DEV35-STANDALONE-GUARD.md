# ROG MANAGER dev35 — standalone installer guard, payload canonical, runtime staging

Baseline: `ROGMANAGER-CURRENT-SOURCE.zip` (sha256 in `../backup/SHA256-BASELINE.txt`).
Status: SOURCE + SHELL + UNIT TESTS ONLY. APK NOT BUILT (no Android SDK/aapt2/d8 and no
network to Google Maven/dl.google.com in this environment). Nothing was installed on a device.

## Versions
| Item | Before | After |
|---|---|---|
| app versionCode | 50 | **53** |
| app versionName | 0.3.9-dev34.1-dashboard-en | 0.3.9-dev35-standalone-guard |
| RootEngineInstaller PAYLOAD_VERSION | "21" | **"23"** |
| install-root.sh VERSION | 22 | **23** |
| FC payload (`FC_PAYLOAD_VERSION`, fc/service.sh) | — | **23** |
| AIO STAGE_VERSION (service.sh) | — | **23** |
| AIO module.prop | 436 / DEV36-FIX32 | 437 / DEV35-STAGE23 |
| ROG payload module.prop | 415 / DEV27-FIX11 | 437 / DEV35-STAGE23 |

## Changes
1. `RootOwnership.kt` (new, pure Kotlin): tri-state AIO ownership OWNED / ABSENT / UNKNOWN.
   Only exactly one line `NO_MODULE` with exit 0 yields ABSENT. Timeout, non-zero exit,
   empty, extra lines (e.g. su warnings) or unknown text yield UNKNOWN.
2. `RootEngineInstaller.kt`: fail-closed. OWNED and UNKNOWN return before any copy or `su`
   install. Previously `moduleOwnsRuntime()` returned false on any error (fail-open).
   PAYLOAD_VERSION now matches installer output (was "21" vs "22", so success never matched).
3. `MainActivity.kt`: removed `startRootInstall(showToast = false)` from `onCreate`.
   Opening the app no longer runs the installer. PREPARE/REPAIR button still runs it and is
   guarded by the same check.
4. `install-root.sh`: refuses (exit 40, `BLOCKED|aio_module_present_refusing_standalone_install`)
   when `/data/adb/modules/rog_manager_aio` or `/data/adb/rogbattery/.aio-module-version` exists.
5. `fc/service.sh`: identity variables reset before each `read`; log lines carry pid and payload
   version; startup fails visibly (`START_FAILED: command not found: X PATH=...`) if a required
   command is unreachable. No PATH shim was added: the live FC process PATH includes /system/bin
   (see audit correction below).
6. `rog/backend.sh`, `rog/gamed.sh`, `rog/spoof.sh`: canonical = CURRENT (candidate B). Reasons in
   `../aio/PAYLOAD-DECISION.md`.
7. `fc/integrity.sha256`: regenerated from final `backend.sh` and `service.sh`.
8. AIO `service.sh`: new runtime staging (see `../aio/README-ID.txt`). Staging was missing before:
   the module shipped `payload/` but never copied it to `/data/adb/rogbattery`.

## Not done (explicit)
- APK build, APK SHA-256, and byte-identical APK inside AIO: BLOCKED (no toolchain/network).
  The bundled `rog-manager.apk` is still v48 (`rog-manager.versionCode` = 48). Do not release
  this AIO tree with that APK, because a fresh install would put v48 on the device.
- Tahap 6 (Dashboard navigation, Kernel Settings read-only, Live Monitor pages) not integrated:
  it needs a compile/test cycle that this environment cannot run.
- Thermal/Smooth Thermals activity: not verified. No thermal or charging policy was changed.
- Device verification: none. No sysfs/procfs write, no install, no module change.

## Tests (run in this environment)
| Test | Result |
|---|---|
| `tests/installer/RootOwnershipTest.kt` (kotlinc 2.0.21 from Gradle lib) | 11/11 PASS |
| `tests/installer/install-root-guard-test.sh` | 6/6 PASS |
| `aio/tests/stage-test.sh` (fresh, idempotent, config preserved, backup, missing payload fail-closed, hook retired) | 16/16 PASS |
| FC single instance: second start exits 0; SIGTERM removes lock and pid file | PASS |
| `sh -n` all payload and AIO shell scripts | PASS |
| `tests/fc/run-patch17-smoke.sh` | FAILS at `sh backend.sh smart on` (exit 2) on baseline AND new: test expects Smart FC, which backend now reports as `ERR|Smart Fast Charging telah dihapus (UNSUPPORTED)`. Stale test, not a regression. |
| `tests/fc/run-legacy-v1.52-mass-node-tests.sh` | baseline PASS=30 FAIL=56; new tree: see `../legacy-new.log` |

Found and fixed during testing: staging failed on fresh installs because `rog/` and `fc/` did not
exist before the first copy (fixed with `mkdir -p`); backup directory name collided inside one
second (fixed with an incremental suffix).

## Audit corrections
- F2 (FC lock "stale"): WRONG. `daemon.lock/owner` = `4375 3938` is PID 4375 plus its process
  starttime (field 22 of /proc/PID/stat), not a PID parent. PID 4375 is alive, so the lock is valid.
- F2 (`/system/bin/rm: No such file`): historic. The current runtime FC process has PATH with
  /system/bin, and `rm`/`tr` exist under /proc/4375/root. The log lines predate the running daemon.
- `backend.sh[1084]: no closing quote`: historic. Current `backend.sh` has 419 lines and passes `sh -n`.

## Tahap 6 — Dashboard navigation and read-only Kernel Settings (source only, not yet built)
- Dashboard CPU card: opens Live Monitor CPU page (ROG MANAGER has no CpuManager screen).
- Dashboard GPU card: opens Live Monitor GPU page (no SoC Tunables screen exists, so no link to it).
- Dashboard MEMORY card: opens Kernel Settings (new, read-only, inside the Dashboard tab, back link "‹ DASHBOARD").
- Dashboard BATTERY and SYSTEM cards: no navigation (no destination exists).
- Kernel Settings sections: I/O SCHEDULER, MEMORY / VM, CPU GOVERNOR, SOUND CONTROL, KERNEL.
  Read via `su -c` in a worker, refreshed every 3 s while visible. Reads only cat, ls, basename, uname.
  SOUND CONTROL shows "Not exposed by this kernel" when /sys/kernel/sound_control is absent.
- Live Monitor: unchanged (10 pages). An 11th "Performance Monitor" page is NOT added: no data source on this device.
- New files: KernelSettingsReader.kt (pure Kotlin, unit-tested: tests/installer/KernelParseTest.kt).
- Changed: MainActivity.kt (dashboard overview wrapper, card click handlers, kernel detail view, refresh loop branch).
- NOT verified: MainActivity.kt has not been compiled (no Android SDK in the authoring environment).
  The first build on Termux is the compile check. Nothing has been tested on a device.
- Fix: the whole Dashboard card (title tab and body) is the touch target via addFkmSection(onClick); earlier only the body panel was clickable.
  Cards show a ripple on press.
