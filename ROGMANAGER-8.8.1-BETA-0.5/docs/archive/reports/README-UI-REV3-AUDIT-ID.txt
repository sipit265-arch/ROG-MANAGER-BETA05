ROG MANAGER — UI REV3 AUDIT / NO BUILD

Basis: uploaded ROGMANAGER-039-DEV32-SOURCE-UI-REV2-NO-BUILD.zip
Status: source-only changes. Gradle/APK build intentionally NOT run.

Changes in this revision:
1. Battery Monitor Options: replaced checkbox rows with compact Switch controls inside cards; retained existing preference keys and save/apply behavior; made options content scrollable; localized labels, threshold dialogs, reset confirmation and explanatory note.
2. FPS overlay: drag gesture is now attached only to FPS/readout text, not the entire overlay container. This fixes a functional conflict in REV2 where the parent touch listener consumed touch events before the STOP button could receive clicks. Drag position is clamped to display bounds and persisted on release. FPS service UI/notification labels now follow the selected ID/EN language.
3. App Profiles / Device Faker: localized picker titles, mode choices, settings and common confirmation actions; existing backend command names and argument order are unchanged. Existing app-card/icon picker remains.
4. Home / Charging / ROG / Root Engine / FPS: localized major navigation, headings, root diagnostics, action labels and status copy where present in the native activity.
5. Root Engine diagnostics remain on the existing worker thread and existing installer/snapshot mechanisms. No new daemon, root command path, sysfs write or backend was added.

Audit notes / limitations:
- Language switching is persisted in SharedPreferences and recreates the Activity. This revision improves coverage substantially but does not claim every dynamic backend string, sensor metric label, or all Fast Charging sub-dialog text is fully localized. Backend-provided values are intentionally not translated.
- FPS uses SurfaceFlinger TimeStats as before. Actual FPS accuracy depends on device/vendor dumpsys output and must be verified on-device. No runtime measurement claim is made here.
- Root Engine runtime health cannot be verified from static source inspection; only code paths and worker-thread use were reviewed.
- No Android SDK/Gradle build, APK signing, install, or device test was performed.
