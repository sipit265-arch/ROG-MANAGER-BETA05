# Build / Handoff

This archive is a modified **source project**, not an installable APK or KernelSU ZIP.

Build on the Android/Termux environment that has Gradle and Android SDK 36:

```bash
bash build-termux.sh
```

Expected app identity remains:
- `com.kynos88.rogbattery`
- `0.3.9-dev33-rev5-cards` / versionCode `48`
- minSdk 26 / targetSdk 36

Before producing the final AIO ZIP:
1. Supply/restore the verified Device Faker v1.7.0 AArch64 `arm64-v8a.so` and verify its SHA-256, ELF class/machine, dependencies, and Zygisk exports.
2. Build and inspect the APK.
3. Replace only the APK and intended FIX32 ROG payload files inside a copy of the FIX32 AIO ZIP. Preserve all unrelated FIX32 files and vendor payloads.
4. Run the on-device regression checklist.

`migration-backup-initial/` contains the original versions of files modified in this pass for source-level rollback.
