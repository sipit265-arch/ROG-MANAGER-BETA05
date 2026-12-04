# MainActivity.kt refactor plan

Current baseline: `app/src/main/java/com/kynos88/rogbattery/MainActivity.kt` is 246,436 bytes. This source cleanup deliberately does not perform a blind extraction: the project has no Gradle wrapper and no Android build/device verification has been run in this environment. Moving large blocks without compiling can break private member access, initialization order, callbacks, or native tab behavior.

Recommended extraction order, each step gated by a successful Termux debug build and the Battery / Charging / ROG / FPS smoke test:

1. `ui/welcome/WelcomeFlow.kt`: welcome-video setup and first-run gating.
2. `ui/profiles/AppProfilesScreen.kt`: profile list/editor and persistence callbacks.
3. `ui/glassstudio/GlassStudioScreen.kt`: theme and appearance screen.
4. `ui/dashboard/DashboardScreen.kt`: dashboard view construction after its state and data contracts have been made explicit.
5. `ui/components/`: shared stat rows, cards, dialogs, and reusable controls.

Keep root/shell access, lifecycle orchestration, and the four-tab navigation contract out of extracted view files. Do not change UI styling or behavior during this refactor.
