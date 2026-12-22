#!/usr/bin/env bash
# install-linux.sh's DMorph models (20 Dec 2026): a small pretend pack list on a local server that can break off and
# damage downloads, into a pretend game folder, and the tick boxes with real key presses. Linux or Mac; needs python3.
#   bash tests/packs.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
W=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/octopacks.XXXXXX")" && pwd -P)
SRV=""; trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; rm -rf "$W"' EXIT
fails=0
ok() { if [ "$1" = 0 ]; then echo "ok    $2"; else echo "FAIL  $2"; fails=$((fails + 1)); [ -f "$W/out" ] && tail -n 15 "$W/out" | sed 's/^/      | /'; fi; }
BASHBIN=/bin/bash; [ -x $BASHBIN ] || BASHBIN=bash
echo "bash $($BASHBIN -c 'echo $BASH_VERSION'), $(uname -s)"
cat >"$W/srv.py" <<'PY'
import hashlib, http.server, json, os, random, re, struct, sys, zipfile, io
root = sys.argv[1]; rnd = random.Random(5); files = {}; broke = {}
def blob(n): return bytes(rnd.getrandbits(8) for _ in range(n))
def f(name, data):
    h = hashlib.sha256(data).hexdigest(); key = 'packs/x/%s/%s' % (h[:16], name); files['/' + key] = data
    return dict(name=name, size=len(data), sha256=h.upper(), key=key)
def pack(id, group, name, parts, std=False, needs=()):
    fs = [f(n, blob(s)) for n, s in parts]
    return dict(id=id, group=group, standard=std, needs=list(needs), name=name, description=name + " \u0026 \"more\"", size=sum(x['size'] for x in fs), files=fs)
z = io.BytesIO()
with zipfile.ZipFile(z, 'w') as q:   # as Windows PowerShell makes them: backslashes in the names
    for n in ('DMorph_Ported.toc', 'Art\\a.tga'):
        i = zipfile.ZipInfo('x'); i.filename = 'DMorph_Ported\\' + n; q.writestr(i, '## Version: 1\n')
P = 'patch-Z-octo-'
packs = [pack('core', 'Core', 'Core tables', [(P + 'core.mpq', 30000)], True), pack('shared', 'Core', 'Shared files', [(P + 'shared-1.mpq', 5000), (P + 'shared-2.mpq', 400000)], True),
  pack('race-orc', 'Races', "Mag'har Orc", [(P + 'race-orc.mpq', 7000)], True), pack('items', 'Later armour', 'Armour pieces', [(P + 'items-1.mpq', 900), (P + 'items-2.mpq', 901)], True),
  pack('armourtex', 'Later armour', 'Textures', [(P + 'armourtex.mpq', 800)], False, ['items']), pack('armour-1', 'Later armour', 'Human', [(P + 'armour-1.mpq', 700)], False, ['items', 'armourtex']),
  pack('armour-10', 'Later armour', 'Blood Elf', [(P + 'armour-10.mpq', 710)], False, ['items', 'armourtex'])]
base = 'http://127.0.0.1:%d/'
def manifest(port, change=None):
    m = dict(format=1, baseUrl=base % port, extras=[dict(id='addon', file=f('DMorph_Ported.zip', z.getvalue())), dict(id='helper', file=f('DmorphHelper.dll', b'MZ' + blob(20000)))], packs=packs)
    return json.dumps(m, indent=4).replace("'", '\\u0027')
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        p = self.path.split('?')[0]; port = self.server.server_address[1]
        if p == '/packs.json': d = manifest(port).encode()
        elif p == '/evil.json': d = manifest(port).replace(P + 'core.mpq"', '../../evil.mpq"').encode()
        elif p == '/cut.json': d = manifest(port).encode().replace(b'/' + (P + 'items-2.mpq').encode(), b'/gone.mpq')
        elif p == '/new.json':
            old = [q['files'] for q in packs]   # (only this list is newer: the next ones get the old files again)
            packs[2]['files'] = [f(P + 'race-orc.mpq', b'newer' * 900)]; packs[3]['files'] = packs[3]['files'][:1]; d = manifest(port).encode()
            for q, o in zip(packs, old): q['files'] = o
        elif p in files: d = files[p]
        else: self.send_error(404); return
        a = 0; m = re.match(r'bytes=(\d+)-', self.headers.get('Range', ''))
        if m: a = int(m.group(1))
        self.send_response(206 if m else 200); self.send_header('Content-Length', str(len(d) - a))
        if m: self.send_header('Content-Range', 'bytes %d-%d/%d' % (a, len(d) - 1, len(d)))
        self.end_headers(); body = d[a:]
        n = broke.get(p, 0); broke[p] = n + 1
        if 'shared-2' in p and n < 2: body = body[:150000]                       # breaks off twice
        if 'race-orc' in p and n == 0: body = b'\0' * len(body)                  # comes down damaged once
        self.wfile.write(body); self.close_connection = True
# a tiny archive whose hash table has DmorphPort.txt (an old DMorph patch), and one that doesn't
C = [0] * 1280; s = 0x100001
for i in range(256):
    for k in range(5):
        s = (s * 125 + 3) % 0x2AAAAB; a = (s & 0xFFFF) << 16; s = (s * 125 + 3) % 0x2AAAAB; C[i + k * 256] = a | (s & 0xFFFF)
def H_(n, t):
    a, b = 0x7FED7FED, 0xEEEEEEEE
    for c in n.upper().encode(): a = (C[t * 256 + c] ^ (a + b)) & 0xFFFFFFFF; b = (c + a + b + (b << 5) + 3) & 0xFFFFFFFF
    return a
def mpq(path, name):
    T = [0xFFFFFFFF] * 64; i = H_(name, 0) % 16; T[i * 4:i * 4 + 4] = [H_(name, 1), H_(name, 2), 0, 0]
    key, seed, out = H_('(hash table)', 3), 0xEEEEEEEE, []
    for v in T:
        seed = (seed + C[0x400 + (key & 255)]) & 0xFFFFFFFF; out.append(v ^ ((key + seed) & 0xFFFFFFFF))
        key = (((~key << 21) + 0x11111111) & 0xFFFFFFFF) | (key >> 11); seed = (v + seed + (seed << 5) + 3) & 0xFFFFFFFF
    open(path, 'wb').write(b'MPQ\x1a' + struct.pack('<IIHHIIII', 32, 288, 0, 3, 32, 288, 16, 0) + struct.pack('<64I', *out))
mpq(root + '/old.mpq', 'DmorphPort.txt'); mpq(root + '/other.mpq', 'Interface\\x.blp')
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H); open(root + '/port', 'w').write(str(srv.server_address[1])); srv.serve_forever()
PY
python3 "$W/srv.py" "$W" & SRV=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -s "$W/port" ] && break; sleep 0.5; done
U="http://127.0.0.1:$(cat "$W/port")"
for n in packs evil new cut; do sed "s|^PACKSURL=.*|PACKSURL=\"$U/$n.json\"|" "$here/install-linux.sh" >"$W/$n.sh"; done
export HOME="$W/home" XDG_CONFIG_HOME="$W/home/.config"; mkdir -p "$HOME"
game() { # a fresh pretend game, with the folder names spelled as some players have them
  G="$W/My Games/OctoWoW"; rm -rf "$G"; mkdir -p "$G/data" "$G/Interface/Addons/DmorphOcto/.git"
  echo x >"$G/WoW.exe"; echo server >"$G/data/patch-3.mpq"; printf 'nampower.dll\r\nDmorphHelper.dll\r\n' >"$G/dlls.txt"
  printf 'dxvk.logLevel = none\r\nd3d9.textureMemory = 100\r\n' >"$G/DXVK.conf"
  cp "$W/old.mpq" "$G/data/patch-Z.MPQ"; cp "$W/other.mpq" "$G/data/patch-W.mpq"; echo hd >"$G/data/patch-A.mpq"
}
run() { local s=$1; shift; $BASHBIN "$W/$s.sh" "$@" "$G" >"$W/out" 2>&1 </dev/null; local r=$?; grep -nE 'unbound|syntax error|not found$|illegal|unknown primary|invalid option|integer expression|arithmetic' "$W/out" && r=99; return $r; }
in_() { [ -f "$G/data/patch-Z-octo-$1.mpq" ]; }
sha() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1 | tr '[:lower:]' '[:upper:]'; }

game; before=$(find "$G" | sort)
run packs --check --packs=standard; ok $? "check runs"
[ "$before" = "$(find "$G" | sort)" ]; ok $? "check changes nothing"
run packs --packs=standard; ok $? "standard goes in"
grep -q "carrying on from" "$W/out"; ok $? "a broken download carries on where it stopped"
grep -q "came down damaged" "$W/out"; ok $? "a damaged file is refused and fetched again"
in_ core && in_ shared-1 && in_ shared-2 && in_ race-orc && in_ items-2 && ! in_ armour-1; ok $? "the standard packs are in, the others not"
bad=0; for f in "$G"/data/patch-Z-octo-*; do grep -q "$(sha "$f")" "$G/DMorph-packs.json" || bad=1; done; ok $bad "every file has the hash in DMorph-packs.json"
! ls "$G"/data/*.part >/dev/null 2>&1; ok $? "no half files left"
[ ! -f "$G/data/patch-Z.MPQ" ] && [ -f "$G/data/patch-W.mpq" ] && [ -f "$G/data/patch-3.mpq" ] && [ -f "$G/data/patch-A.mpq" ]; ok $? "the old DMorph patch is gone, all other patches stay"
[ "$(tr '\r\n' ' ,' <"$G/dlls.txt" | tr -d ' ')" = "nampower.dll,VanillaHelpers.dll,DmorphHelper.dll," ]; ok $? "dlls.txt: DmorphHelper right after VanillaHelpers"
[ -f "$G/DmorphHelper_Archives.txt" ] && [ -f "$G/DmorphHelper_HD.txt" ] && [ -f "$G/VanillaHelpers.dll" ] && [ -f "$G/DmorphHelper.dll" ] && [ -f "$G/VanillaFixes.exe" ]; ok $? "everything the game needs to load them is in"
[ -f "$G/Interface/Addons/DMorph_Ported/Art/a.tga" ] && [ ! -d "$G/Interface/AddOns/DMorph_Ported" -o "$(uname -s)" = Darwin ]; ok $? "the model list is in, in the folder as it is spelled"
[ "$(tr '\r\n' '+,' <"$G/DXVK.conf")" = "dxvk.logLevel = none+,d3d9.textureMemory = 0+," ] && [ ! -e "$G/dxvk.conf" -o "$(uname -s)" = Darwin ]; ok $? "dxvk.conf: the texture line is 0, the other line and the line ends stay"
grep -q "textureMemory = 100" "$G/DXVK.conf.pfui-backup"; ok $? "the old dxvk.conf is kept"
run packs --packs=installed; ok $? "second run"; ! grep -q "dxvk.conf" "$W/out"; ok $? "second run leaves dxvk.conf alone"; grep -q "nothing to download" "$W/out"; ok $? "second run downloads nothing"
run packs --packs=armour-10; in_ armour-10 && in_ armourtex && ! in_ armour-1; ok $? "a pack brings what it needs, and only that"
run packs --packs=nonsense; [ $? = 1 ] && grep -q "no DMorph pack called" "$W/out"; ok $? "an unknown name is said"

# a list from the Windows installer (BOM, CRLF), and files copied over without a list
python3 - "$G/DMorph-packs.json" <<'PY'
import sys, json; p = sys.argv[1]; d = json.load(open(p)); open(p, 'wb').write(b'\xef\xbb\xbf' + json.dumps(d, indent=8).replace('\n', '\r\n').encode())
PY
run packs --packs=installed; grep -q "nothing to download" "$W/out"; ok $? "reads the Windows installer's list"
rm "$G/DMorph-packs.json"; run packs --packs=installed; grep -q "nothing to download" "$W/out"; ok $? "files copied from another PC are checked, not downloaded again"

run new --check --packs=installed; run new --only LockPort; grep -q "newer version: .*Mag'har Orc" "$W/out"; ok $? "the DLL page says when models have got newer"
grep -q "race-orc" "$G"/Interface/Addons/DMorph_Ported/PackStatus.lua; ok $? "and DMorph gets told in game"
run new --packs=installed; ok $? "update"; grep -q newer "$G/data/patch-Z-octo-race-orc.mpq" && ! in_ items-2 && in_ items-1 && in_ armour-10; ok $? "the newer file is in, a dropped part is gone"

run evil --packs=core; [ $? = 1 ] && [ ! -e "$W/evil.mpq" ] && [ ! -e "$W/My Games/evil.mpq" ]; ok $? "a list that names files outside Data is refused"
sw() { [ -f "$G/DmorphHelper_Archives.txt" ] && [ -f "$G/DmorphHelper_HD.txt" ]; }; nosw() { [ ! -f "$G/DmorphHelper_Archives.txt" ] && [ ! -f "$G/DmorphHelper_HD.txt" ]; }
run packs --remove-packs --yes; ok $? "remove all"; nosw; ok $? "remove all turns the HD skin off too"
! ls "$G"/data/patch-Z-octo-* >/dev/null 2>&1 && [ ! -f "$G/DmorphHelper_Archives.txt" ] && [ -f "$G/data/patch-3.mpq" ] && [ -f "$G/data/patch-W.mpq" ] && [ -d "$G/Interface/Addons/DMorph_Ported" ]; ok $? "only DMorph's own files are gone"

# the HD skin is on only with core, shared and items all in (#132 at 00477FE8)
game; run packs --packs=race-orc; in_ race-orc && in_ items-1 && in_ items-2 && sw; ok $? "one race brings the game's own HD clothes, HD on"
game; run cut --packs=race-orc; [ $? != 0 ] && in_ items-1 && ! in_ items-2 && ! in_ race-orc && nosw; ok $? "a download that stops before they are in: HD and packs off"
echo x >"$G/data/patch-Z-octo-race-orc.mpq"; echo x >"$G/DmorphHelper_HD.txt"; echo x >"$G/DmorphHelper_Archives.txt"; run cut --packs=installed; nosw; ok $? "an old half install is switched off"
run packs --packs=installed; sw && in_ items-2; ok $? "and on again once it is whole"

# dxvk.conf in the shapes players have it (the function by itself)
{ sed -n '/^ci_child()/,/^}/p; /^DXVKFIX=/p; /^dxvk_conf()/,/^}/p' "$here/install-linux.sh"
  echo 'say() { echo "$1: $2"; }; TMP=$1; GAME=$2; CHECK=$3; CHANGED=0; set -u; dxvk_conf; echo "changed $CHANGED"'; } >"$W/dxvk.sh"
D="$W/dx vk"; mkdir "$D"; line="d3d9.textureMemory = 0"
same() { [ "$(cat "$1"; echo .)" = "$(cat "$2"; echo .)" ]; }
dx() { $BASHBIN "$W/dxvk.sh" "$W" "$D" "${1:-0}" >"$W/out" 2>&1; }
dx 1; grep -q "would get" "$W/out" && [ -z "$(ls "$D")" ]; ok $? "dxvk.conf: check only says it"
dx; [ "$(grep -v '^#' "$D/dxvk.conf")" = "$line" ] && [ ! -e "$D/dxvk.conf.pfui-backup" ]; ok $? "no dxvk.conf: made, with just that line"
cp "$D/dxvk.conf" "$W/first"; dx; same "$D/dxvk.conf" "$W/first" && grep -q "changed 0" "$W/out"; ok $? "again: nothing changes"
printf '# d3d9.textureMemory = 100\nd3d9.maxFrameRate = 60\n[Other.exe]\nd3d9.shaderModel = 1' >"$D/dxvk.conf"; dx
[ "$(sed -n 2p "$D/dxvk.conf")" = "$line" ] && [ "$(sed -n '3,$p' "$D/dxvk.conf" | tr '\n' ,)" = "# d3d9.textureMemory = 100,d3d9.maxFrameRate = 60,[Other.exe],d3d9.shaderModel = 1," ]; ok $? "a new line goes above any [program] part, all else stays"
printf '  d3d9.textureMemory=0  \n' >"$D/dxvk.conf"; cp "$D/dxvk.conf" "$W/first"; dx; same "$D/dxvk.conf" "$W/first"; ok $? "already 0, spelled another way: left alone"
printf 'd3d9.textureMemory = 16\nd3d9.textureMemory = 200\n' >"$D/dxvk.conf"; dx; [ "$(sort -u "$D/dxvk.conf")" = "$line" ]; ok $? "in it twice: both 0"
grep -q "maxFrameRate" "$D/dxvk.conf.pfui-backup"; ok $? "the first backup is never written over"

# no unzip on this PC (a plain Ubuntu): python3 does it
mkdir "$W/bin"; for t in awk basename bash cat chmod cp curl cut date df dirname find grep head ls mkdir mv od ps python3 rm sed sha256sum shasum sleep sort stty tail tr uname wc perl env; do p=$(command -v $t) && ln -s "$p" "$W/bin/$t"; done
game; (PATH="$W/bin"; run packs --packs=core); ok $? "works without unzip"; [ -f "$G/Interface/Addons/DMorph_Ported/Art/a.tga" ]; ok $? "and unpacks right"

# the tick boxes, with real keys
keys() { python3 "$here/tests/menu.py" "$@" >"$W/out" 2>&1; }
game
keys 24x80 space down space enter -- $BASHBIN "$W/packs.sh" "$G" >/dev/null; grep -q "DMorph models - tick" "$W/out"; ok $? "first screen: DLLs off, models on, Enter -> the models"
keys 24x80 space down space enter wait:2 m down down down down space enter wait:6 -- $BASHBIN "$W/packs.sh" "$G"; grep -q "^exit 0" "$W/out"; ok $? "pick one race and install"
in_ core && in_ race-orc && in_ items-1 && ! in_ armour-1; ok $? "just that race is in, and what every pack needs"
keys 24x80 down down down down space enter wait:1 n enter wait:4 -- $BASHBIN "$W/packs.sh" --packs "$G"; in_ race-orc; ok $? "unticked, then 'no': it stays"
keys 24x80 down down down down space enter wait:1 y enter wait:4 -- $BASHBIN "$W/packs.sh" --packs "$G"; in_ core && ! in_ race-orc && ! grep -q race-orc "$G/DMorph-packs.json"; ok $? "unticked, then 'yes': it goes"
keys 24x80 q -- $BASHBIN "$W/packs.sh" "$G"; grep -q "Nothing was changed" "$W/out"; ok $? "Q changes nothing"
keys 24x80 r wait:1 y enter wait:2 -- $BASHBIN "$W/packs.sh" --packs "$G"; ! in_ core; ok $? "R removes all"
MENUTERM=dumb keys 24x80 1 enter wait:1 2 enter wait:1 enter wait:2 enter wait:6 -- $BASHBIN "$W/packs.sh" "$G"; in_ race-orc; ok $? "a terminal that can't draw: the same with numbers"
echo; [ $fails = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
