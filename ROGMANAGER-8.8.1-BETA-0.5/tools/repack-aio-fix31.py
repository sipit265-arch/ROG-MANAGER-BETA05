#!/usr/bin/env python3
"""Replace only the APK and version metadata in the supplied AIO FIX30 ZIP."""
from pathlib import Path
import os
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BASE = Path('/sdcard/Download/ROGMANAGER-AIO-KSU-0.4.0-aio4.1-DEV36-FIX30.zip')
APK = ROOT / 'app' / 'build' / 'outputs' / 'apk' / 'debug' / 'app-debug.apk'
OUT = Path('/sdcard/Download/ROGMANAGER-AIO-KSU-0.4.0-aio4.1-DEV36-FIX31-ROGTOOLKIT-CARDS.zip')

if not BASE.is_file():
    sys.exit(f'FIX30 ZIP tidak ditemukan: {BASE}')
if not APK.is_file() or APK.stat().st_size < 100_000:
    sys.exit(f'APK hasil build tidak ditemukan / ukurannya tidak wajar: {APK}')

replacements = {
    'rog-manager.apk': APK.read_bytes(),
    'rog-manager.versionCode': b'47\n',
}

with zipfile.ZipFile(BASE, 'r') as zin:
    bad = zin.testzip()
    if bad:
        sys.exit(f'ZIP FIX30 rusak pada entry: {bad}')
    names = set(zin.namelist())
    required = {'rog-manager.apk', 'rog-manager.versionCode', 'module.prop', 'customize.sh', 'README-ID.txt'}
    missing = required - names
    if missing:
        sys.exit('FIX30 tidak memiliki entry wajib: ' + ', '.join(sorted(missing)))

    module = zin.read('module.prop').decode('utf-8')
    module = module.replace('0.4.0-aio4.1-DEV36-FIX30', '0.4.0-aio4.1-DEV36-FIX31-ROGTOOLKIT-CARDS')
    module = module.replace('versionCode=434', 'versionCode=435')
    replacements['module.prop'] = module.encode('utf-8')

    installer = zin.read('customize.sh').decode('utf-8')
    installer = installer.replace('0.4.0-aio4.1-DEV36-FIX30', '0.4.0-aio4.1-DEV36-FIX31-ROGTOOLKIT-CARDS')
    installer = installer.replace("printf '%s\\n' 434 >", "printf '%s\\n' 435 >")
    replacements['customize.sh'] = installer.encode('utf-8')

    readme = zin.read('README-ID.txt').decode('utf-8')
    readme = readme.replace('0.4.0-aio4.1-DEV36-FIX30', '0.4.0-aio4.1-DEV36-FIX31-ROGTOOLKIT-CARDS')
    readme = readme.replace('ROGMANAGER-AIO-KSU-0.4.0-aio4.1-DEV36-FIX30.zip', OUT.name)
    replacements['README-ID.txt'] = readme.encode('utf-8')

    tmp = OUT.with_suffix('.zip.tmp')
    with zipfile.ZipFile(tmp, 'w') as zout:
        zout.comment = zin.comment
        for info in zin.infolist():
            data = replacements.pop(info.filename, None)
            if data is None:
                data = zin.read(info.filename)
            zout.writestr(info, data)
        if replacements:
            sys.exit('Entry pengganti tidak ditemukan: ' + ', '.join(replacements))

os.replace(tmp, OUT)
with zipfile.ZipFile(OUT, 'r') as z:
    bad = z.testzip()
    if bad:
        OUT.unlink(missing_ok=True)
        sys.exit(f'ZIP hasil gagal validasi pada: {bad}')
    print('ZIP AIO berhasil dibuat dan lolos CRC.')
    print(f'APK size: {len(z.read("rog-manager.apk")):,} bytes')
    print(f'Module version: {z.read("module.prop").decode().splitlines()[2]}')
    print(f'Android APK versionCode target: {z.read("rog-manager.versionCode").decode().strip()}')
print(f'OUTPUT: {OUT}')
