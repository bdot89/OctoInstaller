#!/usr/bin/env bash
# install-linux.sh on a Mac (10 Dec 2026): real downloads into a pretend game folder.
#   bash tests/mac.sh          on a Mac: the Mac's own tools. Anywhere else: stand-ins that refuse what a Mac lacks.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/octomac.XXXXXX")" && pwd -P); trap 'rm -rf "$work"' EXIT
cp -R "$here/install-linux.sh" "$here/installer" "$work/"   # (away from any real game folder: the script looks for one above itself)
fails=0
ok() { if [ "$1" = 0 ]; then echo "ok    $2"; else echo "FAIL  $2"; fails=$((fails + 1)); fi; }

# nothing in the script that a Mac cannot run
grep -nE -- '-print -quit|\bmapfile\b|\breadarray\b|declare -A|local -n|\$\{[A-Za-z_]+(,,|\^\^)|grep -[a-zA-Z]*P|sed -i|readlink -f|date \+%s%N' "$here/install-linux.sh" | grep -v '^[0-9]*:#'
[ ${PIPESTATUS[1]} != 0 ]; ok $? "no Linux-only commands"

if [ "$(uname -s)" != Darwin ]; then
  echo "(not a Mac: stand-in tools)"
  bin="$work/bin"; mkdir "$bin"
  for t in awk basename cat chmod cmp cp curl cut dirname grep head ls mkdir od rm sed sort tail tr unzip wc mktemp perl sleep cygpath; do
    p=$(command -v $t) && printf '#!/bin/bash\nexec "%s" "$@"\n' "$p" >"$bin/$t"
  done
  f=$(command -v find); printf '#!/bin/bash\nfor a in "$@"; do [ "$a" = -quit ] && { echo "find: -quit: unknown primary or operator" >&2; exit 1; }; done\nexec "%s" "$@"\n' "$f" >"$bin/find"
  d=$(command -v date); printf '#!/bin/bash\n[ "$1 $2" = "-u -d" ] && { echo "usage: date" >&2; exit 1; }\nif [ "$1 $2" = "-u -r" ]; then exec "%s" -u -d "@$3" "$4"; fi\nexec "%s" "$@"\n' "$d" "$d" >"$bin/date"
  s=$(command -v shasum); printf '#!/bin/bash\nexec perl "%s" "$@"\n' "$s" >"$bin/shasum"
  printf '#!/bin/bash\necho Darwin\n' >"$bin/uname"
  printf '#!/bin/bash\necho 15.6\n' >"$bin/sw_vers"
  printf '#!/bin/bash\ncase "$2" in hw.ncpu) echo 8 ;; hw.memsize) echo 17179869184 ;; *) echo Apple M2 ;; esac\n' >"$bin/sysctl"
  printf '#!/bin/bash\necho "      Chipset Model: Apple M2"\n' >"$bin/system_profiler"
  chmod +x "$bin"/*
  export PATH="$bin"
  command -v sha256sum >/dev/null && echo "FAIL  sha256sum is still reachable"
fi
export HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config"
game="$HOME/Library/Application Support/CrossOver/Bottles/My Game/drive_c/Games/OctoWoW"
mkdir -p "$game/Data" "$game/Interface/AddOns" "$game/dll"
echo x >"$game/WoW.exe"; echo old >"$game/dll/ducielperf.dll"
printf 'VanillaHelpers.dll\r\nducielperf.dll\r\n' >"$game/dlls.txt"
BASHBIN=/bin/bash; [ -x $BASHBIN ] || BASHBIN=bash
echo "bash: $($BASHBIN -c 'echo $BASH_VERSION')"
run() { $BASHBIN "$work/install-linux.sh" "$@" >"$work/out" 2>&1 </dev/null; local r=$?; grep -nE 'unbound|syntax error|not found|illegal|unknown primary|usage:|invalid option' "$work/out"; return $r; }

# (no folder given: found in the CrossOver bottle)
run --check --only DucielPerf; ok $? "check runs"
grep -q "for Mac" "$work/out"; ok $? "says it is for Mac"
grep -q "Game folder: $game" "$work/out"; ok $? "finds the game in a CrossOver bottle"
[ "$(cat "$game/dll/ducielperf.dll")" = old ]; ok $? "check changes nothing"
# dragged from Finder: backslashes before the spaces and one at the end
drag="$(printf '%s' "$game" | sed 's/ /\\ /g') "
run --only DucielPerf "$drag"; ok $? "installs into a dragged folder"
want=$(sed -n 's/^pin \([0-9a-f]*\).*/\1/p' "$here/install-linux.sh" | head -n 1)
got=$(shasum -a 256 "$game/dll/ducielperf.dll" | cut -d ' ' -f 1)
{ [ -n "$want" ] && [ "$got" = "$want" ]; } || grep -q "DucielPerf .*: newer than the one we tested" "$work/out"; ok $? "the tested DucielPerf (or a newer release) is in"
[ "$(tr -d '\r' <"$game/dlls.txt" | grep -c 'ducielperf.dll')" = 1 ] && grep -qF 'dll\ducielperf.dll' "$game/dlls.txt"; ok $? "dlls.txt has it once"
grep -qF 'C:\Games\OctoWoW\dll\ducielperf.dll' "$game/dlls.txt.cache"; ok $? "the cache has the bottle's path"
[ -f "$game/VanillaFixes.exe" ] && [ -f "$game/VfPatcher.dll" ]; ok $? "VanillaFixes is in"
ls "$game/DLL-backups" | grep -q ducielperf; ok $? "the old one is kept"
grep -q 'os = "Mac"' "$game/Interface/AddOns/OctoPC/OctoPC.lua"; ok $? "the PC report says Mac"
grep -q "CrossOver: open" "$work/out"; ok $? "Mac start steps shown"
run --only DucielPerf; ok $? "second run"
grep -q "already this version" "$work/out"; ok $? "second run: nothing to do"
run --yes; r=$?
tail -n 25 "$work/out"
if [ $r != 0 ] && [ "$(uname -r)" = Darwin ] && grep -q "could not download SuperWoW (" "$work/out"; then echo "(SuperWoW skipped: Windows' antivirus blocks it here)"; r=0; fi
ok $r "everything ticked to start with installs"
for f in ClassicAPI nampower UnitXP_SP3; do [ -f "$game/$f.dll" ]; ok $? "$f.dll is in"; done
# GitHub's question limit (403): the files come from the release page instead; and no internet: said, not "nothing to do"
rm -f "$game/nampower.dll"
sed 's|^GHAPI=.*|GHAPI="https://api.github.com/nothing-here/"|' "$work/install-linux.sh" >"$work/limit.sh"
$BASHBIN "$work/limit.sh" --only nampower "$game" >"$work/out2" 2>&1 </dev/null; ok $? "installs when the API refuses"
[ -f "$game/nampower.dll" ]; ok $? "nampower.dll is back"
https_proxy=http://127.0.0.1:9 $BASHBIN "$work/install-linux.sh" --only nampower "$game" >"$work/out2" 2>&1 </dev/null; [ $? = 1 ]; ok $? "no internet: ends as not finished"
grep -q "Not finished: could not download nampower" "$work/out2" && ! grep -q "nothing to do" "$work/out2"; ok $? "no internet: says so"
! grep -q "REFUSED" "$work/out"; ok $? "no download refused"
grep -A14 "OCTO_PC = {" "$game/Interface/AddOns/OctoPC/OctoPC.lua"
echo; [ $fails = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
