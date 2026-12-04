# Audit status — ROG MANAGER 8.8.1 Beta-0.5

## Applied in this source patch
- APK identity: `com.kynos88.rog`, versionName `8.8.1 Beta-0.5`, versionCode `891`.
- AIO identity: `rog_manager_aio`, version `8.8.1 Beta-0.5`, versionCode `460`; embedded APK marker expects `891`.
- ROG engine versionCode `441`; FC payload version `34`.
- Dedicated `reset_fastcharge` backend action and UI button `RESET / ROM DEFAULT`; disables only `cur_on` and restores the ROG-owned FCC journal. It does not change Charge Limit config/reasons, capacity or session history.
- Toast Helper installer preserves existing data-app/update copies. A narrow post-fs-data hook attempts restorecon/chcon to `system_file` only for the bundled helper source and mounted path; device PM scan/AVC verification remains required.
- FPS compact-bubble drag now expands on ACTION_UP; keeps position and resets 3-second idle timer.
- Welcome slide 1 uses the uploaded animated GIF plus the exact Qog_K artwork from the source archive; slide 2 retains the static banner. Both use FIT_CENTER and requested text.

## Validation performed in this environment
- Version consistency: 40/40 PASS.
- Fastcharging OFF/default policy: 5/5 PASS.
- FC backend logic: 44/44 PASS.
- ROG supervisor: 32/32 PASS.
- CPU/GPU tuning suite: 64/64 PASS.
- Fastcharging reset isolation: 8/8 PASS.
- FPS auto-overlay contract: 13/13 PASS; telemetry IPC contract: 17/17 PASS; standalone TimeStats parser Kotlin test: PASS.
- Welcome media integration: 8/8 PASS; Welcome slideshow audit: 10/10 PASS.
- AIO staging simulation: 36/36 PASS including the Toast Helper early hook.
- QS overlay: 14/14 PASS; QS theme static contract PASS.
- Shell syntax: all payload shell files, Toast installer, post-fs-data hook, AIO service, and Bash packager passed syntax checks.

## Not completed / not claimed as tested
- No Gradle executable or Android SDK platform is available in this build environment, so Android/Kotlin compilation and APK build were not performed. Standalone FPS parser test passes with kotlinc.
- No new AIO ZIP was generated because it must embed the newly built Beta-0.5 APK.
- No signing-certificate continuity check was possible.
- Toast Helper system_server PackageManager scan and SELinux label must be verified on the POCO X3 Pro.
- Fastcharging ON/OFF/RESET must be validated against actual vayu sysfs nodes; this patch deliberately does not import Ultimate v14 commands that disable thermal services, JEITA, or modify thermal thresholds/cooling controls.
- Thermal safety remains kernel/ROM-owned. No thermal protection is loosened by this patch.
- CPU frequency behavior under load/idle, QS theme dimensions after changing theme, and FPS behavior inside games need physical-device tests.
- Welcome GIF + Qog_K artwork composition is now integrated in source; visual rendering still needs POCO device verification.

This archive is a source patch only. Do not flash/install it as a KernelSU module.

## Rilis berpasangan
- Ditambahkan `scripts/release-beta05-termux.sh` untuk build APK 891, cek identitas APK, cek byte-per-byte seluruh payload APK terhadap source, cek kesinambungan sertifikat penandatangan dengan APK di AIO Beta-0.4, lalu menghasilkan ZIP AIO 460 dan SHA-256.
- Skrip sudah lolos `bash -n`; belum dijalankan end-to-end di lingkungan ini karena Gradle dan Android SDK 36 tidak tersedia.
- Tidak ada APK 891 atau ZIP AIO 460 yang diklaim sudah dibangun atau siap dipasang.
