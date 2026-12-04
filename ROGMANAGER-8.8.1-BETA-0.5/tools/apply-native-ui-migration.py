#!/usr/bin/env python3
from pathlib import Path
import re, shutil, sys

root = Path.cwd()
main = root / 'app/src/main/java/com/kynos88/rogbattery/MainActivity.kt'
manifest = root / 'app/src/main/AndroidManifest.xml'
gradle = root / 'app/build.gradle.kts'
if not main.is_file() or not manifest.is_file() or not gradle.is_file():
    raise SystemExit('ERROR: jalankan dari root source ROGMANAGER-039-WORKING')
s = main.read_text()

# Add FrameLayout import for the native bottom-navigation host.
if 'import android.widget.FrameLayout' not in s:
    s = s.replace('import android.widget.LinearLayout\n', 'import android.widget.LinearLayout\nimport android.widget.FrameLayout\n', 1)

# Add a single-flight guard for the root payload installer.
if 'private val rootInstallBusy = AtomicBoolean(false)' not in s:
    anchor = '    private val rootBusy = AtomicBoolean(false)\n'
    if anchor not in s: raise SystemExit('ERROR: rootBusy anchor tidak ditemukan')
    s = s.replace(anchor, anchor + '    private val rootInstallBusy = AtomicBoolean(false)\n', 1)

# Replace the old one-page ScrollView host while preserving all battery-engine code.
pattern = re.compile(r'''        val scroll = ScrollView\(this\)\.apply \{ setBackgroundColor\(0xFF10140F\.toInt\(\)\) \}\n        content = LinearLayout\(this\)\.apply \{\n            orientation = LinearLayout\.VERTICAL\n            setPadding\(dp\(18\), dp\(22\), dp\(18\), dp\(28\)\)\n        \}\n        scroll\.addView\(content\)\n        setContentView\(scroll\)\n        buildUi\(\)''')
replacement = '''        content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(18), dp(18), dp(18), dp(24))
        }
        buildUi()'''
if pattern.search(s):
    s = pattern.sub(replacement, s, count=1)
elif 'private fun buildUi()' not in s or 'setContentView(scroll)' in s:
    raise SystemExit('ERROR: blok layout onCreate tidak cocok; source tidak diubah lebih lanjut')

# Ensure root payload is staged after UI initialization; do not disable legacy modules.
if 'startRootInstall(showToast = false)' not in s:
    oncreate = re.search(r'(override fun onCreate\(savedInstanceState: Bundle\?\) \{.*?\n        renderBattery\(\))', s, re.S)
    if not oncreate:
        raise SystemExit('ERROR: akhir onCreate tidak ditemukan')
    block = oncreate.group(1)
    s = s[:oncreate.start(1)] + block + '\n        startRootInstall(showToast = false)' + s[oncreate.end(1):]

# Replace the UI builder only. Other methods (including the patched async sensor reader) remain untouched.
a = s.find('    private fun buildUi() {')
b = s.find('    private fun showOptions() {', a)
if a < 0 or b < 0: raise SystemExit('ERROR: batas buildUi/showOptions tidak ditemukan')
method = (Path(__file__).parent / 'MainActivity.buildUi.kt.txt').read_text()
s = s[:a] + method + s[b:]

# Add installer method once.
if 'private fun startRootInstall(showToast: Boolean)' not in s:
    anchor = '    private fun refreshRootSnapshot(showProgress: Boolean) {\n'
    method = '''    private fun startRootInstall(showToast: Boolean) {
        if (!rootInstallBusy.compareAndSet(false, true)) return
        rootStatus.text = "Menyiapkan Root Engine mandiri… modul lama tetap dipertahankan selama tahap validasi."
        if (showToast) toast("Menyiapkan Root Engine…")
        Thread {
            val result = RootEngineInstaller(this).installIfNeeded()
            runOnUiThread {
                rootInstallBusy.set(false)
                rootStatus.text = if (result.success) {
                    "Root payload v0.4 siap · modul lama belum dinonaktifkan · boot cutover ditunda sampai pengujian."
                } else {
                    "Root Engine belum terpasang: ${result.output.take(220)}"
                }
                if (showToast) toast(if (result.success) "Root Engine berhasil disiapkan" else "Persiapan Root Engine gagal")
                if (result.success) refreshRootSnapshot(true)
            }
        }.start()
    }

'''
    if anchor not in s: raise SystemExit('ERROR: refreshRootSnapshot anchor tidak ditemukan')
    s = s.replace(anchor, method + anchor, 1)

main.write_text(s)

# Manifest: remove the old WebView activity and use the requested app label.
m = manifest.read_text()
m = re.sub(r'\s*<activity\s+android:name="\.OriginalWebUiActivity".*?/>\s*', '\n', m, flags=re.S)
m = m.replace('android:label="འօց_Ҡ"', 'android:label="ROG MANAGER"')
manifest.write_text(m)

# Remove the old module WebUI adapter/pages completely; native Kotlin screens are now the UI.
for rel in [
    'app/src/main/java/com/kynos88/rogbattery/OriginalWebUiActivity.kt',
    'app/src/main/java/com/kynos88/rogbattery/WebUiKsuBridge.kt',
]:
    p = root / rel
    if p.exists(): p.unlink()
webui = root / 'app/src/main/assets/webui'
if webui.exists(): shutil.rmtree(webui)
payload_webroot = root / 'app/src/main/assets/payload/rog/webroot'
if payload_webroot.exists(): shutil.rmtree(payload_webroot)

# Install the app-owned runtime and reversible root backup/rollback scripts.
patch = Path(__file__).parent.parent
for rel in [
    'app/src/main/java/com/kynos88/rogbattery/RootEngineInstaller.kt',
    'app/src/main/assets/payload/install-root.sh',
    'app/src/main/assets/payload/boot-service.sh',
    'app/src/main/assets/payload/rollback-root.sh',
    'app/src/main/assets/payload/rog/module.prop',
    'app/src/main/assets/payload/rog/service.sh',
    'app/src/main/assets/payload/rog/gamed.sh',
    'app/src/main/assets/payload/rog/backend.sh',
    'app/src/main/assets/payload/rog/mode.sh',
    'app/src/main/assets/payload/rog/spoof.sh',
    'app/src/main/assets/payload/rog/customize.sh',
    'app/src/main/assets/payload/rog/tuning.sh',
    'app/src/main/assets/payload/rog/config/README.txt',
    'app/src/main/assets/payload/fc/backend.sh',
]:
    src = patch / rel
    dst = root / rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)

# Bump versionCode so this native UI/root-installer build updates the previous 0.3.9-dev APK.
g = gradle.read_text()
g = re.sub(r'versionCode\s*=\s*12', 'versionCode = 13', g, count=1)
g = re.sub(r'versionName\s*=\s*"0\.3\.9-dev"', 'versionName = "0.3.9-dev2"', g, count=1)
gradle.write_text(g)

# Remove stale backup source copies so no old WebUI code remains in the project tree.
for p in (root / 'app/src/main/java/com/kynos88/rogbattery').glob('MainActivity.kt.bak-*'):
    p.unlink()

print('NATIVE_UI_MIGRATION_APPLIED')
print('UI: native Kotlin + 4-tab bottom navigation')
print('Legacy module WebUI: removed from APK source')
print('Root payload: v4 staged with backup + rollback; legacy modules remain enabled')
print('Version: 0.3.9-dev2 / versionCode 13')
