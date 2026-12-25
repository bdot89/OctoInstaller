#!/usr/bin/env bash
# install-linux.sh's chat translator (25 Dec 2026): never ticked by itself; with UpsiUI the DLL goes in alone, without it the
# WoWTranslate addon comes too. Pretend game folders, --check only: nothing is downloaded into a real game.
#   bash tests/translator.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
W=$(mktemp -d "${TMPDIR:-/tmp}/octotrans.XXXXXX"); trap 'rm -rf "$W"' EXIT
fails=0; ok() { if [ "$1" = 0 ]; then echo "ok    $2"; else echo "FAIL  $2"; fails=$((fails + 1)); tail -n 12 "$W/out" | sed 's/^/      | /'; fi; }
export XDG_CONFIG_HOME="$W/cfg" OCTO_DESKTOP="$W/desk" OCTO_APPS="$W/apps"
for g in a b; do mkdir -p "$W/$g/Interface/AddOns" "$W/$g/Data"; echo x >"$W/$g/WoW.exe"; printf 'nampower.dll\r\n' >"$W/$g/dlls.txt"; done
mkdir -p "$W/a/Interface/AddOns/UpsiUI/ondemand/UpsiUI_Translate"
echo "## Author: Bdot89" >"$W/a/Interface/AddOns/UpsiUI/ondemand/UpsiUI_Translate/UpsiUI_Translate.toc"
echo x >"$W/a/Interface/AddOns/UpsiUI/UpsiUI.toc"
run() { bash "$here/install-linux.sh" "$@" --check --yes --no-shortcut </dev/null >"$W/out" 2>&1; }
run "$W/a" --only WoWTranslate; grep -q "Chat translator v1.5: would be installed" "$W/out"; ok $? "its old name still finds it"
! grep -q "addon.*would be installed" "$W/out"; ok $? "with UpsiUI: the DLL alone, no WoWTranslate addon"
run "$W/b" --only "Chat translator"; grep -q "WoWTranslate addon.*would be installed" "$W/out"; ok $? "without UpsiUI: its own addon comes too"
grep -A12 '^pick_start()' "$here/install-linux.sh" | grep -q 'D_OURS\[i\] == 1' && grep -q '^add "Chat translator" .* 0 "" \\$' "$here/install-linux.sh"; ok $? "never ticked by itself"
[ $fails = 0 ] && echo "all good"; exit $fails
