#!/usr/bin/env bash
# The chat translator in both installers (25 Dec 2026; our own DLL since 30 Dec): never ticked by itself, the DLL alone, no addon,
# the shipped file is the pinned one, it knows the command UpsiUI needs, and an old v1.5 is replaced. Pretend game folders.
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
run "$W/a" --only WoWTranslate; grep -q "Chat translator 1: would be installed" "$W/out"; ok $? "its old name still finds it"
! grep -q "addon.*would be installed" "$W/out"; ok $? "the DLL alone, no WoWTranslate addon"
dll="$here/installer/WoWTranslate.dll"; sha=$(sha256sum "$dll" | cut -c1-64)
grep -q "^pin $sha" "$here/install-linux.sh"; ok $? "install-linux.sh pins the shipped DLL"
grep -qi "Sha256 = \"$sha\"" "$here/installer/OctoInstaller.ps1"; ok $? "OctoInstaller.ps1 pins the shipped DLL"
grep -qa configure_custom "$dll"; ok $? "the DLL knows the command that sets our server (v1.5 did not)"
cp "$here/tests/old-WoWTranslate-head.bin" "$W/a/WoWTranslate.dll"
run "$W/a" --only "Chat translator"; grep -q "Chat translator 1: would be updated" "$W/out"; ok $? "an old v1.5 in the game folder is replaced"
bash "$here/install-linux.sh" "$W/b" --only "Chat translator" --yes --no-shortcut </dev/null >"$W/out" 2>&1; cmp -s "$dll" "$W/b/WoWTranslate.dll" && grep -q "WoWTranslate.dll" "$W/b/dlls.txt" && [ ! -f "$W/b/cacert.pem" ]; ok $? "a real install: the DLL and its line, no cacert.pem"
grep -A12 '^pick_start()' "$here/install-linux.sh" | grep -q 'D_OURS\[i\] == 1' && grep -q '^add "Chat translator" .* 0 "" \\$' "$here/install-linux.sh"; ok $? "never ticked by itself"
[ $fails = 0 ] && echo "all good"; exit $fails
