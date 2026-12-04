#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INSTALL="$ROOT/app/src/main/assets/payload/rog/toast_install.sh"
HOOK="$ROOT/aio-hf15-r2-template/post-fs-data.sh"
PACK="$ROOT/scripts/package-aio-hf15-r2.sh"
PASS=0; FAIL=0
ok(){ if [ "$1" = true ]; then echo "PASS $2"; PASS=$((PASS+1)); else echo "FAIL $2"; FAIL=$((FAIL+1)); fi; }
ok "$( ! grep -Eq 'pm[[:space:]]+uninstall' "$INSTALL" && echo true || echo false )" "Toast installer never uninstalls a data-app copy"
ok "$( grep -q 'Existing data-app/update copy detected; preserving it' "$INSTALL" && echo true || echo false )" "existing data-app/update copy is preserved"
ok "$( grep -q 'system_file' "$HOOK" && grep -q 'restorecon' "$HOOK" && grep -q 'chcon' "$HOOK" && echo true || echo false )" "scoped SELinux label attempt is present"
ok "$( grep -q 'system/app/ROGToastHelper' "$HOOK" && grep -q 'ROGToastHelper.apk' "$HOOK" && echo true || echo false )" "hook targets only Toast Helper directory and APK"
ok "$( ! grep -Eq 'chcon .* /system/app([[:space:]]|$)' "$HOOK" && echo true || echo false )" "no global /system/app relabel"
ok "$( grep -q 'post-fs-data.sh' "$PACK" && grep -q 'post-fs-data.sh' "$ROOT/aio-hf15-r2-template/stage-test.sh" && echo true || echo false )" "AIO packager and staging test include the early hook"
sh -n "$INSTALL" && sh -n "$HOOK" && ok true "Toast installer and post-fs-data syntax" || ok false "Toast installer and post-fs-data syntax"
echo "RESULT PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ]
