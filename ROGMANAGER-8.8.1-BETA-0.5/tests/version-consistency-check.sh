#!/usr/bin/env bash
# Beta-0.5 version / staging identity consistency. Static checks only.
# Identity (see docs/VERSION-IDENTITY.md): APK 891 "8.8.1 Beta-0.5"; AIO module 460; ROG engine 441;
# AIO STAGE_VERSION 34; standalone payload 29; FC payload 34; fc_policy_version 2.
# No-downgrade floor: Beta-0.3 values were AIO 456, stage marker 32, ROG engine 439, standalone payload 28, FC payload 32.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
A="$ROOT/app/src/main/assets/payload"
K="$ROOT/app/src/main/java/com/kynos88/rogbattery"
pass=0; fail=0
eq() { if [ "$2" = "$3" ]; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1 expected=[$3] got=[$2]"; fail=$((fail+1)); fi; }
gt() { if [ "$2" -gt "$3" ] 2>/dev/null; then echo "PASS $1 ($2 > $3)"; pass=$((pass+1)); else echo "FAIL $1 value=[$2] must be > $3"; fail=$((fail+1)); fi; }
prop() { sed -n "s/^$2=//p" "$1" | head -n 1 | tr -d '\r'; }

APK_CODE=$(sed -n 's/.*versionCode = \([0-9]*\).*/\1/p' "$ROOT/app/build.gradle.kts" | head -n1)
APK_NAME=$(sed -n 's/.*versionName = "\(.*\)".*/\1/p' "$ROOT/app/build.gradle.kts" | head -n1)
eq "APK versionCode" "$APK_CODE" 891
gt "APK versionCode above Beta-0.3" "$APK_CODE" 888
eq "APK versionName" "$APK_NAME" "8.8.1 Beta-0.5"
eq "build-termux.sh expects the same versionCode" "$(sed -n 's/.*\[ "\$CODE" = "\([0-9]*\)" \].*/\1/p' "$ROOT/build-termux.sh")" "$APK_CODE"
eq "build-termux.sh expects the same versionName" "$(sed -n 's/.*\[ "\$NAME" = "\(.*\)" \].*/\1/p' "$ROOT/build-termux.sh")" "$APK_NAME"
eq "packager WANT_CODE" "$(sed -n 's/^WANT_CODE=//p' "$ROOT/scripts/package-aio-hf15-r2.sh")" "$APK_CODE"
eq "packager WANT_NAME" "$(sed -n 's/^WANT_NAME=//p' "$ROOT/scripts/package-aio-hf15-r2.sh" | tr -d '"')" "$APK_NAME"

AIO="$ROOT/aio-hf15-r2-template/module.prop"
eq "AIO module id unchanged"          "$(prop "$AIO" id)" rog_manager_aio
eq "AIO module version = APK version" "$(prop "$AIO" version)" "$APK_NAME"
eq "AIO module versionCode"           "$(prop "$AIO" versionCode)" 460
eq "packager MODULE_CODE = module.prop" "$(sed -n 's/^MODULE_CODE=//p' "$ROOT/scripts/package-aio-hf15-r2.sh")" "$(prop "$AIO" versionCode)"
eq "packager MODULE_VERSION = module.prop" "$(sed -n 's/^MODULE_VERSION=//p' "$ROOT/scripts/package-aio-hf15-r2.sh" | tr -d '"')" "$(prop "$AIO" version)"
gt "AIO versionCode is above Beta-0.3 release (no downgrade)" "$(prop "$AIO" versionCode)" 456

ENG="$A/rog/module.prop"
eq "ROG engine id unchanged"          "$(prop "$ENG" id)" rog_manager_engine
eq "ROG engine version = APK version" "$(prop "$ENG" version)" "$APK_NAME"
eq "ROG engine versionCode"           "$(prop "$ENG" versionCode)" 441
gt "ROG engine versionCode above Beta-0.3" "$(prop "$ENG" versionCode)" 439
eq "no DEV/STAGE development tag in active module.prop" "$(grep -ciE 'DEV[0-9]|STAGE[0-9]|HOTFIX' "$AIO" "$ENG" | awk -F: '{s+=$2} END{print s+0}')" 0

STAGE=$(sed -n 's/^STAGE_VERSION=//p' "$ROOT/aio-hf15-r2-template/service.sh")
eq "AIO STAGE_VERSION" "$STAGE" 34
gt "STAGE_VERSION is above Beta-0.3 marker (32)" "$STAGE" 32

eq "install-root VERSION"                 "$(sed -n 's/^VERSION=//p' "$A/install-root.sh")" 29
gt "install-root payload above Beta-0.3" "$(sed -n 's/^VERSION=//p' "$A/install-root.sh")" 28
eq "Kotlin PAYLOAD_VERSION = install-root" "$(sed -n 's/.*PAYLOAD_VERSION = "\([0-9]*\)".*/\1/p' "$K/RootEngineInstaller.kt")" "$(sed -n 's/^VERSION=//p' "$A/install-root.sh")"
eq "packager checks the same payload version" "$(grep -c '"29"' "$ROOT/scripts/package-aio-hf15-r2.sh")" 3
eq "FC_PAYLOAD_VERSION" "$(sed -n 's/^FC_PAYLOAD_VERSION=//p' "$A/fc/service.sh")" 34
gt "FC payload above Beta-0.3" "$(sed -n 's/^FC_PAYLOAD_VERSION=//p' "$A/fc/service.sh")" 32
gt "FC payload remains above the historical floor (31)" "$(sed -n 's/^FC_PAYLOAD_VERSION=//p' "$A/fc/service.sh")" 31
eq "fc_policy_version schema check still compares against 2" "$(grep -c 'get_conf fc_policy_version 0)" != "2"' "$A/fc/backend.sh")" 1
eq "fc_policy_version still migrates to 2" "$(grep -c 'set_conf fc_policy_version 2' "$A/fc/backend.sh")" 1

eq "FC integrity manifest: backend.sh" "$(sed -n 's/^\([0-9a-f]*\)  backend.sh$/\1/p' "$A/fc/integrity.sha256")" "$(sha256sum "$A/fc/backend.sh" | cut -d' ' -f1)"
eq "FC integrity manifest: service.sh" "$(sed -n 's/^\([0-9a-f]*\)  service.sh$/\1/p' "$A/fc/integrity.sha256")" "$(sha256sum "$A/fc/service.sh" | cut -d' ' -f1)"

eq "README release string"        "$(sed -n 's/^\*\*Release:\*\* `\(.*\)`.*/\1/p' "$ROOT/README.md")" "$APK_NAME"
eq "README APK versionCode"       "$(sed -n 's/^\*\*APK versionCode:\*\* `\([0-9]*\)`.*/\1/p' "$ROOT/README.md")" "$APK_CODE"
eq "README AIO module versionCode" "$(sed -n 's/^\*\*AIO module versionCode:\*\* `\([0-9]*\)`.*/\1/p' "$ROOT/README.md")" "$(prop "$AIO" versionCode)"
eq "README-BUILD-AND-RELEASE AIO versionCode" "$(sed -n 's/^\*\*AIO module versionCode:\*\* `\([0-9]*\)`.*/\1/p' "$ROOT/README-BUILD-AND-RELEASE.md")" "$(prop "$AIO" versionCode)"

# legacy migration compatibility that must survive the cleanup
eq "legacy package com.kynos88.rogbattery cleanup retained" "$(grep -c 'LEGACY_PKG=com.kynos88.rogbattery' "$ROOT/aio-hf15-r2-template/service.sh")" 1
eq "legacy service.d hook retirement retained (AIO)" "$(grep -c 'SERVICE_D_HOOK_RETIRED' "$ROOT/aio-hf15-r2-template/service.sh")" 1
eq "legacy service.d hook retirement retained (standalone)" "$(grep -c 'service.d/rogbattery.sh' "$A/install-root.sh" | awk '{print ($1>0)?"retained":"missing"}')" retained
eq "Kotlin namespace unchanged"   "$(sed -n 's/.*namespace = "\(.*\)".*/\1/p' "$ROOT/app/build.gradle.kts")" com.kynos88.rogbattery
eq "applicationId unchanged"      "$(sed -n 's/.*applicationId = "\(.*\)".*/\1/p' "$ROOT/app/build.gradle.kts")" com.kynos88.rog

echo "VERSION CONSISTENCY: PASS=$pass FAIL=$fail"
[ "$fail" -eq 0 ]
