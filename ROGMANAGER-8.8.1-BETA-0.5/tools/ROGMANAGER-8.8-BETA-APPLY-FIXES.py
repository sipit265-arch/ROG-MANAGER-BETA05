#!/usr/bin/env python3
"""Apply audited source-only fixes to ROG MANAGER 8.8 Beta.

Usage: python3 ROGMANAGER-8.8-BETA-APPLY-FIXES.py /path/to/ROGMANAGER-8.8-BETA
The script refuses partial/ambiguous matches and writes no source until all
required anchors have been validated.
"""
from pathlib import Path
import sys

ROOT = Path(sys.argv[1]).expanduser().resolve() if len(sys.argv) > 1 else Path.cwd()
MAIN = ROOT / "app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"
MANIFEST = ROOT / "app/src/main/AndroidManifest.xml"

for path in (MAIN, MANIFEST):
    if not path.is_file():
        raise SystemExit(f"Missing required source file: {path}")

src = MAIN.read_text(encoding="utf-8")
manifest = MANIFEST.read_text(encoding="utf-8")
changes = []

def replace_once(text: str, old: str, new: str, label: str) -> str:
    count = text.count(old)
    if count != 1:
        raise SystemExit(f"Expected exactly one match for {label}, found {count}; aborted without writing")
    changes.append(label)
    return text.replace(old, new, 1)

# 1. Formatter: remove self-recursion and cover all three modes deterministically.
old_fn = '''    private fun formatModeActiveStatus(rawText: String, selectedModeLabel: String? = null): String {
        val cleaned = rawText.trim()
        val isTarget = cleaned.contains(formatModeActiveStatus("Enabling Battery mode"), ignoreCase = true) ||
            cleaned.contains(formatModeActiveStatus("OK| battery|"), ignoreCase = true) ||
            cleaned.contains(formatModeActiveStatus("OK|battery|"), ignoreCase = true)
        if (!isTarget) return rawText
        val modePart = when {
            !selectedModeLabel.isNullOrBlank() -> selectedModeLabel.trim()
            cleaned.contains("adaptive_preset", ignoreCase = true) -> "Adaptive Preset"
            cleaned.contains("battery", ignoreCase = true) -> "Battery"
            else -> cleaned.substringAfterLast("|").substringAfterLast("mode", "").trim().ifEmpty { "Active" }
        }
        return "✅ Mode ${modePart}acktive"
    }
'''
new_fn = '''    private fun formatModeActiveStatus(rawText: String, selectedModeLabel: String? = null): String {
        val cleaned = rawText.trim()
        val isTarget = (cleaned.contains("Enabling", ignoreCase = true) && cleaned.contains("mode", ignoreCase = true)) ||
            Regex("OK\\\\|\\\\s*(battery|balance|gaming)\\\\|", RegexOption.IGNORE_CASE).containsMatchIn(cleaned) ||
            cleaned.contains("mode active", ignoreCase = true) ||
            cleaned.contains("mode enabled", ignoreCase = true)
        if (!isTarget) return rawText
        val modePart = when {
            !selectedModeLabel.isNullOrBlank() -> selectedModeLabel.trim()
            cleaned.contains("adaptive_preset", ignoreCase = true) -> "Adaptive Preset"
            cleaned.contains("battery", ignoreCase = true) -> "Battery"
            cleaned.contains("balance", ignoreCase = true) -> "Balance"
            cleaned.contains("gaming", ignoreCase = true) -> "Gaming"
            else -> "Active"
        }
        return "✅ Mode ${modePart}acktive"
    }
'''
src = replace_once(src, old_fn, new_fn, "formatModeActiveStatus recursion")

old_modes = '''        modes.addView(modeButton("battery", "BATTERY", "Low power") { runBridge(listOf("rog_set", "battery"), formatModeActiveStatus(formatModeActiveStatus("Enabling Battery mode"))) }, LinearLayout.LayoutParams(0, -2, 1f))
        modes.addView(modeButton("balance", "BALANCE", "Daily use") { runBridge(listOf("rog_set", "balance"), "Enabling Balance mode") }, LinearLayout.LayoutParams(0, -2, 1f).apply { leftMargin = dp(7); rightMargin = dp(7) })
        modes.addView(modeButton("gaming", "GAMING", "Max response") { runBridge(listOf("rog_set", "gaming"), "Enabling Gaming mode") }, LinearLayout.LayoutParams(0, -2, 1f))
'''
new_modes = '''        modes.addView(modeButton("battery", "BATTERY", "Low power") { runBridge(listOf("rog_set", "battery"), formatModeActiveStatus("Enabling Battery mode", "Battery")) }, LinearLayout.LayoutParams(0, -2, 1f))
        modes.addView(modeButton("balance", "BALANCE", "Daily use") { runBridge(listOf("rog_set", "balance"), formatModeActiveStatus("Enabling Balance mode", "Balance")) }, LinearLayout.LayoutParams(0, -2, 1f).apply { leftMargin = dp(7); rightMargin = dp(7) })
        modes.addView(modeButton("gaming", "GAMING", "Max response") { runBridge(listOf("rog_set", "gaming"), formatModeActiveStatus("Enabling Gaming mode", "Gaming")) }, LinearLayout.LayoutParams(0, -2, 1f))
'''
src = replace_once(src, old_modes, new_modes, "mode button callbacks")

# 2. Header sizing/location: HOME only, full-width card.
src = replace_once(src, '''            setPadding(dp(12), dp(34), dp(12), dp(10))
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply {
                leftMargin = dp(12)
                rightMargin = dp(12)
                bottomMargin = dp(6)
            }
''', '''            setPadding(dp(12), dp(12), dp(12), dp(10))
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply {
                bottomMargin = dp(12)
            }
''', "header card dimensions")
src = replace_once(src, '''        singleHeaderCard.addView(themeCenterRow)
        root.addView(singleHeaderCard)

        val pageHost = FrameLayout(this)
''', '''        singleHeaderCard.addView(themeCenterRow)

        val pageHost = FrameLayout(this)
''', "remove root-level header")
src = replace_once(src, '''        val scrolls = pages.map { page ->
''', '''        pages[0].addView(singleHeaderCard, 0, LinearLayout.LayoutParams(-1, -2))
        val scrolls = pages.map { page ->
''', "add header to HOME only")
src = replace_once(src, '''        setContentView(root)
        // Back from any Home detail returns to the merged Home overview.
''', '''        setContentView(root)
        // Keep content below the status bar on Android 16 and older releases.
        root.setOnApplyWindowInsetsListener { view, insets ->
            val statusBarHeight = if (android.os.Build.VERSION.SDK_INT >= 30) {
                insets.getInsets(android.view.WindowInsets.Type.statusBars()).top
            } else {
                val resourceId = resources.getIdentifier("status_bar_height", "dimen", "android")
                if (resourceId != 0) resources.getDimensionPixelSize(resourceId) else dp(24)
            }
            view.setPadding(dp(14), statusBarHeight + dp(8), dp(14), dp(8))
            insets
        }
        root.requestApplyInsets()
        // Back from any Home detail returns to the merged Home overview.
''', "status bar insets")

# 3. Remove empty residual cards (they have no children and no addView afterwards).
src = replace_once(src, '''        val gpuNoteCard = glassCard(content, 16)
''', "", "remove empty ROG GPU card")
src = replace_once(src, '''        val info = glassCard(content, 14)
''', "", "remove empty FPS info card")

# 4. Root manager launcher and background su request/check.
anchor = '''    private fun showFirstLaunchSetupIfNeeded() {
'''
helper = '''    private fun openInstalledRootManager(): Boolean {
        val candidates = listOf(
            "me.weishu.kernelsu",
            "me.weishu.kernelsu.next",
            "com.rifsxd.ksunext",
            "com.sukisu.ultra",
            "me.bmax.apatch",
            "com.topjohnwu.magisk"
        )
        for (packageNameCandidate in candidates) {
            try {
                val launchIntent = packageManager.getLaunchIntentForPackage(packageNameCandidate) ?: continue
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(launchIntent)
                return true
            } catch (_: Exception) {
                // Try the next supported manager package.
            }
        }
        return false
    }

'''
src = replace_once(src, anchor, helper + anchor, "root manager launch helper")
old_click = '''            .setPositiveButton("Grant root & continue") { _, _ ->
                Thread {
                    var granted = false
                    var detected = "Unknown"
                    try {
                        val rootOutput = File(cacheDir, "initial-root-check.txt")
                        val process = ProcessBuilder("su", "-c", "id -u; if [ -d /data/adb/ksu ] || command -v ksud >/dev/null 2>&1; then echo KERNELSU; elif [ -d /data/adb/magisk ] || command -v magisk >/dev/null 2>&1; then echo MAGISK; elif [ -d /data/adb/ap ]; then echo APATCH; else echo SU_COMPATIBLE; fi")
                            .redirectErrorStream(true).redirectOutput(rootOutput).start()
                        val finished = process.waitFor(30, TimeUnit.SECONDS)
                        if (!finished) process.destroyForcibly()
                        val output = rootOutput.takeIf { it.isFile }?.readText()?.trim().orEmpty()
                        granted = finished && process.exitValue() == 0 && output.lineSequence().firstOrNull()?.trim() == "0"
                        detected = output.lineSequence().lastOrNull()?.trim() ?: "Unknown"
                    } catch (_: Exception) { }
                    prefs.edit().putBoolean("complete", true).putBoolean("root_granted", granted).putString("root_manager", detected).apply()
                    runOnUiThread {
                        toast(if (granted) "Root access verified · $detected" else "Root not granted · limited mode")
                        requestNotificationPermissionIfNeeded()
                        if (granted) {
                            refreshHeaderVersions()
                            refreshRootSnapshot(false)
                        }
                    }
                }.start()
            }
'''
new_click = '''            .setPositiveButton("Grant root & continue") { _, _ ->
                Thread {
                    var granted = false
                    var detected = "Unknown"
                    val rootProcess = try {
                        ProcessBuilder(findRootBinaryPath(), "-c",
                            "id -u; if [ -d /data/adb/ksu ] || command -v ksud >/dev/null 2>&1; then echo KERNELSU; elif [ -d /data/adb/magisk ] || command -v magisk >/dev/null 2>&1; then echo MAGISK; elif [ -d /data/adb/ap ]; then echo APATCH; else echo SU_COMPATIBLE; fi")
                            .redirectErrorStream(true).start()
                    } catch (_: Exception) { null }
                    runOnUiThread {
                        if (!openInstalledRootManager()) {
                            toast(if (rootProcess == null) "su unavailable and no supported Root Manager app was found" else "Root request started, but no supported Root Manager app was found")
                        } else {
                            toast("Opened Root Manager · approve the ROG MANAGER request")
                        }
                    }
                    if (rootProcess != null) {
                        try {
                            val finished = rootProcess.waitFor(30, TimeUnit.SECONDS)
                            if (!finished) rootProcess.destroyForcibly()
                            val output = try { rootProcess.inputStream.bufferedReader().use { it.readText() }.trim() } catch (_: Exception) { "" }
                            granted = finished && rootProcess.exitValue() == 0 && output.lineSequence().firstOrNull()?.trim() == "0"
                            detected = output.lineSequence().lastOrNull()?.trim()?.takeIf { it.isNotBlank() } ?: "Unknown"
                        } catch (_: Exception) {
                            detected = "SU_CHECK_FAILED"
                        }
                    } else {
                        detected = "SU_UNAVAILABLE"
                    }
                    prefs.edit().putBoolean("complete", true).putBoolean("root_granted", granted).putString("root_manager", detected).apply()
                    runOnUiThread {
                        toast(if (granted) "Root access verified · $detected" else "Root not granted · limited mode")
                        requestNotificationPermissionIfNeeded()
                        if (granted) {
                            refreshHeaderVersions()
                            refreshRootSnapshot(false)
                        }
                    }
                }.start()
            }
'''

src = replace_once(src, old_click, new_click, "initial setup grant root action")

# Manifest: explicitly expose known root-manager packages to package visibility.
if 'android:name="me.weishu.kernelsu"' not in manifest:
    query_anchor = '''    <queries>\n        <intent>\n'''
    query_block = '''    <queries>
        <package android:name="me.weishu.kernelsu" />
        <package android:name="me.weishu.kernelsu.next" />
        <package android:name="com.rifsxd.ksunext" />
        <package android:name="com.sukisu.ultra" />
        <package android:name="me.bmax.apatch" />
        <package android:name="com.topjohnwu.magisk" />
        <intent>
'''
    manifest = replace_once(manifest, query_anchor, query_block, "root manager package visibility")

# Exact requested description: normalize every source module.prop, including templates.
expected_desc = "R.O.G {Republik Of Gosong🔥☠️ } Monitor battery • 3 performance modes • customize per-app profiles & spoofing Device • control charging • record FPS — all in one app."
prop_updates = []
for prop in ROOT.rglob("module.prop"):
    # Skip generated Gradle intermediates; only source/template payloads are authoritative.
    if "/build/" in prop.as_posix():
        continue
    old_text = prop.read_text(encoding="utf-8")
    lines = old_text.splitlines()
    changed = False
    for i, line in enumerate(lines):
        if line.startswith("description="):
            wanted = "description=" + expected_desc
            if line != wanted:
                lines[i] = wanted
                changed = True
    if changed:
        prop_updates.append((prop, "\n".join(lines) + ("\n" if old_text.endswith("\n") else "")))

# Commit only after every source anchor was validated.
MAIN.write_text(src, encoding="utf-8")
MANIFEST.write_text(manifest, encoding="utf-8")
for path, text in prop_updates:
    path.write_text(text, encoding="utf-8")

print("PATCH_APPLIED_OK")
for item in changes:
    print("UPDATED:", item)
for path, _ in prop_updates:
    print("UPDATED_PROP:", path.relative_to(ROOT))
print("NOTE: No APK build, AIO packaging, install, uninstall, or reboot was run.")
