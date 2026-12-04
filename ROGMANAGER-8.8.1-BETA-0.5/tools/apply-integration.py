#!/usr/bin/env python3
from pathlib import Path
import shutil

root = Path.cwd()
main = root / "app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"
manifest = root / "app/src/main/AndroidManifest.xml"
source_root = Path(__file__).resolve().parents[1] / "app/src/main"

if not main.exists() or not manifest.exists():
    raise SystemExit("ERROR: Struktur proyek tidak lengkap.")

if not (source_root / "assets/webui/fc/index.html").exists():
    raise SystemExit("ERROR: Aset WebUI FC tidak ditemukan.")

if not (source_root / "assets/webui/rog/index.html").exists():
    raise SystemExit("ERROR: Aset WebUI ROG tidak ditemukan.")

# Patch MainActivity secara idempotent.
s = main.read_text(encoding="utf-8")
fc_anchor = 'content.addView(section("FAST CHARGING"))'
rog_anchor = 'content.addView(section("ROG KERNEL"))'

if "OriginalWebUiActivity" not in s:
    if s.count(fc_anchor) != 1 or s.count(rog_anchor) != 1:
        raise SystemExit("ERROR: Anchor MainActivity tidak cocok. File tidak diubah.")

    s = s.replace(
        fc_anchor,
        fc_anchor + '''
        content.addView(actionButton("Buka WebUI Asli Fast Charging") {
            startActivity(android.content.Intent(this, OriginalWebUiActivity::class.java).putExtra("page", "fc"))
        })''',
        1
    )

    s = s.replace(
        rog_anchor,
        rog_anchor + '''
        content.addView(actionButton("Buka WebUI Asli ROG_K") {
            startActivity(android.content.Intent(this, OriginalWebUiActivity::class.java).putExtra("page", "rog"))
        })''',
        1
    )
    main.write_text(s, encoding="utf-8")
    print("OK: Tombol WebUI ditambahkan.")
else:
    print("INFO: Referensi Activity sudah ada; tombol tidak ditambahkan ulang.")

# Salin Kotlin hanya jika sumber dan tujuan berbeda.
for rel in (
    "java/com/kynos88/rogbattery/WebUiKsuBridge.kt",
    "java/com/kynos88/rogbattery/OriginalWebUiActivity.kt",
):
    src = (source_root / rel).resolve()
    dst = (root / "app/src/main" / rel).resolve()
    if not src.is_file():
        raise SystemExit(f"ERROR: File sumber tidak ditemukan: {rel}")
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src != dst:
        shutil.copy2(src, dst)
    print("OK:", rel)

# Aset sudah disalin oleh installer. Jangan hapus folder tujuan.
assets_src = (source_root / "assets/webui").resolve()
assets_dst = (root / "app/src/main/assets/webui").resolve()

if assets_src != assets_dst:
    if not assets_src.is_dir():
        raise SystemExit("ERROR: Folder aset sumber tidak ditemukan.")
    shutil.copytree(assets_src, assets_dst, dirs_exist_ok=True)

# Tambahkan Activity ke Manifest jika belum ada.
m = manifest.read_text(encoding="utf-8")

if "OriginalWebUiActivity" not in m:
    marker = "</application>"
    if m.count(marker) != 1:
        raise SystemExit("ERROR: Struktur Manifest tidak cocok.")

    activity = '''        <activity
            android:name=".OriginalWebUiActivity"
            android:exported="false"
            android:configChanges="keyboard|keyboardHidden|orientation|screenSize" />
'''
    m = m.replace(marker, activity + "    " + marker, 1)
    manifest.write_text(m, encoding="utf-8")
    print("OK: Manifest diperbarui.")
else:
    print("INFO: Activity sudah tercantum di Manifest.")

print("SELESAI: Patch integrasi selesai.")
