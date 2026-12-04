# AUDIT REPORT — ROG MANAGER 8.8.1 Beta-0.4

## Baseline

- Input: `ROGMANAGER-8.8.1-BETA-0.3-AUDITED-SOURCE.zip`
- Baseline SHA-256: `1ccff1d33d72086bb2a33eb51e520e4af8182589a9621390c828973a6db7a5a2`
- ZIP integrity: `unzip -t` passed; one root directory; 432 ZIP entries; 367 baseline files after extraction.
- Baseline is preserved separately from the Beta-0.4 working copy.

Working copy after implementation: 376 files (9 added, 28 modified); baseline directory remains untouched. `CHANGED-FILES-BETA-0.4.md` lists the exact paths.

## P1 findings and disposition

1. **FC uninstall removed the APK even when `shutdown_restore` failed.** Fixed: failed restore is a hard stop; pending marker, HOLD, journals, APK and ownership markers remain; persistent recovery hook is installed. Added daemon restart/mutation gates and explicit post-restore verification.
2. **Legacy package cleanup ran before APK install/verification.** Fixed: new package installation and verification precede cleanup; all failure cases retain legacy package; active legacy process defers cleanup.

## P2 findings and disposition

- Version metadata and migration markers synchronized to Beta-0.4. Historical no-downgrade evidence is summarized in `docs/VERSION-IDENTITY.md`.
- FC integrity manifest regenerated after backend/service changes.
- AIO stage test updated for marker 33 and previous marker 32.
- QS theme shrink: source inspection shows Glass Studio preferences are app-local; no global density/resolution/font-scale/SystemUI overlay mutations found. SystemUI tile dimensions cannot be validated by host static tests; target device test remains required.
- Existing FPS tile remains labeled `FPS OVERLAY`, reads live overlay state, and sends only the overlay toggle action.

## Risk / scope limits

- Physical POCO X3 Pro test has not been run in this host environment.
- Gradle build is blocked here because Gradle and Android SDK platform 36 are absent. Java 21 is present.
- SystemUI QS tile size behavior after theme change needs a before/after device capture on the target ROM.
- Recovery tests use mocked sysfs/backend and PackageManager; they do not replace a real HOLD/reboot/uninstall test with a charger connected.
