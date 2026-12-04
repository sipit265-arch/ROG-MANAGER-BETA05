# ROG MANAGER 8.8.1 Beta-0.5 — source integration in progress

- APK: `com.kynos88.rog`, versionCode `891`, versionName `8.8.1 Beta-0.5`.
- AIO: `rog_manager_aio`, versionCode `460`, version `8.8.1 Beta-0.5`.
- Internal ROG engine versionCode: `441`; FC daemon payload version: `34`.
- Fastcharging: reviewed safe subset of The Next Ultimatum v14 integrated with ownership journaling; dedicated RESET / ROM DEFAULT releases only ROG-owned FCC controls and preserves Charge Limit/statistics. Thermal protections and AICL remain ROM/kernel-owned.
- Toast Helper: preserves existing data-app copies; adds a scoped post-fs-data restorecon/chcon attempt for the bundled system-app directory/APK. PackageManager/AVC still requires device verification.
- FPS: compact bubble expands on tap/drag, preserves position and auto-collapses after three idle seconds.
- Welcome: uploaded GIF + exact Qog_K infinity-chip/digital-mask artwork; no ASUS ROG eye logo. New Beta-0.5 preference key ensures the updated slideshow is shown once after updating.
- CPU: avoids reporting a policy ceiling as a measured current clock when no hardware current telemetry is available.

This is a source integration, not a tested APK/AIO release. Android build, signer continuity, exact APK/AIO pairing, and POCO X3 Pro runtime tests remain required.
