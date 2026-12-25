#!/usr/bin/env bash
# install-linux.sh and UpsiUI's languages (25 Dec 2026): the real script on a pretend game folder, no downloads (curl refuses).
#   bash tests/languages.sh          needs UpsiUI beside this folder; Linux, Mac or WSL
set -u
here=$(cd "$(dirname "$0")/.." && pwd); upsi="$here/../UpsiUI"
W=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/octolang.XXXXXX")" && pwd -P); trap 'rm -rf "$W"' EXIT
fails=0
ok() { if [ "$1" = 0 ]; then echo "ok    $2"; else echo "FAIL  $2"; fails=$((fails + 1)); [ -f "$W/out" ] && sed 's/^/      | /' "$W/out"; fi; }
cp -R "$here/install-linux.sh" "$here/installer" "$W/"
mkdir "$W/bin"; printf '#!/bin/sh\nexit 22\n' >"$W/bin/curl"; printf '#!/bin/sh\nexit 0\n' >"$W/bin/wine"; chmod +x "$W/bin"/*
export PATH="$W/bin:$PATH" HOME="$W/home" XDG_CONFIG_HOME="$W/home/.config" OCTO_APPS="$W/apps" OCTO_DESKTOP="$W/desk"
G="$W/My Games/OctoWoW"; A="$G/Interface/AddOns"; U="$A/UpsiUI"
mkdir -p "$G/Data" "$A" "$HOME"; echo x >"$G/WoW.exe"; echo x >"$G/VanillaFixes.exe"; echo x >"$G/VfPatcher.dll"
run() { bash "$W/install-linux.sh" "$@" "$G" >"$W/out" 2>&1 </dev/null; grep -nE 'unbound|syntax error|not found:|No such file|Permission' "$W/out"; return 0; }
links() { find "$A" -maxdepth 1 -type l | wc -l | tr -d ' '; }

run --only DucielPerf; [ "$(links)" = 0 ] && ! grep -q "languages" "$W/out"; ok $? "no UpsiUI: nothing said, nothing made"
mkdir -p "$U/tools"; echo x >"$U/UpsiUI.toc"
run --only DucielPerf; [ "$(links)" = 0 ] && ! grep -q "languages" "$W/out"; ok $? "an older UpsiUI without the script: the same"
cp "$upsi/tools/link-ondemand.sh" "$U/tools/"; cp -R "$upsi/ondemand" "$U/"
want=$(find "$U/ondemand" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
run --check --only DucielPerf; [ "$(links)" = 0 ] && grep -q "would be added to the game ($want)" "$W/out"; ok $? "check: says it, changes nothing"
run --only DucielPerf; [ "$(links)" = "$want" ] && grep -q "are in ($want)" "$W/out"; ok $? "all $want are linked"
[ -f "$A/UpsiUI_ruRU/UpsiUI_ruRU.toc" ] && [ -f "$A/UpsiUI_Translate/translate.lua" ]; ok $? "the game finds their files"
run --only DucielPerf; grep -q "are in place" "$W/out"; ok $? "second run: nothing to do"
p="$G/Play OctoWoW.sh"; grep -q link-ondemand "$p" && bash -n "$p"; ok $? "Play OctoWoW.sh looks after them too"
rm "$A/UpsiUI_deDE"; bash "$p"; [ -L "$A/UpsiUI_deDE" ]; ok $? "a missing one comes back when the game starts"
grep -v link-ondemand "$p" >"$W/p"; echo "# mine" >>"$W/p"; cat "$W/p" >"$p"
run --only DucielPerf; [ "$(grep -c link-ondemand "$p")" = 1 ] && grep -q "# mine" "$p" && [ "$(grep -n link-ondemand "$p" | cut -d: -f1)" -lt "$(grep -n '^exec wine' "$p" | cut -d: -f1)" ]; ok $? "a Play OctoWoW.sh from before gets the line, the rest stays"
rm "$A/UpsiUI_deDE" "$A/UpsiUI_frFR" "$A/UpsiUI_zhCN"; mkdir "$A/UpsiUI_deDE" "$A/UpsiUI_frFR" "$W/other"; echo x >"$A/UpsiUI_deDE/mine.txt"; echo "## Author: Bdot89" >"$A/UpsiUI_frFR/UpsiUI_frFR.toc"; echo x >"$W/other/keep"; ln -s "$W/other" "$A/UpsiUI_zhCN"
run --only DucielPerf; grep -q "UpsiUI_deDE: another folder" "$W/out" && [ -f "$A/UpsiUI_deDE/mine.txt" ] && [ ! -f "$A/UpsiUI_deDE/UpsiUI_deDE.toc" ]; ok $? "somebody else's folder is left alone, and said"
cmp -s "$A/UpsiUI_frFR/octo_frFR.lua" "$U/ondemand/UpsiUI_frFR/octo_frFR.lua"; ok $? "a real copy of ours is brought up to date"
[ -f "$A/UpsiUI_zhCN/UpsiUI_zhCN.toc" ] && [ -f "$W/other/keep" ]; ok $? "a link to an old place is renewed, what it pointed to stays"
# a drive without links
find "$A" -maxdepth 1 -type l -exec rm {} \;; rm -rf "$A/UpsiUI_deDE" "$A/UpsiUI_frFR"; printf '#!/bin/sh\nexit 1\n' >"$W/bin/ln"; chmod +x "$W/bin/ln"
run --only DucielPerf; [ "$(links)" = 0 ] && cmp -s "$A/UpsiUI_koKR/octo_koKR.lua" "$U/ondemand/UpsiUI_koKR/octo_koKR.lua"; ok $? "no links on this drive: copied"
run --only DucielPerf; grep -q "are in place" "$W/out"; ok $? "and quiet the next time"
echo; [ $fails = 0 ] && echo "all good" || echo "$fails failed"; [ $fails = 0 ]
