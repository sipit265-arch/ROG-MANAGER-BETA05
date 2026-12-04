#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAIN="$ROOT/app/src/main/java/com/kynos88/rogbattery/MainActivity.kt"
BUILD="$ROOT/app/build.gradle.kts"
README="$ROOT/README.md"
CHANGELOG="$ROOT/docs/archive/history/CHANGELOG-BETA-0.2.md"
check() { if eval "$2"; then printf 'PASS: %s\n' "$1"; else printf 'FAIL: %s\n' "$1"; exit 1; fi; }
check 'APK display version is Beta-0.4' "grep -Fq 'versionName = \"8.8.1 Beta-0.4\"' '$BUILD'"
check 'README defines paired APK/AIO release identity' "grep -Fq 'APK and KernelSU AIO module are one paired release' '$README'"
check 'README defines log destinations' "grep -Fq '/data/adb/rogbattery/fc/fastcharge.log' '$README'"
check 'Changelog records fixes' "grep -Fq '8 seconds' '$CHANGELOG'"
check 'Debug report collects AIO log' "grep -Fq 'aio-service.log' '$MAIN'"
check 'Debug report collects FC service log' "grep -Fq 'fc-service.log' '$MAIN'"
check 'Debug report collects FC daemon and backend logs' "grep -Fq 'daemon.log' '$MAIN' && grep -Fq 'fastcharge.log' '$MAIN'"
check 'Missing logs are visible in report' "grep -Fq '[MISSING OR NOT READABLE]' '$MAIN'"
