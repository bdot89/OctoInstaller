# Octo Installer (9 Nov 2026) - an install / update tool for the client DLLs,
# for players without UpsiUI. User: "a file that opens a UI on your
# computer. Here you can select in a tick box which DLLs you want. Then press a
# button to install them the same way ours does. It should be really easy to
# do and clear what you need to do to get it to work."
#
# Installs exactly as UpsiUI's tools\install_dlls.ps1 does: one pinned
# release from each author's page (1.5.0: its tag and the DLL's SHA-256 are
# written below - a file with another hash is refused), copied only
# when it differs (the old one kept in <game>\DLL-backups), never over a newer
# build you already have, and added to dlls.txt (backed up once to
# dlls.txt.pfui-backup). Start it with "Install or update DLLs.bat".
#
# 1.1.0 (15 Nov 2026), user: "add onto the DLL list
# https://vanilla-addon-index.github.io/?type=dll ... Keep ours needed for our
# addons flagged and easy to see but have everything optional there".
# Two lists: the DLLs our addons use (ticked to start with; the first five are
# installed exactly as 1.0.0 did, DmorphHelper by DmorphOcto's own installer)
# and optional extras from the index's DLL list (unticked). An extra can bring
# its addon (copied into Interface\AddOns, the old one kept in
# DLL-backups\AddOns) and files it needs beside the DLL. What the index lists
# but this leaves out, and why, is in README.txt.
param([string]$GameDir = "", [switch]$NoWindow, [string]$Snapshot = "", [switch]$SnapshotCheck, [switch]$Notify, [string]$Tab = "", [switch]$PcReport, [string]$PackCmd = "", [string]$PackManifest = "")

$ErrorActionPreference = "Stop"
$BOUND = @{}; foreach ($k in $PSBoundParameters.Keys) { $BOUND[$k] = $PSBoundParameters[$k] }   # (3.3.0) for the self-update restart
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$headers = @{ "User-Agent" = "Octo-Installer" }
$VERSION = "3.9.0"
$OCTOGIT = "https://octowow.st/git/api/v1/repos/"

# (1.5.0, 25 Nov 2026, code review: "pulls /releases/latest of every DLL, checked only for MZ" - one hacked or broken
# upstream release would reach every player.) Every download is PINNED: a release Tag, and the SHA-256 of the DLL
# (Sha256) that was tested. The installer fetches that release by its tag, never "the newest", and a file whose hash
# differs is refused in red and never copied. Plain links and repository downloads are pinned to one commit and the
# file's own SHA-256. To move a pin: test the new release in game, then change its Tag (or commit link) and Sha256
# here and in install-linux.sh, in one commit:  Get-FileHash <the dll> -Algorithm SHA256
# (2.9.0, 13 Dec 2026, user: "make sure it just finds new versions" - Big Ouwl had to put ClassicAPI 1.25 in by hand,
# the pin was 1.24.5.) Releases are NOT pinned any more: Get-Release takes the author's newest release. Its file must
# match the SHA-256 the release page gives (GitHub does; Gitea sites - DucielPerf, WeirdUtils, octowow.st - give none,
# so there only the MZ check). Tag + Sha256 are now the tested release: used when the newest can't be read, and a
# newer file says so in the log. Plain links (Url) and repository downloads (Archive) stay pinned to one commit.
#
# Fields: Name, File (the DLL in the game folder), About, Sha256 (the DLL's), and where it comes from:
#   Repo + Tag (+ Api / Site when not GitHub)  that release: the DLL itself, or a .zip holding it
#   Archive                              a repository download (.zip, of one commit) holding the DLL
#   Url (+ Tag = a label)                the DLL itself, from a plain link (to one commit)
#   Local (+ Tag = a label)              the DLL itself, beside this script (our own)
# Ours = used by our addons (first list, ticked; Used = which ones); Helper = a DLL
# one of our addons brings with its own installer (Source, Script inside it).
# Addon = the addon (its .toc name) that comes in the download, or from AddonZip (one commit's
# download; AddonSha256 = the zip's SHA-256 when it is a plain file, not made on the fly).
# Extras = files beside the DLL (Path in the game folder; Url when not in the
# download; Keep = never replaced once there; Sha256 = the file's, for programs and
# downloaded files; Inside = the file inside a .tar.gz, whose own SHA-256 is PackSha256; Must = the DLL is no use
# without it). Warn = shown in gold. Page = its page.
# (pins checked 25 Nov 2026: our five are the same tags and hashes as UpsiUI's tools\install_dlls.ps1, the DLLs in
# the game here byte for byte; the extras are each one's release that day - AuctionQueryThrottle, Interact and
# VanillaFixes are also the files in the game here)
$DLLS = @(
  # ---- used by our addons ----
  # (5 Dec 2026, user: "this needs to be a prio DLL and explained it goes hand in hand with bigwigs") Hapto's DLL, the
  # one BigWigs draws its danger areas with. Its Install page: the file goes in <game>\dll\, the line is
  # dll\ducielperf.dll, and the DLLs it replaces leave dlls.txt (Replaces).
  # (10 Dec 2026) 1.0, from the author's own site: the octowow.st mirror keeps only the newest release (0.9.67 became a 404)
  @{ Name = "DucielPerf"; Repo = "duciel/DucielPerf"; Api = "https://git.duciel.dev/api/v1/repos/"; Site = "git.duciel.dev/"; File = "dll\ducielperf.dll"; Ours = $true; Prio = $true; Tag = "v1.0.1"
     Sha256 = "C1A57B218A885412D3FFD416BEE8452E39CB9E410C1AB0D9DD15437A837081F6"
     Replaces = @("weirdutils.dll", "weirdutils_octo.dll", "weirdutils_noperf.dll", "dll\weirdutils.dll", "worldmarkers.dll", "dll\worldmarkers.dll", "transmogfix.dll", "interact.dll", "dll\interact.dll", "perf_boost.dll")
     Used = "BigWigs (goes hand in hand with it), UpsiUI"
     About = "Goes hand in hand with BigWigs: it draws BigWigs' danger areas on the ground (fire, cones, bombs) - without it BigWigs draws nothing. And the speed DLL for OctoWoW: loading screens in about a second, no freezes when panels open, faster add-ons and nameplates, no memory clean-up stops in fights, crash fixes (UpsiUI: Settings > Performance > DucielPerf). It takes over WeirdUtils, world markers, the transmog fix, Interact and PerfBoost (those leave dlls.txt)." },
  @{ Name = "ClassicAPI"; Repo = "brues-code/ClassicAPI"; File = "ClassicAPI.dll"; Ours = $true; DMorph = $true; Tag = "v1.25.2"
     Sha256 = "99DA2CFEE71267AA9604DC4F001AFE6D265FCE7D9E3570E13B006EE6BFD90E58"
     Used = "UpsiUI, OctoBG, DmorphOcto, WhoDidIt, OctoArenaFrames, KillShot, UpsiAuras"
     About = "Newer game functions for add-ons: auras, casts, items, loot, the combat log." },
  # (3.5.2, 22 Dec 2026: it was only ever OctoLauncher's to put in; a player without it in dlls.txt crashed with DMorph)
  @{ Name = "VanillaHelpers"; Repo = "isfir/VanillaHelpers"; File = "VanillaHelpers.dll"; Ours = $true; DMorph = $true; Tag = "v1.1.2"
     Sha256 = "1E74DDF6484C23482550D5F9E5F9D291085C4AC538D3B3ED9D87155521841196"
     Used = "DmorphOcto (can't work without it)"
     About = "Does DMorph's morphing and stops clothes that don't fit the skin from crashing the game. Also bigger textures and minimap marks." },
  # (its release tag is "Release"; the release's name says 2.2)
  @{ Name = "SuperWoW"; Repo = "balakethelock/SuperWoW"; File = "SuperWoWhook.dll"; Ours = $true; DMorph = $true; Tag = "Release"
     Sha256 = "BD214B32C878649E94CE654835946BD05E0CE7710E8F01BAE10D8AB50A89351D"
     Used = "nearly all: UpsiUI, OctoBG, DmorphOcto, WhoDidIt, OctoRank, OctoArenaFrames, OctoKicks, KillShot, OctoOmniCC, UpsiAuras, HoryRogue, shootyepgp"
     About = "Unit GUIDs, cast events, focus and mouseover casting." },
  @{ Name = "nampower"; Repo = "brues-code/nampower"; File = "nampower.dll"; Ours = $true; DMorph = $true; Tag = "v5.0.1"
     Sha256 = "50780282435B908385BABEBFC1721D692B32287C3ED6DFFF8E16725E5D1A8E79"
     Used = "UpsiUI, OctoBG, DmorphOcto, WhoDidIt, OctoRank, OctoArenaFrames, UpsiAuras, HoryRogue"
     About = "Faster spell casting (less delay between casts) and spell events for add-ons." },
  @{ Name = "UnitXP_SP3"; Repo = "brues-code/UnitXP_SP3"; File = "UnitXP_SP3.dll"; Ours = $true; Tag = "v94"
     Sha256 = "8B6D454125F77E4CD77A1D7FB46226B29A6A3CABEAD25833FDDF82B671275F35"
     Used = "UpsiUI, WhoDidIt"
     About = "Distances, line of sight, camera, weather, targeting keys and a frame rate cap. Its settings add-on is built in." },
  # (2.0.0, user: "weirdutils should be unchecked as standard and said its optional for pfui") Optional = listed
  # with ours but not ticked to start with
  @{ Name = "WeirdUtils"; Repo = "MarcelineVQ/WeirdUtils"; File = "weirdutils_noperf.dll"; Api = "https://codeberg.org/api/v1/repos/"; Site = "codeberg.org/"; Ours = $true; Optional = $true; Tag = "v0.7.1"
     Sha256 = "29FB2573C899AC378A41FF52CD652AB26494D7911CE5C524EA1F49273F492E76"
     Used = "optional for UpsiUI, OctoBG"
     About = "Optional. World markers, minimap icons, a transmog fix, a bigger cursor and more." },
  # (3.5.0, 22 Dec 2026, user: "could we keep both options on table for people and let them choose ingame") our own
  # small DLL (source ~/tools/OctoGfx) + DXVK 3.2 from its makers' release, in <game>\dxvk3. The game's own d3d9.dll is
  # never touched and stays the one in use until New is picked in UpsiUI.
  @{ Name = "Graphics choice"; Local = "OctoGfx.dll"; File = "OctoGfx.dll"; Ours = $true; Tag = "2 + DXVK 3.2"
     Sha256 = "EBAEC725CD3D62DCD964FDFF84B2BE3EFF6E2ABF550BA395FECC920FEA103F65"
     Extras = @(@{ Path = "dxvk3\d3d9.dll"; Url = "https://github.com/doitsujin/dxvk/releases/download/v3.2/dxvk-3.2.tar.gz"; Must = $true
                   PackSha256 = "17449ED21602377971289EB2984750699825AC1BAC3BBFA2426B2BBA0F355692"; Inside = "dxvk-3.2/x32/d3d9.dll"
                   Sha256 = "6DB168CD45C664E8143D69936F5F70BBB7E1F51E806537E1B95F21843BF2EDFB" })
     Page = "https://github.com/doitsujin/dxvk/releases"
     Used = "UpsiUI"
     About = "Pick the graphics version in game (UpsiUI: Settings > Performance > Graphics version). Standard is the one you have now and stays on until you change it. New is DXVK 3.2, made for less stutter and fewer memory crashes (19 MB download). If New fails to start twice in a row, the game goes back to Standard by itself. AMD RX 5000 / 6000 cards: stay on Standard." },
  # ---- optional extras: DmorphHelper first (2.0.0, moved out of ours), then the Vanilla Addon Index's DLL list ----
  @{ Name = "DmorphHelper"; File = "DmorphHelper.dll"; DMorph = $true; Helper = "DmorphOcto"; Source = "helper\DmorphHelper.dll"; Script = "tools\install_helper.ps1"
     Used = "DmorphOcto"; From = "bdot89, with DmorphOcto"; Page = "https://github.com/bdot89/DmorphOcto"
     About = "For DmorphOcto: weapon glows, your own skin / face / hair, sizes and more. Comes with DmorphOcto and is put in by its own installer." },
  # (unticked unless you tick it, as in UpsiUI's installer: it changes how often the game may search the auction house)
  @{ Name = "AuctionQueryThrottle"; Repo = "brues-code/AuctionQueryThrottle"; File = "AuctionQueryThrottle.dll"; From = "brues-code, GitHub"; Tag = "v1.2.0"
     Sha256 = "720B7AD72941206249DF23CB9D36ADDAFA2634F190081F7B33834B84AF184F5E"
     About = "Your call (off unless you tick it): lifts the game's 5-second wait between auction house searches, so the next search goes as soon as the server answers." },
  @{ Name = "Interact"; Repo = "lookino/Interact"; File = "Interact.dll"; Addon = "Interact"; From = "lookino, GitHub"; Tag = "v1.0.4"
     Sha256 = "AB716314EED559A10607ECDC655F71911196FFAE69706CF1D373D01DF86A915D"
     Warn = "v1.0.4 crashed OctoWoW on every key press when we tried it (29 Oct 2026)."
     About = "An interact key: one key to talk to, loot or use what's in front of you. Comes with its key binding addon." },
  # (no releases: the repository as it was at one commit)
  @{ Name = "LockPort"; Archive = "https://octowow.st/git/OEVG/LockPort/archive/9227c16f0a6dd77cb9fef5d1e1aa8967d54da000.zip"; Tag = "(9227c16)"; File = "LockPort.dll"; Addon = "LockPort"; From = "OEVG, octowow.st"
     Sha256 = "96BDB518E0B58106D585B7A9C577CD3437B497F97178656B4FC7FE68ACD777C8"
     Page = "https://octowow.st/git/OEVG/LockPort"
     About = "For warlocks: summons the people who type 123, with Auto Summon. Comes with the LockPort addon." },
  @{ Name = "OctoBus"; Repo = "Phridgey/OctoBus"; File = "ZepSense.dll"; Addon = "OctoBus"; AddonZip = "https://octowow.st/git/OEVG/Octobus/archive/c3455b32169f7464068f26c043976aa888a15af1.zip"; From = "Phridgey / OEVG"; Tag = "1.3.1"
     Sha256 = "8E68DFBB64CF95FABF255B7C36679E4487DB5336461FB9A1B966014DF918D932"
     Page = "https://octowow.st/git/OEVG/Octobus"
     About = "Zeppelin and boat timers for Orgrimmar. ZepSense.dll lets the OctoBus addon see the transports; the addon comes with it." },
  @{ Name = "TotemCircles"; Repo = "veber01/Octo-TotemCircles"; Api = $OCTOGIT; Site = "octowow.st/git/"; File = "TotemCircles.dll"; Addon = "TotemCircles"; From = "veber01, octowow.st"; Tag = "v0.5"
     Sha256 = "5F8E9965D1B0E0847B7D2F31C1F08B22BF1E891DF000B86AAC818B74B8A0E42D"
     About = "For shamans: shows your totems' ranges as circles on the ground. Comes with the TotemCircles addon." },
  # (30 Dec 2026) our own small DLL (source ~/tools/UpsiTranslate): the released WoWTranslate v1.5 knows Google only and has no
  # command for another server, so UpsiUI could not use it. Same file name: it replaces that one. No cacert.pem (Windows checks)
  @{ Name = "Chat translator"; Local = "WoWTranslate.dll"; File = "WoWTranslate.dll"; From = "bdot89, for UpsiUI"; Tag = "1"
     Sha256 = "4E874579545B2A20071A4D5B23715980541088C7C1808146F66B9D3B92BEBE15"
     Page = "https://github.com/bdot89/OctoInstaller"
     Hint = "works inside UpsiUI - start the game and turn it on in Chat > Translator."
     About = "For UpsiUI: Russian, Chinese and Hungarian chat in your language, and yours in theirs. Tick this, then turn it on in the game (UpsiUI: Chat > Translator). The lines you tick there go to our own translation server; nothing goes to Google. Only for people who want it, and it does nothing without UpsiUI." },
  @{ Name = "WowPresence"; Repo = "Dusk/WowPresence"; Api = $OCTOGIT; Site = "octowow.st/git/"; File = "WowPresence.dll"; From = "Dusk, octowow.st"; Tag = "v1.3"
     Sha256 = "8114DE12C2A497FD0E185E94367F583F576EB650DE4A1FC7011A68B88B5D51D2"
     Extras = @(@{ Path = "WowPresence.exe"; Sha256 = "BBE039D4D9BF14F7ECCE680556E02705CD56F3CE4C3BDF3B47C2FC397A680910" },
                @{ Path = "WowPresence\discord_application_id"; Keep = $true }, @{ Path = "WowPresence\discord_broadcast_flags"; Keep = $true })
     Remind = @{ File = "WowPresence\discord_application_id"; Ok = '^\d{15,22}$'
                 Text = "put your own Discord Application ID in WowPresence\discord_application_id in the game folder (how: right-click WowPresence here > Open its page)." }
     About = "Shows your character and zone in Discord. Needs your own Discord Application ID (its page says how)." }
)

# ------------------------------------------------------------------ helpers
function Test-Dll([string]$path) {
  if (-not (Test-Path $path)) { return $false }
  if ((Get-Item $path).Length -lt 10000) { return $false }
  $fs = [IO.File]::OpenRead($path)
  try { $a = $fs.ReadByte(); $b = $fs.ReadByte() } finally { $fs.Close() }
  return ($a -eq 0x4D -and $b -eq 0x5A)
}
function Get-BuildDate([string]$path) {
  try {
    $b = [IO.File]::ReadAllBytes($path)
    $pe = [BitConverter]::ToInt32($b, 60)
    if ($pe -lt 0 -or $pe + 12 -gt $b.Length) { return $null }
    $ts = [BitConverter]::ToUInt32($b, $pe + 8)
    if ($ts -eq 0) { return $null }
    return ([DateTime]'1970-01-01').AddSeconds($ts)
  } catch { return $null }
}
# (5 Dec 2026, downVote: "Cannot find drive. A drive with the name 'D' does not exist" - the installer didn't start)
# Join-Path in Windows PowerShell 5.1 throws on a drive letter that isn't there; a plain .NET path join never does.
function Test-GameDir([string]$dir) {
  if (-not $dir) { return $false }
  try { return [IO.File]::Exists([IO.Path]::Combine($dir, "WoW.exe")) } catch { return $false }
}
# (1.5.0) the file is the one that was tested: its SHA-256 is the pinned one. No pin = refused too.
function Test-Pin([string]$path, [string]$want) {
  if (-not $want -or -not (Test-Path $path)) { return $false }
  return ((Get-FileHash $path -Algorithm SHA256).Hash -eq $want.ToUpper())
}
function Get-Sha([string]$path) { return (Get-FileHash $path -Algorithm SHA256).Hash }
# (2.9.0, 13 Dec 2026, user: "make sure it just finds new versions") a DLL's newest release, from its author's page.
# The tested release (Tag) only when the newest can't be read or has no file for us.
function Get-Release($d, [string]$leaf) {
  $api = if ($d.Api) { $d.Api } else { "https://api.github.com/repos/" }
  $limited = $false
  try {
    if ($script:ghLimited -and -not $d.Api) { throw "limited" }
    $rel = Invoke-RestMethod -Uri ($api + $d.Repo + "/releases/latest") -Headers $headers -TimeoutSec 30
    if (Test-RelHasFile $rel $leaf) { return $rel }
  } catch { $limited = (-not $d.Api) -and ($script:ghLimited -or (Get-Code $_) -in 403, 429) }
  if (-not $limited) {
    try { $rel = Invoke-RestMethod -Uri ($api + $d.Repo + "/releases/tags/" + [Uri]::EscapeDataString($d.Tag)) -Headers $headers -TimeoutSec 30 }
    catch { if ($d.Api -or (Get-Code $_) -notin 403, 429) { throw } }
    # (2.9.2, 15 Dec 2026) octowow.st's BlazingFast guard answers 200 with a "Just a moment please..." HTML page, not
    # the release: say so instead of "the release has no TotemCircles.dll" with an empty version
    if ($rel -is [string]) { throw "the site sent a browser check page instead of the release - try again later, or download it from its page (right-click > Open its page)" }
    if ($rel) { return $rel }
  }
  # (2.9.1, 13 Dec 2026: "couldn't reach its download site (403)" for every GitHub DLL) GitHub's API answers only 60
  # questions an hour per internet address (a shared one too); its normal release pages have no such limit
  $script:ghLimited = $true
  return (Get-WebRelease $d.Repo $leaf $d.Tag)
}
function Test-RelHasFile($rel, [string]$leaf) {
  return (@($rel.assets | Where-Object { $_.name -ieq $leaf -or ($_.name -like "*.zip" -and $_.name -notlike "*Symbol*") }).Count -gt 0)
}
function Get-Code($err) { try { return [int]$err.Exception.Response.StatusCode } catch { return 0 } }
# a GitHub release read from its web page: the newest (where /releases/latest leads), else the tested tag. No SHA-256
# there (the API's digest), so these files get the DLL check only.
function Get-WebRelease([string]$repo, [string]$leaf, [string]$tested) {
  $tag = ""
  try {
    $r = Invoke-WebRequest -Uri ("https://github.com/" + $repo + "/releases/latest") -Headers $headers -UseBasicParsing -TimeoutSec 30
    $u = [string]$r.BaseResponse.ResponseUri.AbsoluteUri
    if ($u -match '/releases/tag/([^/?#]+)') { $tag = [Uri]::UnescapeDataString($matches[1]) }
  } catch { }
  foreach ($t in @($tag, $tested)) {
    if (-not $t) { continue }
    $page = (Invoke-WebRequest -Uri ("https://github.com/" + $repo + "/releases/expanded_assets/" + [Uri]::EscapeDataString($t)) -Headers $headers -UseBasicParsing -TimeoutSec 30).Content
    $assets = @([regex]::Matches($page, 'href="(/[^"]*/releases/download/[^"]*)"') | ForEach-Object {
      $p = $_.Groups[1].Value
      [pscustomobject]@{ name = [Uri]::UnescapeDataString(($p -split '/')[-1]); browser_download_url = "https://github.com" + $p; digest = $null }
    })
    $rel = [pscustomobject]@{ tag_name = $t; name = ""; assets = $assets }
    if (Test-RelHasFile $rel $leaf) { return $rel }
  }
  throw "its release page has no $leaf"
}
# the SHA-256 a release page gives for one of its files (GitHub: digest "sha256:..."), "" when it gives none
function Get-AssetSha($a) {
  if ($a -and [string]$a.digest -match '^sha256:([0-9a-fA-F]{64})$') { return $matches[1].ToUpper() }
  return ""
}

# a DLL's page (right-click > Open its page)
function Get-Page($d) {
  if ($d.Page) { return $d.Page }
  if ($d.Repo) { return ($(if ($d.Site) { "https://" + $d.Site } else { "https://github.com/" }) + $d.Repo) }
  return ""
}
# a failed download in plain words
# (3.1.3) One file from the web into $path, a piece at a time, keeping the window alive (Invoke-WebRequest
# froze it: "Octo Installer (Not Responding)" on a 30 MB addon zip, 15 Dec 2026). With $say, a slow one tells
# how far it is every few seconds. Errors come out as the WebException itself, so Get-WebWhy still reads the code.
function Save-Url([string]$url, [string]$path, [int]$timeoutSec = 120, $say = $null, [string]$label = "") {
  try {
    $req = [Net.HttpWebRequest]::Create($url)
    $req.UserAgent = $headers["User-Agent"]
    $req.Timeout = $timeoutSec * 1000; $req.ReadWriteTimeout = $timeoutSec * 1000
    $resp = $req.GetResponse()
  } catch {
    $e = $_.Exception; while ($e.InnerException -and -not ($e -is [Net.WebException])) { $e = $e.InnerException }
    throw $e
  }
  $size = $resp.ContentLength
  $in = $resp.GetResponseStream()
  $out = New-Object IO.FileStream($path, [IO.FileMode]::Create, [IO.FileAccess]::Write)
  try {
    $buf = New-Object byte[] (256KB); $done = 0; $t0 = [DateTime]::Now; $tick = $t0; $pump = $t0
    while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
      $out.Write($buf, 0, $n); $done += $n
      $now = [DateTime]::Now
      if ($say -and ($now - $tick).TotalSeconds -ge 2) {
        $tick = $now
        $rate = $done / [Math]::Max(0.5, ($now - $t0).TotalSeconds)
        $what = $(if ($label) { $label + ": " } else { "" })
        if ($size -gt 0) { & $say ("  {0}{1:0}% ({2:0.0} of {3:0.0} MB, {4:0.0} MB/s)" -f $what, (100.0 * $done / $size), ($done / 1MB), ($size / 1MB), ($rate / 1MB)) "dim" }
        else { & $say ("  {0}{1:0.0} MB so far ({2:0.0} MB/s)" -f $what, ($done / 1MB), ($rate / 1MB)) "dim" }
      } elseif ($script:uiUp -and ($now - $pump).TotalMilliseconds -ge 50) {
        $pump = $now
        [Windows.Forms.Application]::DoEvents()
      }
    }
  } finally { $out.Close(); $in.Close(); $resp.Close() }
}
function Get-Why($err) {
  $why = $err.Exception.Message
  if ($why -match "virus|unwanted") { $why = "your antivirus blocked the download. Press 'Antivirus help' below to see how to allow it, then press Install / update again" }
  return $why.Trim()
}
# download a .zip and unpack it into $dir
function Get-Zip([string]$url, [string]$dir, [string]$sha = "") {
  $zpath = $dir + ".zip"
  Save-Url $url $zpath 120
  # (1.5.0) a plain zip file is pinned by its own SHA-256 (made-on-the-fly repository zips by their commit link)
  if ($sha -and -not (Test-Pin $zpath $sha)) { throw ("REFUSED - not the expected file (SHA-256 {0}, expected {1}). Left as it is." -f (Get-Sha $zpath), $sha) }
  Expand-Archive -Path $zpath -DestinationPath $dir -Force
  return $dir
}
function Find-Toc([string]$dir, [string]$addon) {
  if (-not $dir -or -not (Test-Path $dir)) { return $null }
  return (Get-ChildItem -Path $dir -Recurse -File -Filter ($addon + ".toc") | Select-Object -First 1)
}
function Get-TocVersion([string]$toc) {
  if (-not $toc -or -not (Test-Path $toc)) { return "" }
  $l = Get-Content $toc -ErrorAction SilentlyContinue | Where-Object { $_ -match '^\s*##\s*Version\s*:' } | Select-Object -First 1
  if ($l) { return ($l -replace '^\s*##\s*Version\s*:\s*', '').Trim() }
  return ""
}
# what of a download goes into an addon's folder: not its tests, sources or notes
function Test-AddonFile([string]$rel) {
  $parts = $rel -split '[\\/]'
  for ($i = 0; $i -lt $parts.Count - 1; $i++) {
    if ($parts[$i] -match '^(tests?|native|screenshots|.*_src|\.git.*)$') { return $false }
  }
  return ($parts[$parts.Count - 1] -notmatch '(?i)\.(dll|exe|md|c|h|sh|pem|zip)$|^SHA256SUMS|^\.git|^Makefile$')
}

# the game folder: last used, above this folder, or a usual place
$memo = Join-Path $env:APPDATA "OctoInstaller.txt"
# (2.2.1, renamed to Octo Installer) the folder remembered under the old name carries over
$oldMemo = Join-Path $env:APPDATA ("Octo" + "DLLInstaller.txt")
if (-not (Test-Path $memo) -and (Test-Path $oldMemo)) { try { Move-Item $oldMemo $memo } catch { } }
function Find-GameDir {
  if (Test-Path $memo) {
    $m = (Get-Content $memo -ErrorAction SilentlyContinue | Select-Object -First 1)
    if (Test-GameDir $m) { return $m }
  }
  $dir = [IO.Path]::GetFullPath($PSScriptRoot)
  while ($dir) {
    if (Test-GameDir $dir) { return $dir }
    $parent = [IO.Path]::GetDirectoryName($dir)
    if ($parent -eq $dir) { $dir = $null } else { $dir = $parent }
  }
  # usual places, on every drive this PC really has (C:, D:, F: ...), then the user's own folders
  $places = New-Object System.Collections.ArrayList
  $roots = @()
  try { $roots = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq "Fixed" -and $_.IsReady } | ForEach-Object { $_.RootDirectory.FullName }) } catch { }
  if ($roots.Count -eq 0) { $roots = @("C:\") }
  foreach ($r in $roots) {
    foreach ($sub in @("Games\OctoWoW", "OctoWoW", "Program Files (x86)\OctoWoW", "Program Files\OctoWoW")) { [void]$places.Add([IO.Path]::Combine($r, $sub)) }
  }
  foreach ($base in @($env:USERPROFILE)) {
    if ($base) { foreach ($sub in @("Games\OctoWoW", "Desktop\OctoWoW", "Downloads\OctoWoW")) { [void]$places.Add([IO.Path]::Combine($base, $sub)) } }
  }
  foreach ($d in $places) {
    if (Test-GameDir $d) { return $d }
  }
  return ""
}

# the addon that goes with a DLL
function Get-DllAddon($d, [string]$game) { return $d.Addon }

# what the game folder holds for one DLL, as a short line
function Get-Have($d, [string]$game) {
  if (-not (Test-GameDir $game)) { return "" }
  $target = Join-Path $game $d.File
  if ($d.Helper -and -not (Test-Path (Join-Path $game ("Interface\AddOns\" + $d.Helper))) -and -not (Test-Path $target)) { return "needs " + $d.Helper }
  $addonThere = $true
  $addon = Get-DllAddon $d $game
  if ($addon) { $addonThere = Test-Path (Join-Path $game ("Interface\AddOns\{0}\{0}.toc" -f $addon)) }
  # (16 Dec 2026, MarcoH) a DLL we keep in a sub-folder (dll\ducielperf.dll) put straight in the game folder by hand,
  # as DucielPerf's own guide says, and listed so in dlls.txt: it IS installed. Install moves it to its own place.
  $loose = $null
  if (-not (Test-Path $target) -and $d.File -match '\\') {
    $leaf = Split-Path $d.File -Leaf; $lp = Join-Path $game $leaf; $list0 = Join-Path $game "dlls.txt"
    if ((Test-Path $lp) -and (Test-Path $list0) -and @(Get-Content $list0 | Where-Object { ($_.Trim() -replace '^\.\\', '') -ieq $leaf }).Count -gt 0) { $loose = $lp }
  }
  if ($loose) { $target = $loose }
  if (-not (Test-Path $target)) { if ($addon -and $addonThere) { return "addon only" } else { return "not installed" } }
  $fv = (Get-Item $target).VersionInfo.FileVersion
  $bd = Get-BuildDate $target
  # (some builds carry a made-up date in their header, 1993 for WeirdUtils: not shown)
  $s = if ($fv) { "v" + ($fv -replace ',', '.' -replace '\s', '') } elseif ($bd -and $bd.Year -ge 2010) { "built " + $bd.ToString("d MMM yyyy") } else { "installed" }
  $list = Join-Path $game "dlls.txt"
  if ($loose) { $s += " (in the game folder)" }
  elseif ((Test-Path $list) -and -not (@(Get-Content $list | Where-Object { $_.Trim() -ieq $d.File }).Count -gt 0)) { $s += " (not in dlls.txt)" }
  if (-not $addonThere) { $s += " (no addon)" }
  return $s
}

# copy the addon that comes with a DLL into Interface\AddOns -> "changed" / "same" / "kept" / "skipped"
function Install-Addon($d, [string]$from, [string]$game, [string]$stamp, [bool]$check, $say) {
  $addon = $d.Addon
  $toc = Find-Toc $from $addon
  if (-not $toc) { & $say ("{0}: the download has no {1} addon - left as it is." -f $d.Name, $addon) "warn"; return "skipped" }
  $src = $toc.Directory.FullName
  $dst = Join-Path $game ("Interface\AddOns\" + $addon)
  $files = @(Get-ChildItem -Path $src -Recurse -File | Where-Object { Test-AddonFile ($_.FullName.Substring($src.Length + 1)) })
  $differ = @($files | Where-Object {
    $t = Join-Path $dst $_.FullName.Substring($src.Length + 1)
    (-not (Test-Path $t)) -or ((Get-FileHash $_.FullName).Hash -ne (Get-FileHash $t).Hash)
  })
  $ver = Get-TocVersion $toc.FullName
  # (Interact's says "GIT": only a number is shown)
  $label = if ($ver -match '\d') { "{0} addon {1}" -f $addon, $ver } else { "{0} addon" -f $addon }
  if ($differ.Count -eq 0) { & $say ("{0}: already this version." -f $label) "ok"; return "same" }
  $mineToc = Join-Path $dst ($addon + ".toc")
  $there = Test-Path $mineToc
  if ($there) {
    $mine = Get-TocVersion $mineToc
    $a, $b = $null, $null
    if ($ver -and $mine -and [Version]::TryParse($mine, [ref]$a) -and [Version]::TryParse($ver, [ref]$b) -and $a -gt $b) {
      & $say ("{0}: kept - your {1} is newer." -f $label, $mine) "ok"
      return "kept"
    }
  }
  if ($check) {
    & $say ("{0}: would be {1}." -f $label, $(if ($there) { "updated" } else { "installed in Interface\AddOns" })) "info"
    return "changed"
  }
  if (Test-Path $dst) {
    $bak = Join-Path $game ("DLL-backups\AddOns\{0}.{1}" -f $addon, $stamp)
    $bakDir = Split-Path $bak
    if (-not (Test-Path $bakDir)) { New-Item -ItemType Directory -Path $bakDir | Out-Null }
    Copy-Item -Path $dst -Destination $bak -Recurse -Force
  }
  try {
    foreach ($f in $files) {
      $t = Join-Path $dst $f.FullName.Substring($src.Length + 1)
      $tdir = Split-Path $t
      if (-not (Test-Path $tdir)) { New-Item -ItemType Directory -Path $tdir -Force | Out-Null }
      Copy-Item $f.FullName $t -Force
    }
  } catch { throw "Couldn't copy the $addon addon into Interface\AddOns. Close the game completely and try again." }
  & $say ("{0}: {1}." -f $label, $(if ($there) { "updated (the old one is in DLL-backups\AddOns)" } else { "installed in Interface\AddOns" })) "good"
  return "changed"
}

# files a DLL needs beside it (WowPresence's helper program and settings,
# WoWTranslate's certificate list) -> $true when one was (or would be) put in
function Install-Extras($d, [string]$from, [string]$game, [string]$temp, [string]$stamp, [bool]$check, $say) {
  $did = $false
  foreach ($x in $d.Extras) {
    $dst = Join-Path $game $x.Path
    if ($x.Keep -and (Test-Path $dst)) { continue }
    if ($x.Inside -and (Test-Pin $dst $x.Sha256)) { continue }   # (3.5.0) there already: not 19 MB again
    if ($x.Inside -and $check) { & $say ("{0}: would be {1}." -f $x.Path, $(if (Test-Path $dst) { "updated" } else { "put in the game folder" })) "info"; $did = $true; continue }
    $src = $null
    if ($x.Url) {
      $src = Join-Path $temp ([IO.Path]::GetFileName($x.Path))
      try {
        if ($x.Inside) { Get-Packed $x $src $temp $say } else { Save-Url $x.Url $src 120 }
      } catch {
        if ($_.Exception.Message -like "REFUSED*") { $script:refused++ }
        if ($x.Must) { $script:mustMissing = $true }
        & $say ("{0}: couldn't get {1} - {2}" -f $d.Name, $x.Path, (Get-Why $_)) "warn"; continue
      }
      if ($x.Text -and -not ([IO.File]::ReadAllText($src).Contains($x.Text))) {
        & $say ("{0}: the {1} download isn't what it should be - left out." -f $d.Name, $x.Path) "warn"; continue
      }
    } elseif ($from) {
      $f = Get-ChildItem -Path $from -Recurse -File | Where-Object { $_.FullName.EndsWith("\" + $x.Path, [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
      if ($f) { $src = $f.FullName }
    }
    if (-not $src) { & $say ("{0}: the download has no {1} - left as it is." -f $d.Name, $x.Path) "warn"; continue }
    # (1.5.0) programs and downloaded files: only the tested one
    if (($x.Sha256 -or $x.Url) -and -not (Test-Pin $src $x.Sha256)) {
      $script:refused++; & $say ("{0}: {1} REFUSED - not the tested file (SHA-256 {2}, expected {3}). Left as it is." -f $d.Name, $x.Path, (Get-Sha $src), $x.Sha256) "bad"; if ($x.Must) { $script:mustMissing = $true }; continue
    }
    $was = Test-Path $dst
    if ($was -and ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash)) { continue }
    if ($check) { & $say ("{0}: would be {1}." -f $x.Path, $(if ($was) { "updated" } else { "put in the game folder" })) "info"; $did = $true; continue }
    if ($was) {
      $backups = Join-Path $game "DLL-backups"
      if (-not (Test-Path $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
      Copy-Item $dst (Join-Path $backups ("{0}.{1}.bak" -f [IO.Path]::GetFileName($x.Path), $stamp)) -Force
    }
    $tdir = Split-Path $dst
    if (-not (Test-Path $tdir)) { New-Item -ItemType Directory -Path $tdir -Force | Out-Null }
    try { Copy-Item $src $dst -Force } catch { & $say ("{0}: couldn't copy {1}. Close the game (and {1}) and try again." -f $d.Name, $x.Path) "warn"; continue }
    try { Unblock-File $dst } catch { }
    & $say ("{0}: {1}." -f $x.Path, $(if ($was) { "updated (the old one is in DLL-backups)" } else { "put in the game folder" })) "good"
    $did = $true
  }
  return $did
}

# (3.5.0) one file out of a .tar.gz download, with the tar.exe Windows 10 and 11 bring
function Get-Packed($x, [string]$to, [string]$temp, $say) {
  $tar = Join-Path $env:SystemRoot "System32\tar.exe"
  if (-not (Test-Path $tar)) { throw "this Windows has no tar.exe to unpack it (Windows 10 version 1803 or newer has)" }
  $pack = Join-Path $temp "download.tar.gz"
  $dir = Join-Path $temp ("unpacked-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
  Save-Url $x.Url $pack 120 $say ([IO.Path]::GetFileName($x.Url))
  if (-not (Test-Pin $pack $x.PackSha256)) { throw ("REFUSED - not the expected file (SHA-256 {0}, expected {1})." -f (Get-Sha $pack), $x.PackSha256) }
  New-Item -ItemType Directory -Path $dir | Out-Null
  & $tar -xf $pack -C $dir $x.Inside
  $f = Join-Path $dir ($x.Inside -replace '/', '\')
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $f)) { throw "it could not be unpacked" }
  Copy-Item $f $to -Force
}

# install / update one DLL; $say writes a line to the log -> "changed" / "same" / "kept" / "skipped"
function Install-One($d, [string]$game, [System.Collections.ArrayList]$lines, [string]$temp, [string]$stamp, [bool]$check, $say) {
  $name, $file = $d.Name, $d.File
  # (DucielPerf: File = dll\ducielperf.dll - the download is named by the leaf, the game folder gets the sub-folder)
  $leaf = Split-Path $file -Leaf
  $got = Join-Path $temp $leaf
  $pkg = $null         # the unpacked download, for an addon or files that come with the DLL
  $byVersion = $true   # the release's number is the DLL's (not for repository downloads / plain links)
  $inside = $true
  $tag = ""; $hostSha = ""
  $script:mustMissing = $false
  if ($d.Local) {
    $tag, $byVersion = $d.Tag, $false
    $src = Join-Path $PSScriptRoot $d.Local
    if (-not (Test-Path $src)) { & $say ("{0}: {1} is not next to the installer - skipped. Download the Octo Installer again (your antivirus may have taken it)." -f $name, $d.Local) "warn"; return "skipped" }
    Copy-Item $src $got -Force
  } elseif ($d.Url) {
    $tag, $byVersion = $d.Tag, $false
    try { Save-Url $d.Url $got 120 }
    catch { & $say ("{0}: skipped - {1}" -f $name, (Get-Why $_)) "warn"; return "skipped" }
  } elseif ($d.Archive) {
    $tag, $byVersion = $d.Tag, $false
    try { $pkg = @(Get-Zip $d.Archive (Join-Path $temp $name))[-1] }
    catch { & $say ("{0}: skipped - {1}" -f $name, (Get-Why $_)) "warn"; return "skipped" }
    $inside = Get-ChildItem -Path $pkg -Recurse -Filter $leaf | Select-Object -First 1
    if ($inside) { Copy-Item $inside.FullName $got -Force }
  } else {
    try {
      # (2.9.0) the author's newest release; the tested one (Tag) only when the newest can't be read
      $rel = Get-Release $d $leaf
    } catch {
      & $say ("{0}: couldn't reach its download page ({1}). Check your internet and try again." -f $name, $_.Exception.Message) "warn"
      return "skipped"
    }
    $tag = $rel.tag_name
    if ($tag -notmatch '\d' -and $rel.name) { $tag = ($rel.name -replace ("^" + $name + "\s*"), "") }
    $asset = $rel.assets | Where-Object { $_.name -ieq $leaf } | Select-Object -First 1
    $zip = $null
    if (-not $asset) { $zip = $rel.assets | Where-Object { $_.name -like "*.zip" -and $_.name -notlike "*Symbol*" } | Select-Object -First 1 }
    if (-not $asset -and -not $zip) { & $say ("{0} {1}: the release has no {2} - left as it is." -f $name, $tag, $file) "warn"; return "skipped" }
    $hostSha = Get-AssetSha $(if ($asset) { $asset } else { $zip })
    try {
      if ($asset) {
        Save-Url $asset.browser_download_url $got 120
      } else {
        $pkg = @(Get-Zip $zip.browser_download_url (Join-Path $temp $name) $hostSha)[-1]
        $hostSha = ""   # (the zip was checked; the DLL inside has no hash of its own on the page)
        $inside = Get-ChildItem -Path $pkg -Recurse -Filter $leaf | Select-Object -First 1
        if ($inside) { Copy-Item $inside.FullName $got -Force }
      }
    } catch {
      & $say ("{0} {1}: skipped - {2}" -f $name, $tag, (Get-Why $_)) "warn"
      return "skipped"
    }
  }
  $label = ("{0} {1}" -f $name, $tag).Trim()
  if (-not $inside) { & $say ("{0}: the download has no {1} - left as it is." -f $label, $file) "warn"; return "skipped" }
  if (-not (Test-Dll $got)) { & $say ("{0}: the download is not a DLL - left as it is." -f $label) "warn"; return "skipped" }
  # (1.5.0) the exact file that was tested, or nothing. (2.5.0) Your own DLLs (Own) have no pin: you picked the
  # link. Their SHA-256 is shown when it changes and kept in OctoInstaller-dlls.json.
  $script:gotSha = Get-Sha $got
  if ($d.Own) {
    if ($d.Sha256 -ne $script:gotSha) { & $say ("{0}: SHA-256 {1}{2} - your own link, not checked by us." -f $label, $script:gotSha, $(if ($d.Sha256) { " (a new file since last time)" } else { "" })) "dim" }
  } elseif ($d.Url -or $d.Archive -or $d.Local) {
    # plain links and repository downloads are one commit: still only the tested file
    if (-not (Test-Pin $got $d.Sha256)) {
      $script:refused++; & $say ("{0}: REFUSED - the download is not the tested file (SHA-256 {1}, expected {2}). Left as it is." -f $label, (Get-Sha $got), $d.Sha256) "bad"
      return "skipped"
    }
  } elseif ($hostSha -and $hostSha -ne $script:gotSha) {
    # (2.9.0) a release: the file must be the one its author put up (GitHub gives each file's SHA-256)
    $script:refused++; & $say ("{0}: REFUSED - the download is not the file on the release page (SHA-256 {1}, the page says {2}). Left as it is." -f $label, $script:gotSha, $hostSha) "bad"
    return "skipped"
  } elseif (-not (Test-Pin $got $d.Sha256)) {
    & $say ("{0}: newer than the one we tested ({1}) - SHA-256 {2}{3}." -f $label, $d.Tag, $script:gotSha, $(if ($hostSha) { ", the same as on its release page" } else { "" })) "dim"
  }

  $target = Join-Path $game $file
  $same = (Test-Path $target) -and ((Get-FileHash $got).Hash -eq (Get-FileHash $target).Hash)
  $listed = @($lines | Where-Object { $_.Trim() -ieq $file }).Count -gt 0
  $mine = ""
  if (-not $same -and (Test-Path $target)) {
    $fv = (Get-Item $target).VersionInfo.FileVersion
    $rv = ($tag -replace '^[vV]', '')
    $a, $b = $null, $null
    if ($byVersion -and [Version]::TryParse(($fv -replace ',', '.' -replace '\s', ''), [ref]$a) -and [Version]::TryParse($rv, [ref]$b)) {
      if ($a -ge $b) { $mine = "your $fv is the same or newer" }
    } else {
      $have, $new = (Get-BuildDate $target), (Get-BuildDate $got)
      if ($have -and $new -and $have -gt $new) { $mine = "yours is a newer build (" + $have.ToString("d MMM yyyy") + ")" }
    }
  }
  $result = "same"
  if ($mine -ne "") {
    & $say ("{0}: kept - {1}." -f $label, $mine) "ok"
    $result = "kept"
  } elseif ($same) {
    & $say ("{0}: already this version." -f $label) "ok"
  } elseif ($check) {
    & $say ("{0}: would be {1}." -f $label, $(if (Test-Path $target) { "updated" } else { "installed" })) "info"
    $result = "changed"
  } else {
    $backups = Join-Path $game "DLL-backups"
    $bak = $null
    if (Test-Path $target) {
      if (-not (Test-Path $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
      $bak = Join-Path $backups ("{0}.{1}.bak" -f $leaf, $stamp)
      Copy-Item $target $bak -Force
    }
    $dir = Split-Path $target -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    try { Copy-Item $got $target -Force } catch { throw "Couldn't copy $file into the game folder. Close the game completely and try again." }
    try { Unblock-File $target } catch { }
    & $say ("{0}: {1}." -f $label, $(if ($bak) { "updated (the old one is in DLL-backups)" } else { "installed" })) "good"
    $result = "changed"
  }
  if (-not $listed) {
    if ($check) { & $say ("{0}: would be added to dlls.txt." -f $file) "info" }
    else { [void]$lines.Add($file); & $say ("{0}: added to dlls.txt." -f $file) "good" }
    $script:listChanged = $true
  }
  if (Get-DllAddon $d $game) {
    $from = $pkg
    if ($d.AddonZip) {
      try { $from = @(Get-Zip $d.AddonZip (Join-Path $temp ($name + "-addon")) $d.AddonSha256)[-1] }
      catch {
        if ($_.Exception.Message -like "REFUSED*") { $script:refused++; & $say ("{0} addon: {1}" -f $d.Addon, $_.Exception.Message) "bad" }
        else { & $say ("{0} addon: skipped - {1}" -f $d.Addon, (Get-Why $_)) "warn" }
        $from = $null
      }
    }
    if ($from) {
      $r = @(Install-Addon $d $from $game $stamp $check $say)
      if ($r.Count -gt 0 -and $r[$r.Count - 1] -eq "changed") { $result = "changed" }
    }
  }
  if ($d.Extras) {
    $r = @(Install-Extras $d $pkg $game $temp $stamp $check $say)
    if ($r.Count -gt 0 -and $r[$r.Count - 1] -eq $true) { $result = "changed" }
    if ($script:mustMissing) { return "skipped" }
  }
  if ($d.Hint -and -not $check) { & $say ("{0}: {1}" -f $name, $d.Hint) "dim" }
  if ($d.Remind -and -not $check) {
    $rf = Join-Path $game $d.Remind.File
    $txt = if (Test-Path $rf) { ([IO.File]::ReadAllText($rf)).Trim() } else { "" }
    if ($txt -notmatch $d.Remind.Ok) { & $say ("{0}: {1}" -f $name, $d.Remind.Text) "warn" }
  }
  return $result
}

# a DLL that one of our addons brings, put in by that addon's own installer
# (DmorphOcto's tools\install_helper.ps1 puts DmorphHelper.dll after
# VanillaHelpers.dll in dlls.txt and turns on the HD skin a ported pack needs).
# Run after dlls.txt is written, so the line it adds stays.
function Install-Helper($d, [string]$game, [string]$stamp, [bool]$check, $say) {
  $adir = Join-Path $game ("Interface\AddOns\" + $d.Helper)
  $src = Join-Path $adir $d.Source
  $script = Join-Path $adir $d.Script
  if (-not (Test-Path $src) -or -not (Test-Path $script)) {
    & $say ("{0}: the {1} addon isn't in this game folder - skipped (it comes with {1})." -f $d.Name, $d.Helper) "dim"
    return "skipped"
  }
  $file = $d.File
  $target = Join-Path $game $file
  $list = Join-Path $game "dlls.txt"
  $listed = (Test-Path $list) -and (@(Get-Content $list | Where-Object { $_.Trim() -ieq $file }).Count -gt 0)
  $same = (Test-Path $target) -and ((Get-FileHash $src).Hash -eq (Get-FileHash $target).Hash)
  $ver = Get-TocVersion (Join-Path $adir ($d.Helper + ".toc"))
  $label = if ($ver) { "{0} (from {1} {2})" -f $d.Name, $d.Helper, $ver } else { $d.Name }
  if ($same -and $listed) { & $say ("{0}: already this version." -f $label) "ok"; return "same" }
  if (-not $same -and (Test-Path $target)) {
    $have, $new = (Get-BuildDate $target), (Get-BuildDate $src)
    if ($have -and $new -and $have -gt $new) { & $say ("{0}: kept - yours is a newer build ({1})." -f $label, $have.ToString("d MMM yyyy")) "ok"; return "kept" }
  }
  if ($check) {
    & $say ("{0}: would be {1} by {2}'s own installer." -f $label, $(if (Test-Path $target) { "updated" } else { "installed" }), $d.Helper) "info"
    return "changed"
  }
  $was = Test-Path $target
  if ($was -and -not $same) {
    $backups = Join-Path $game "DLL-backups"
    if (-not (Test-Path $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
    Copy-Item $target (Join-Path $backups ("{0}.{1}.bak" -f $file, $stamp)) -Force
  }
  $out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -GameDir $game)
  $ok = ($LASTEXITCODE -eq 0)
  foreach ($l in $out) {
    $t = ([string]$l).Trim()
    if ($t -match '^(Copied|Added|Turned|warning|Not done)') { & $say ("  " + $t) $(if ($ok) { "dim" } else { "warn" }) }
  }
  if (-not $ok) { & $say ("{0}: not done - see the line above." -f $label) "warn"; return "skipped" }
  & $say ("{0}: {1} by {2}'s own installer." -f $label, $(if ($was -and -not $same) { "updated (the old one is in DLL-backups)" } elseif ($was) { "added to dlls.txt" } else { "installed" }), $d.Helper) "good"
  return "changed"
}

# ------------------------------------------------------------------ a fresh install (1.2.0)
# (18 Nov 2026, user: a friend's fresh install "had issues getting the dlls to work and getting the link
# working in launcher".) VanillaFixes (hannesmann/vanillafixes) is what loads dlls.txt: OctoLauncher starts
# the game through VanillaFixes.exe + VfPatcher.dll when its vanillaFixes mod is on. Only those two files
# are taken from its release - never its d3d9.dll / dxvk.conf (OctoLauncher's DXVK is newer).
# (the -dxvk zip: on our test PC Windows Defender blocked the plain zip's extra DLL and the whole unpack with
# it; only the two files are ever taken out of the zip, nothing else is unpacked)
# (1.5.0) pinned: always this release (also OctoLauncher's), and each file must be the tested one
$VFPINNED = "https://github.com/hannesmann/vanillafixes/releases/download/v1.5.3/vanillafixes-1.5.3-dxvk.zip"
$VFSHA = @{ "VanillaFixes.exe" = "228D7BB5E3B5B0C2062D6C5F40C38C2A173E4C80D8A5D9E4077BE800431B48A3"
            "VfPatcher.dll"    = "F283B6B5AD8042E7995EFF9768C150042DD47DE6E5F00FFE530D2E67743DF81D" }
function Install-VanillaFixes([string]$game, [string]$temp, [bool]$check, $say) {
  $missing = @("VanillaFixes.exe", "VfPatcher.dll" | Where-Object { -not (Test-Path (Join-Path $game $_)) })
  if ($missing.Count -eq 0) { & $say "VanillaFixes: there (it is what loads dlls.txt; OctoLauncher keeps it up to date)." "ok"; return $false }
  if ($check) { & $say ("VanillaFixes: missing ({0}) - would be installed." -f ($missing -join ", ")) "info"; return $true }
  & $say "Getting VanillaFixes (it loads the DLLs in dlls.txt)..." "dim"
  $url = $VFPINNED
  $zpath = Join-Path $temp "vanillafixes.zip"
  try { Save-Url $url $zpath 120 }
  catch { & $say ("VanillaFixes: not done - " + (Get-Why $_)) "bad"; return $false }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip = $null
  try {
    $zip = [IO.Compression.ZipFile]::OpenRead($zpath)
    foreach ($f in $missing) {
      $e = $zip.Entries | Where-Object { $_.Name -ieq $f } | Select-Object -First 1
      if (-not $e) { & $say ("VanillaFixes: {0} was not in the download." -f $f) "bad"; return $false }
      $x = Join-Path $temp $f
      [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $x, $true)
      if (-not (Test-Pin $x $VFSHA[$f])) {
        $script:refused++; & $say ("VanillaFixes: {0} REFUSED - not the tested file (SHA-256 {1}, expected {2}). Not installed." -f $f, (Get-Sha $x), $VFSHA[$f]) "bad"
        return $false
      }
      $t = Join-Path $game $f
      Copy-Item $x $t -Force
      try { Unblock-File $t } catch { }
    }
  } catch {
    & $say ("VanillaFixes: not done - " + (Get-Why $_)) "bad"
    return $false
  } finally {
    if ($zip) { $zip.Dispose() }
  }
  & $say "VanillaFixes: installed. In OctoLauncher turn its vanillaFixes mod on, so the game starts through it." "good"
  return $true
}

# the DLLs OctoLauncher itself puts in (kept in a new dlls.txt when they are in the folder)
$LAUNCHERDLLS = @("VanillaHelpers.dll", "nampower.dll", "UnitXP_SP3.dll", "VanillaMultiMonitorFix.dll", "transmogfix.dll", "ClassicAPI.dll")
function New-DllList([string]$game) {
  $lines = New-Object System.Collections.ArrayList
  [void]$lines.Add("# DLLs VanillaFixes loads (made by the Octo Installer; OctoLauncher adds its own mods here too)")
  foreach ($f in $LAUNCHERDLLS) { if (Test-Path (Join-Path $game $f)) { [void]$lines.Add($f) } }
  return ,$lines
}

# (3.5.3, 22 Dec 2026: "why is octo installer not putting it in") It did. OctoLauncher takes a line of ITS OWN mods out of
# dlls.txt again when that mod is off in the launcher (when it opens, and on Play), and a new launcher has them all off.
# So: look in its settings, and with your yes switch those mods on there.
$LAUNCHERMODS = [ordered]@{ "vanillafixes" = "vanillaFixes"; "vanillahelpers.dll" = "vanillaHelpers"; "nampower.dll" = "nampower"; "unitxp_sp3.dll" = "unitXp" }
$LAUNCHERSETTINGS = @((Join-Path $env:APPDATA "octo-launcher\settings.json"), (Join-Path $env:APPDATA "octo-launcher-ptr\settings.json"))
# The launcher mods that are off for this game folder, of the DLL files named: @{ File = settings.json; Mods = ids }, or nothing.
function Get-LauncherOff([string]$game, [string[]]$files) {
  $want = @($LAUNCHERMODS.Keys | Where-Object { $_ -eq "vanillafixes" -or $files -contains $_ } | ForEach-Object { $LAUNCHERMODS[$_] })
  if ($want.Count -lt 2) { return }   # none of the launcher's own DLLs picked
  $here = [IO.Path]::GetFullPath($game).TrimEnd("\")
  foreach ($f in $LAUNCHERSETTINGS) {
    try {
      if (-not (Test-Path -LiteralPath $f)) { continue }
      $j = [IO.File]::ReadAllText($f) | ConvertFrom-Json
      if (-not $j.clientDir -or [IO.Path]::GetFullPath([string]$j.clientDir).TrimEnd("\") -ine $here) { continue }
      $off = @($want | Where-Object { $j.mods.$_ -and $j.mods.$_.enabled -eq $false })
      if ($off.Count) { [pscustomobject]@{ File = $f; Mods = $off } }
    } catch { }
  }
}
function Test-LauncherRunning { return @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like "OctoLauncher*" }).Count -gt 0 }
# Switches those mods on: only their "enabled" word changes, the old file is kept beside it. The launcher must be closed
# (it writes its settings from memory).
function Set-LauncherOn($off) {
  $t = [IO.File]::ReadAllText($off.File)
  $at = $t.IndexOf('"mods"')
  if ($at -lt 0) { throw "the launcher's settings look different than expected" }
  foreach ($m in $off.Mods) {
    $x = (New-Object Text.RegularExpressions.Regex('"' + $m + '"\s*:\s*\{[^{}]*?"enabled"\s*:\s*(false)')).Match($t, $at)
    if (-not $x.Success) { throw "the launcher's settings look different than expected" }
    $t = $t.Substring(0, $x.Groups[1].Index) + "true" + $t.Substring($x.Groups[1].Index + 5)
  }
  $j = $t | ConvertFrom-Json
  foreach ($m in $off.Mods) { if ($j.mods.$m.enabled -ne $true) { throw "the launcher's settings look different than expected" } }
  Copy-Item -LiteralPath $off.File ($off.File + ".octoinstaller-backup") -Force
  [IO.File]::WriteAllText($off.File, $t, (New-Object Text.UTF8Encoding($false)))
}
# After an install. $ask: a block that gets the question and answers $true / $false; none = only say it.
function Resolve-Launcher([string]$game, [string[]]$files, $say, $ask) {
  foreach ($off in @(Get-LauncherOff $game $files)) {
    $names = $off.Mods -join ", "
    $how = "In OctoLauncher open Mods, switch on {0} and press Apply." -f $names
    $why = "OctoLauncher has these mods switched off: {0}. While they are off it takes them out of dlls.txt again when you press Play." -f $names
    if (-not $ask -or -not (& $ask ($why + "`n`nSwitch them on in OctoLauncher now?"))) { & $say ($why + " " + $how) "bad"; continue }
    if (Test-LauncherRunning) { [void](& $ask "OctoLauncher is still open. Close it completely (also its icon next to the clock), then press Yes.") }
    if (Test-LauncherRunning) { & $say ("OctoLauncher is still open, so nothing was switched on. " + $how) "bad"; continue }
    try { Set-LauncherOn $off; & $say ("Switched on in OctoLauncher: {0}. It now keeps them in dlls.txt." -f $names) "good" }
    catch { & $say ("Could not switch them on ({0}). {1}" -f $_.Exception.Message, $how) "bad" }
  }
}

# VanillaFixes asks you to confirm whenever the list of DLLs changes. OctoLauncher writes dlls.txt.cache
# (each DLL's full path, one a line) after it changes dlls.txt, so it does not ask about its own changes;
# this does the same after ours.
# A DLL we keep in a sub-folder (File = "dll\ducielperf.dll") listed again under another path ("ducielperf.dll", a copy
# put in by hand): those extra lines. Picked or not, once its own line is in dlls.txt. Returns @{ Found = @(@{ Name; Extra; Own }); Lines = the list without them }.
# (An object, not an array: PowerShell would unroll an array of lists.)
function Remove-DoubleLines($picked, $lines) {
  $found = New-Object System.Collections.ArrayList
  $drop = @{}
  foreach ($d in @($picked | Where-Object { $_.File -and $_.File -match '\\' })) {
    $own = $d.File.ToLower()
    $leaf = $own -replace '^.*\\', ''
    # (only when its own line is there: never leave the DLL with no line at all)
    if (@($lines | Where-Object { ($_.Trim() -replace '/', '\').ToLower() -eq $own }).Count -eq 0) { continue }
    foreach ($l in $lines) {
      $t = ($l.Trim() -replace '/', '\').ToLower() -replace '^\.\\', ''
      if ($t -and $t -ne $own -and ($t -replace '^.*\\', '') -eq $leaf -and -not $drop.ContainsKey($l)) {
        $drop[$l] = $true
        [void]$found.Add(@{ Name = $d.Name; Extra = $l.Trim(); Own = $d.File })
      }
    }
  }
  $keep = New-Object System.Collections.ArrayList
  foreach ($l in $lines) { if (-not $drop.ContainsKey($l)) { [void]$keep.Add($l) } }
  return New-Object PSObject -Property @{ Found = $found; Lines = $keep }
}

function Write-DllCache([string]$game) {
  $names = @(Get-Content (Join-Path $game "dlls.txt") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") })
  $cache = Join-Path $game "dlls.txt.cache"
  if ($names.Count -eq 0) { Remove-Item $cache -ErrorAction SilentlyContinue; return }
  $body = ($names | ForEach-Object { if ([IO.Path]::IsPathRooted($_)) { $_ } else { Join-Path $game $_ } }) -join "`r`n"
  [IO.File]::WriteAllText($cache, $body)
}

# antivirus programs often delete a DLL a moment after it is copied in: every file this run looked after
# (the ticked DLLs that are in dlls.txt, and VanillaFixes) that is not in the folder any more is named
function Test-Removed([string]$game, $files, $say) {
  Start-Sleep -Milliseconds 1500
  $listed = @(Get-Content (Join-Path $game "dlls.txt") | ForEach-Object { $_.Trim().ToLower() })
  $gone = @()
  foreach ($f in $files) {
    if ($listed -contains $f.ToLower() -and -not (Test-Path (Join-Path $game $f))) { $gone += $f }
  }
  foreach ($f in @("VanillaFixes.exe", "VfPatcher.dll")) { if (-not (Test-Path (Join-Path $game $f))) { $gone += $f } }
  if ($gone.Count -gt 0) {
    & $say ("Missing from the game folder: {0}. Your antivirus most likely removed them - press Antivirus help below, restore them (or use OctoLauncher's Restore blocked files), then press Install / update again." -f ($gone -join ", ")) "bad"
  }
  return $gone.Count
}

# (1.3.0) a "Play OctoWoW" desktop shortcut that starts the game through VanillaFixes.exe (it finds WoW.exe in
# its own folder - nothing has to be dragged onto it). Starting WoW.exe itself loads no DLLs.
# $script:DESKTOP can be set for tests. Returns $true when it made or fixed the shortcut.
# (2.7.0, 6 Dec 2026, user: raid marks over heads must follow the set picked in UpsiUI's menu) the shortcut runs
# <game>\Play OctoWoW.cmd: UpsiUI's tools\Sync-RaidMarks.ps1 first (puts the picked set in as Data\patch-!.mpq - the
# game reads Data only when it starts), then VanillaFixes.exe. Without UpsiUI it just starts the game.
$PLAYCMD = @'
@echo off
rem Octo Installer: starts OctoWoW. UpsiUI's raid marks over heads follow the set picked in its menu first.
set "UPSI=%~dp0Interface\AddOns\UpsiUI\tools\Sync-RaidMarks.ps1"
if not exist "%UPSI%" set "UPSI=%~dp0Interface\AddOns\pfUI\tools\Sync-RaidMarks.ps1"
if exist "%UPSI%" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%UPSI%" -Quiet
start "" "%~dp0VanillaFixes.exe"
'@
function New-PlayShortcut([string]$game, [bool]$check, $say) {
  $vf = Join-Path $game "VanillaFixes.exe"
  if (-not (Test-Path $vf)) { return $false }
  $desk = $script:DESKTOP
  if (-not $desk) { $desk = [Environment]::GetFolderPath("Desktop") }
  if (-not $desk -or -not (Test-Path $desk)) { return $false }
  $lnk = Join-Path $desk "Play OctoWoW.lnk"
  $cmd = Join-Path $game "Play OctoWoW.cmd"
  $cmdText = $PLAYCMD.Replace("`r`n", "`n").Replace("`n", "`r`n")
  $cmdOk = (Test-Path -LiteralPath $cmd) -and ([IO.File]::ReadAllText($cmd) -eq $cmdText)
  $sh = New-Object -ComObject WScript.Shell
  if ((Test-Path $lnk) -and $cmdOk) {
    $old = $sh.CreateShortcut($lnk)
    if ($old.TargetPath -ieq $cmd) { return $false }
  }
  if ($check) { & $say "Desktop shortcut ""Play OctoWoW"" (puts UpsiUI's picked raid marks in, then starts the game through VanillaFixes): would be made." "info"; return $false }
  [IO.File]::WriteAllText($cmd, $cmdText)
  $s = $sh.CreateShortcut($lnk)
  $s.TargetPath = $cmd
  $s.WindowStyle = 7
  $s.WorkingDirectory = $game
  $wow = Join-Path $game "WoW.exe"
  if (Test-Path $wow) { $s.IconLocation = "$wow,0" }
  $s.Description = "Starts OctoWoW through VanillaFixes, so the DLLs in dlls.txt load"
  $s.Save()
  & $say "Desktop shortcut ""Play OctoWoW"" made: it starts the game through VanillaFixes, so your DLLs load." "good"
  return $true
}

# (1.6.0, 26 Nov 2026) the white-textures-then-#132 crash inside DXVK's d3d9.dll (WoW 0x5A10A0 -> d3d9 +0x2FD4D,
# memcpy from NULL), seen by three players on NVIDIA and AMD: DXVK unmaps 32-bit managed textures past
# d3d9.textureMemory (100 MB) and a remap fails. d3d9.textureMemory = 0 never unmaps them (Wolfahrt: no crash since).
# Only when DXVK's d3d9.dll is in the game folder; other lines in dxvk.conf are kept; backup once as .pfui-backup.
$DXVKFIX = "d3d9.textureMemory = 0"
function Set-DxvkConf([string]$game, [bool]$check, $say) {
  # (3.5.0: the second DXVK, dxvk3\d3d9.dll, reads the same file)
  if (-not (Test-Path (Join-Path $game "d3d9.dll")) -and -not (Test-Path (Join-Path $game "dxvk3\d3d9.dll"))) { return $false }
  $conf = Join-Path $game "dxvk.conf"
  $lines = New-Object System.Collections.ArrayList
  if (Test-Path $conf) { foreach ($l in [IO.File]::ReadAllLines($conf)) { [void]$lines.Add($l) } }
  $found = $false
  $right = $false
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*d3d9\.textureMemory\s*=\s*(\S*)') {
      if ($found) { $lines[$i] = "# " + $lines[$i]; continue }
      $found = $true
      if ($Matches[1] -eq "0") { $right = $true } else { $lines[$i] = $DXVKFIX }
    }
  }
  if ($right) { return $false }
  if (-not $found) {
    [void]$lines.Add("# (Octo Installer) keep every texture mapped: stops the white textures + error #132 crash")
    [void]$lines.Add($DXVKFIX)
  }
  if ($check) { & $say "dxvk.conf: would get $DXVKFIX (stops the white textures + #132 crash)." "info"; return $false }
  if ((Test-Path $conf) -and -not (Test-Path "$conf.pfui-backup")) { Copy-Item $conf "$conf.pfui-backup" }
  [IO.File]::WriteAllLines($conf, [string[]]$lines.ToArray())
  & $say "dxvk.conf: $DXVKFIX set - stops the white textures followed by error #132 that DXVK can cause." "good"
  return $true
}

# (2.6.0, 6 Dec 2026, user: the mark over a head is "the wrong picture" with nameplates off.) The game draws that
# raid mark itself from Interface\TargetingFrame\UI-RaidTargetingIcons.blp (only patch.MPQ has it), so UpsiUI's
# Art page can't reach it. installer\RaidMarks.mpq holds UpsiUI's Relics marks as that file (made by pfUI's
# tools\MakeMarkMpq); it goes in as Data\patch-!.mpq (a symbol name: loads before the letter patches, so it never
# hides anything of theirs). Pinned by SHA-256; a patch-!.mpq that isn't one of ours is left alone. Deleting the
# file gives the game's own marks back. The game reads Data only when it starts.
$MARKSMPQ = "patch-!.mpq"
$MARKSSHA = "A5651211D20D69267223FA35332966DA827F03147F461BFE9152A981C6695BEA"
$MARKSOLD = @()   # earlier shipped versions' hashes (replaced without asking)
function Install-RaidMarks([string]$game, [bool]$check, $say) {
  # (2.7.0) with UpsiUI 1.4.25+ in the game: its own Sync-RaidMarks.ps1 puts in the set picked in its menu
  $sync = Join-Path $game "Interface\AddOns\UpsiUI\tools\Sync-RaidMarks.ps1"
  if (-not (Test-Path -LiteralPath $sync)) { $sync = Join-Path $game "Interface\AddOns\pfUI\tools\Sync-RaidMarks.ps1" }
  if (Test-Path -LiteralPath $sync) {
    $a = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $sync, "-GameDir", $game)
    if ($check) { $a += "-Check" }
    $lines = @(& powershell @a 2>&1 | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
    foreach ($l in $lines) { & $say $l $(if ($l -match "isn't ours|missing|skipped") { "warn" } elseif ($l -match "put in|taken out") { "good" } else { "info" }) }
    return [bool]($lines | Where-Object { $_ -match "put in \(|taken out," -and $_ -notmatch "would" })
  }
  $src = Join-Path $PSScriptRoot "RaidMarks.mpq"
  if (-not (Test-Path $src)) { & $say "Raid marks over heads: RaidMarks.mpq is not next to the installer - skipped." "dim"; return $false }
  if ((Get-Sha $src) -ne $MARKSSHA) { $script:refused++; & $say "Raid marks over heads: RaidMarks.mpq is not the tested file - REFUSED, not put in." "bad"; return $false }
  $data = Join-Path $game "Data"
  if (-not (Test-Path $data)) { & $say "Raid marks over heads: no Data folder in the game folder - skipped." "dim"; return $false }
  $dst = Join-Path $data $MARKSMPQ
  if (Test-Path -LiteralPath $dst) {
    $have = Get-Sha $dst
    if ($have -eq $MARKSSHA) { return $false }
    if ($MARKSOLD -notcontains $have) {
      & $say "Raid marks over heads: Data\$MARKSMPQ is there but isn't ours - left alone (UpsiUI's marks over heads not put in)." "warn"
      return $false
    }
  }
  if ($check) { & $say "Raid marks over heads: UpsiUI's marks (Data\$MARKSMPQ) would be put in, so they show without nameplates too." "info"; return $false }
  Copy-Item -LiteralPath $src -Destination $dst -Force
  & $say "Raid marks over heads: UpsiUI's marks put in (Data\$MARKSMPQ) - the game shows them from its next start. Delete that file to get the game's own marks back." "good"
  return $true
}

# ------------------------------------------------------------------ PC report for UpsiUI (2.3.0)
# (5 Dec 2026, user: "recommended PC setup for the best FPS in the performance tab ... it detects your gfx card and if
# you are on windows or not ... tell them if it detects a wrong setting".) The game's Lua can't see the graphics card or
# Windows, so this writes what it finds as a tiny addon, Interface\AddOns\OctoPC (global OCTO_PC), and UpsiUI's
# Settings > Performance > "Best FPS for your PC" reads it. Written whenever the window opens on a game folder, after
# Install / update, at the Windows-start update check, and with -PcReport. Nothing is changed on the PC; it only reads.
$PCPOWER = @{ "381b4222-f694-41f0-9685-ff5bb260df2e" = "balanced"; "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" = "high";
  "e9a42b02-d5df-448d-aa00-03f14749eb61" = "ultimate"; "a1841308-3803-4c41-a3e1-7dd8ec7e4b85" = "saver" }
function ConvertTo-LuaString($v) {
  $s = [string]$v
  $s = $s.Replace('\', '\\').Replace('"', '\"') -replace "[\r\n]+", " "
  return '"' + $s.Trim() + '"'
}
function Get-RegValue([string]$path, [string]$name) {
  try { $k = Get-ItemProperty -Path $path -Name $name -ErrorAction Stop; return $k.$name } catch { return $null }
}
function Get-MaxRefresh {
  # the fastest rate Windows offers for the main screen at its current size (EnumDisplaySettings)
  try {
    if (-not ("Octo.Modes" -as [type])) {
      Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Octo {
  public static class Modes {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
    public struct DEVMODE {
      [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
      public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
      public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
      public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
      [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
      public short dmLogPixels;
      public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency, dmICMMethod, dmICMIntent,
        dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
    // { current Hz, width, height, fastest Hz at that size }
    public static int[] Get() {
      DEVMODE c = new DEVMODE(); c.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
      if (!EnumDisplaySettings(null, -1, ref c)) return null;
      int best = c.dmDisplayFrequency;
      for (int i = 0; i < 4000; i++) {
        DEVMODE m = new DEVMODE(); m.dmSize = c.dmSize;
        if (!EnumDisplaySettings(null, i, ref m)) break;
        if (m.dmPelsWidth == c.dmPelsWidth && m.dmPelsHeight == c.dmPelsHeight && m.dmDisplayFrequency > best) best = m.dmDisplayFrequency;
      }
      return new int[] { c.dmDisplayFrequency, c.dmPelsWidth, c.dmPelsHeight, best };
    }
  }
}
'@
    }
    return [Octo.Modes]::Get()
  } catch { return $null }
}
function Write-PcReport([string]$game) {
  if (-not (Test-GameDir $game)) { return $false }
  $pcOut = New-Object System.Collections.ArrayList
  function Put([string]$k, $v) { if ($null -ne $v -and "$v" -ne "") { [void]$pcOut.Add(("  {0} = {1}," -f $k, $(if ($v -is [bool]) { "$v".ToLower() } elseif ($v -is [int] -or $v -is [long] -or $v -is [double]) { [string]$v } else { ConvertTo-LuaString $v }))) } }
  Put "made" ([int][double]::Parse((Get-Date -UFormat %s), [Globalization.CultureInfo]::InvariantCulture))
  Put "by" ("Octo Installer " + $VERSION)
  Put "os" "Windows"
  try {
    $os = Get-CimInstance Win32_OperatingSystem
    Put "osname" $os.Caption
    Put "build" ([int]$os.BuildNumber)
    Put "ram" ([int][math]::Round($os.TotalVisibleMemorySize / 1MB))
  } catch { }
  try {
    $cpu = @(Get-CimInstance Win32_Processor)[0]
    Put "cpu" $cpu.Name
    Put "cores" ([int]$cpu.NumberOfCores)
    Put "threads" ([int]$cpu.NumberOfLogicalProcessors)
  } catch { }
  # graphics cards: name, maker, driver version and date, memory (the registry's 64-bit size; WMI stops at 4 GB)
  $mem = @{}
  try {
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction Stop | ForEach-Object {
      $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
      if ($p -and $p.DriverDesc -and $p."HardwareInformation.qwMemorySize") { $mem[$p.DriverDesc] = [long]$p."HardwareInformation.qwMemorySize" }
    }
  } catch { }
  [void]$pcOut.Add("  gpu = {")
  $n = 0
  try {
    foreach ($v in @(Get-CimInstance Win32_VideoController)) {
      if (-not $v.Name -or $v.Name -match "Basic Display|Remote Desktop|Virtual|Parsec|Meta Virtual|IddSample") { continue }
      $maker = "other"
      if ($v.Name -match "NVIDIA|GeForce|Quadro|RTX|GTX") { $maker = "nvidia" }
      elseif ($v.Name -match "AMD|Radeon|ATI ") { $maker = "amd" }
      elseif ($v.Name -match "Intel") { $maker = "intel" }
      $vram = $mem[$v.Name]
      if (-not $vram -and $v.AdapterRAM) { $vram = [long][uint32]$v.AdapterRAM }
      $date = ""
      if ($v.DriverDate) { try { $date = ([datetime]$v.DriverDate).ToString("yyyy-MM-dd") } catch { } }
      $line = "    {{ name = {0}, maker = {1}, driver = {2}, date = {3}, vram = {4}, active = {5} }}," -f (ConvertTo-LuaString $v.Name),
        (ConvertTo-LuaString $maker), (ConvertTo-LuaString $v.DriverVersion), (ConvertTo-LuaString $date),
        $(if ($vram) { [int]($vram / 1MB) } else { 0 }), $(if ($v.CurrentHorizontalResolution) { "true" } else { "false" })
      [void]$pcOut.Add($line)
      $n++
    }
  } catch { }
  [void]$pcOut.Add("  },")
  # which card Windows gives the game (Settings > System > Display > Graphics): 2 = high performance, 1 = power saving
  $pref = $null
  foreach ($exe in @("WoW.exe", "VanillaFixes.exe")) {
    $v = Get-RegValue "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences" (Join-Path $game $exe)
    if ($v -and $v -match "GpuPreference=(\d)") { $pref = [int]$Matches[1]; break }
  }
  Put "gpupref" $pref
  $m = Get-MaxRefresh
  if ($m) { Put "hz" $m[0]; Put "deskw" $m[1]; Put "deskh" $m[2]; Put "maxhz" $m[3] }
  # laptop: a battery; on battery right now
  try {
    $bat = @(Get-CimInstance Win32_Battery)
    if ($bat.Count -gt 0) { Put "laptop" $true; Put "onbattery" ([bool](@($bat | Where-Object { $_.BatteryStatus -eq 1 }).Count -gt 0)) }
  } catch { }
  # power plan (and Windows 11's power mode on top of it)
  try {
    $out = (powercfg /getactivescheme) -join " "
    if ($out -match "([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\s*\((.*)\)") {
      $kind = $PCPOWER[$Matches[1].ToLower()]
      if (-not $kind -and $Matches[2] -match "saver|sparen|econom") { $kind = "saver" }
      Put "power" $(if ($kind) { $kind } else { "custom" })
      Put "powername" $Matches[2]
    }
  } catch { }
  $ov = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes" "ActiveOverlayAcPowerScheme"
  if ($ov) {
    $ov = "$ov".ToLower()
    Put "powermode" $(if ($ov -eq "961cc777-2547-4f9d-8174-7d86181b8a7a") { "efficiency" } elseif ($ov -eq "ded574b5-45a0-4f42-8737-46345c09c238") { "performance" } else { "balanced" })
  }
  # Windows' gaming switches (missing = Windows' default)
  $v = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode"
  if ($null -ne $v) { Put "hags" ([bool]($v -eq 2)) }
  $v = Get-RegValue "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled"
  Put "gamemode" $(if ($null -eq $v) { $true } else { [bool]($v -ne 0) })
  $v = Get-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "HistoricalCaptureEnabled"
  Put "dvrbg" ([bool]($v -eq 1))
  $v = Get-RegValue "HKCU:\System\GameConfigStore" "GameDVR_Enabled"
  if ($null -ne $v) { Put "dvr" ([bool]($v -ne 0)) }
  # compatibility settings on the game (right-click WoW.exe > Properties > Compatibility)
  $v = Get-RegValue "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" (Join-Path $game "WoW.exe")
  if ($v) { Put "compat" $v }
  # DXVK (d3d9.dll in the game folder), Vulkan, dxvk.conf's frame cap / texture fix
  $d3d = Join-Path $game "d3d9.dll"
  if (Test-Path $d3d) {
    $isDxvk = $false
    try { $isDxvk = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($d3d)) -match "dxvk" } catch { }
    Put "dxvk" $isDxvk
  } else { Put "dxvk" $false }
  Put "vulkan" ([bool](Test-Path (Join-Path $env:SystemRoot "System32\vulkan-1.dll")) -or (Test-Path (Join-Path $env:SystemRoot "SysWOW64\vulkan-1.dll")))
  $conf = Join-Path $game "dxvk.conf"
  if (Test-Path $conf) {
    foreach ($l in [IO.File]::ReadAllLines($conf)) {
      if ($l -match '^\s*d3d9\.maxFrameRate\s*=\s*(\d+)') { Put "dxvkcap" ([int]$Matches[1]) }
      if ($l -match '^\s*d3d9\.textureMemory\s*=\s*0\s*$') { Put "dxvktex" $true }
      if ($l -match '^\s*dxgi\.syncInterval|^\s*d3d9\.presentInterval\s*=\s*(\S+)') { Put "dxvkvsync" $l.Trim() }
    }
  }
  # the drive the game is on: SSD or hard disk
  try {
    $letter = $game.Substring(0, 1)
    $disk = Get-Partition -DriveLetter $letter -ErrorAction Stop | Get-Disk -ErrorAction Stop
    $pd = Get-PhysicalDisk -ErrorAction Stop | Where-Object { $_.DeviceId -eq [string]$disk.Number } | Select-Object -First 1
    if ($pd -and $pd.MediaType -match "SSD|HDD") { Put "disk" ("" + $pd.MediaType) }
  } catch { }
  Put "vf" ([bool](Test-Path (Join-Path $game "VanillaFixes.exe")))
  $dir = Join-Path $game "Interface\AddOns\OctoPC"
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  [IO.File]::WriteAllLines((Join-Path $dir "OctoPC.toc"), [string[]]@(
    "## Interface: 11200", "## Title: |cff33ccffOcto|r PC check",
    "## Notes: Your graphics card and Windows settings, written by the Octo Installer for UpsiUI's Settings > Performance. Only data, no code that runs.",
    "## Author: Octo Installer", "OctoPC.lua"))
  # (2.3.1) the first line in brackets: "," binds before "+", which glued all three into one comment line
  $head = @(("-- Written by the Octo Installer on " + (Get-Date -Format "yyyy-MM-dd HH:mm") + ". Read by UpsiUI (Settings > Performance > Best FPS for your PC)."),
    "-- Made again each time the Octo Installer opens. Delete this folder if you don't want it.", "OCTO_PC = {")
  [IO.File]::WriteAllLines((Join-Path $dir "OctoPC.lua"), [string[]]($head + $pcOut.ToArray() + @("}")))
  return $true
}

# ------------------------------------------------------------------ Windows set up for the game (2.3.0)
# (5 Dec 2026, user: "add a setup to your system button ... that changes all settings" - yes to the Installer doing
# the Windows part.) Only per-user settings, no admin: Game Mode on, Game Bar background recording off, the game on the
# fast graphics card (Settings > Display > Graphics, per exe), Windows 11's power mode on Best performance (plugged in
# only). The old values go to <game>\OctoInstaller-windows.json first; "Put Windows back" restores exactly them.
# Graphics-card apps (NVIDIA / AMD) are not touched: no safe way in.
$WINSAVE = "OctoInstaller-windows.json"
function Get-WinChanges([string]$game) {
  $c = New-Object System.Collections.ArrayList
  $gm = Get-RegValue "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled"
  if ($null -ne $gm -and $gm -ne 1) { [void]$c.Add(@{ What = "Game Mode on"; Path = "HKCU:\Software\Microsoft\GameBar"; Name = "AutoGameModeEnabled"; Value = 1; Kind = "DWord" }) }
  if ((Get-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "HistoricalCaptureEnabled") -eq 1) {
    [void]$c.Add(@{ What = "Game Bar background recording off"; Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"; Name = "HistoricalCaptureEnabled"; Value = 0; Kind = "DWord" })
  }
  foreach ($exe in @("WoW.exe", "VanillaFixes.exe")) {
    $p = Join-Path $game $exe
    if (-not (Test-Path $p)) { continue }
    $v = Get-RegValue "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences" $p
    if ("$v" -notmatch "GpuPreference=2;") {
      [void]$c.Add(@{ What = "$exe on the high-performance graphics card"; Path = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"; Name = $p; Value = "GpuPreference=2;"; Kind = "String" })
    }
  }
  # power mode (Windows 10 1709+ / 11): only while plugged in, so a laptop's battery setting is not touched
  $onBattery = $false
  try { $onBattery = @(Get-CimInstance Win32_Battery | Where-Object { $_.BatteryStatus -eq 1 }).Count -gt 0 } catch { }
  $ov = "" + (Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes" "ActiveOverlayAcPowerScheme")
  if (-not $onBattery -and $ov.ToLower() -ne "ded574b5-45a0-4f42-8737-46345c09c238") {
    [void]$c.Add(@{ What = "Power mode: Best performance (plugged in)"; Power = $true; Value = "ded574b5-45a0-4f42-8737-46345c09c238"; Old = $(if ($ov) { $ov } else { "00000000-0000-0000-0000-000000000000" }) })
  }
  return , $c
}
function Set-WinChanges([string]$game, $changes, $say) {
  $saveFile = Join-Path $game $WINSAVE
  $saved = @()
  if (Test-Path $saveFile) { try { $saved = @(Get-Content $saveFile -Raw | ConvertFrom-Json) } catch { $saved = @() } }
  $new = New-Object System.Collections.ArrayList
  foreach ($s in $saved) { [void]$new.Add($s) }
  $n = 0
  foreach ($ch in $changes) {
    try {
      if ($ch.Power) {
        if (-not @($new | Where-Object { $_.Power })) { [void]$new.Add([pscustomobject]@{ Power = $true; Old = $ch.Old }) }
        $null = & powercfg /overlaysetactive $ch.Value 2>&1
        if ($LASTEXITCODE -ne 0) { throw "powercfg refused it" }
      } else {
        if (-not @($new | Where-Object { $_.Path -eq $ch.Path -and $_.Name -eq $ch.Name })) {
          $old = Get-RegValue $ch.Path $ch.Name
          [void]$new.Add([pscustomobject]@{ Path = $ch.Path; Name = $ch.Name; Old = $old; Kind = $ch.Kind; Had = ($null -ne $old) })
        }
        if (-not (Test-Path $ch.Path)) { New-Item -Path $ch.Path -Force | Out-Null }
        New-ItemProperty -Path $ch.Path -Name $ch.Name -Value $ch.Value -PropertyType $ch.Kind -Force | Out-Null
      }
      & $say ("Windows: " + $ch.What + ".") "good"
      $n++
    } catch { & $say ("Windows: could not set " + $ch.What + " (" + $_.Exception.Message + ").") "warn" }
  }
  ConvertTo-Json @($new.ToArray()) | Set-Content -Path $saveFile -Encoding UTF8
  return $n
}
function Undo-WinChanges([string]$game, $say) {
  $saveFile = Join-Path $game $WINSAVE
  if (-not (Test-Path $saveFile)) { & $say "Nothing to put back: the Installer has not changed Windows." "info"; return 0 }
  $n = 0
  foreach ($s in @(Get-Content $saveFile -Raw | ConvertFrom-Json)) {
    try {
      if ($s.Power) { $null = & powercfg /overlaysetactive $s.Old 2>&1 }
      elseif ($s.Had) { New-ItemProperty -Path $s.Path -Name $s.Name -Value $s.Old -PropertyType $s.Kind -Force | Out-Null }
      else { Remove-ItemProperty -Path $s.Path -Name $s.Name -ErrorAction SilentlyContinue }
      $n++
    } catch { & $say ("Could not put back " + $s.Name + ": " + $_.Exception.Message) "warn" }
  }
  Remove-Item $saveFile -Force
  & $say "Windows put back as it was before the Installer changed it." "good"
  return $n
}

# the whole run for the ticked DLLs; returns the summary line
function Invoke-Install([string]$game, $picked, [bool]$check, $say) {
  if (-not (Test-GameDir $game)) { throw "Pick your game folder first - the one with WoW.exe in it." }
  if (-not $check) {
    $running = @(Get-Process -Name "WoW" -ErrorAction SilentlyContinue | Where-Object {
      $path = $null
      try { $path = $_.Path } catch { }
      (-not $path) -or ([IO.Path]::GetDirectoryName($path) -ieq $game)
    })
    if ($running.Count -gt 0) { throw "The game is running. Close it completely, then press the button again." }
  }
  $list = Join-Path $game "dlls.txt"
  $script:listChanged = $false
  $script:refused = 0
  $fresh = -not (Test-Path $list)
  if ($fresh) {
    # (1.2.0) a fresh install has no dlls.txt until the game was started once: make it instead of stopping
    $lines = New-DllList $game
    $script:listChanged = $true
    & $say $(if ($check) { "dlls.txt: none yet - would be made." } else { "dlls.txt: none yet - making it." }) $(if ($check) { "info" } else { "good" })
  } else {
    $lines = New-Object System.Collections.ArrayList
    foreach ($l in [IO.File]::ReadAllLines($list)) { [void]$lines.Add($l) }
  }
  # downloads go to a folder inside the game folder (removed after), so an
  # antivirus exclusion for the game folder covers them too (SuperWoW)
  $temp = Join-Path $game ("DLL-download-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
  New-Item -ItemType Directory -Path $temp | Out-Null
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $changed = 0
  $missed = @()   # (2.8.0) could not be downloaded: said at the end, never "nothing to do"
  $later = New-Object System.Collections.ArrayList
  try {
    if (@(Install-VanillaFixes $game $temp $check $say)[-1] -eq $true) { $changed++ }
    try { if (@(Install-RaidMarks $game $check $say)[-1] -eq $true) { $changed++ } }
    catch { & $say ("Could not put the raid marks in: {0}" -f $_.Exception.Message) "dim" }
    $ownChanged = $false
    foreach ($d in $picked) {
      if ($d.Helper) { [void]$later.Add($d); continue }
      & $say ("Getting {0}..." -f $d.Name) "dim"
      # (2.5.0) your own DLL: where its link points now (the newest release, the file, the zip)
      if ($d.Own) {
        try { Resolve-OwnDll $d } catch { & $say ("{0}: skipped - {1}" -f $d.Name, (Get-WebWhy $_ $d)) "warn"; $missed += $d.Name; continue }
      }
      $script:gotSha = ""
      $r = @(Install-One $d $game $lines $temp $stamp $check $say)
      if ($r.Count -gt 0 -and $r[$r.Count - 1] -eq "changed") { $changed++ }
      if ($r.Count -gt 0 -and $r[-1] -eq "skipped") { $missed += $d.Name }
      if ($d.Own -and -not $check -and $script:gotSha -and $r[-1] -ne "skipped") {
        $d.Sha256, $d.Installed, $ownChanged = $script:gotSha, $d.Tag, $true
      }
    }
    if ($ownChanged) { try { Save-OwnDlls $game } catch { } }
    # (after the downloads: the graphics choice may just have put a DXVK in)
    try { if (@(Set-DxvkConf $game $check $say)[-1] -eq $true) { $changed++ } }
    catch { & $say ("Could not change dxvk.conf: {0}" -f $_.Exception.Message) "dim" }
    # (DucielPerf) the DLLs a picked one replaces leave dlls.txt (the files stay, so putting a line back undoes it)
    foreach ($d in @($picked | Where-Object { $_.Replaces })) {
      $gone = @($d.Replaces | ForEach-Object { $_.ToLower() })
      $hit = @($lines | Where-Object { $gone -contains $_.Trim().ToLower() } | ForEach-Object { $_.Trim() })
      if ($hit.Count -eq 0) { continue }
      if ($check) { & $say ("{0} replaces {1}: would be taken out of dlls.txt." -f $d.Name, ($hit -join ", ")) "info"; continue }
      $keep = New-Object System.Collections.ArrayList
      foreach ($l in $lines) { if ($gone -notcontains $l.Trim().ToLower()) { [void]$keep.Add($l) } }
      $lines = $keep
      $script:listChanged = $true
      & $say ("{0} replaces {1}: taken out of dlls.txt (the files stay in the folder)." -f $d.Name, ($hit -join ", ")) "good"
    }
    # (5 Dec 2026, Rag on Discord: "dll\ducielperf.dll ??? dafuq" - his dlls.txt had ducielperf.dll AND
    # dll\ducielperf.dll, so DucielPerf loaded twice) a DLL we keep in a sub-folder is listed once: another line with
    # the same file name (a copy put in the game folder by hand) leaves dlls.txt. The sub-folder line is the one
    # DucielPerf's own install guide gives.
    $twice = Remove-DoubleLines $DLLS $lines
    if ($twice.Found.Count -gt 0) {
      foreach ($t in $twice.Found) {
        if ($check) { & $say ("{0} is in dlls.txt twice ({1} and {2}): the {1} line would be taken out." -f $t.Name, $t.Extra, $t.Own) "info" }
        else { & $say ("{0} was in dlls.txt twice ({1} and {2}), so it loaded twice: the {1} line is taken out (the file stays; {2} is the one that loads, as its install guide says)." -f $t.Name, $t.Extra, $t.Own) "good" }
      }
      if (-not $check) { $lines = $twice.Lines; $script:listChanged = $true }
    }
    # the full weirdutils.dll never loads beside the noperf build
    if (@($picked | Where-Object { $_.Name -eq "WeirdUtils" }).Count -gt 0 -and @($picked | Where-Object { $_.Name -eq "DucielPerf" }).Count -eq 0) {
      $old = @("weirdutils.dll", "weirdutils_octo.dll")
      if (@($lines | Where-Object { $old -contains $_.Trim().ToLower() }).Count -gt 0) {
        if ($check) { & $say "An old WeirdUtils DLL: would be taken out of dlls.txt (weirdutils_noperf.dll replaces it)." "info" }
        else {
          $keep = New-Object System.Collections.ArrayList
          foreach ($l in $lines) { if ($old -notcontains $l.Trim().ToLower()) { [void]$keep.Add($l) } }
          $lines = $keep
          $script:listChanged = $true
          & $say "An old WeirdUtils DLL: taken out of dlls.txt (weirdutils_noperf.dll replaces it)." "good"
        }
      }
    }
    if ($script:listChanged -and -not $check) {
      $backup = "$list.pfui-backup"
      if (-not $fresh -and -not (Test-Path $backup)) { Copy-Item $list $backup }
      [IO.File]::WriteAllLines($list, [string[]]$lines.ToArray())
    }
    foreach ($d in $later) {
      & $say ("Checking {0}..." -f $d.Name) "dim"
      $r = @(Install-Helper $d $game $stamp $check $say)
      if ($r.Count -gt 0 -and $r[$r.Count - 1] -eq "changed") { $changed++ }
    }
    if (-not $check -and (Test-Path $list)) { try { Write-DllCache $game } catch { } }
  } finally {
    Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
  }
  # UpsiUI itself comes through OctoLauncher's Addons tab (it updates it from there)
  if (-not $check) { try { [void](Move-ToUpsiUI $game $say) } catch { & $say ("UpsiUI: its folder keeps the old name for now ({0})." -f (Get-Why $_)) "warn" } }
  if (-not (Test-Path (Join-Path $game "Interface\AddOns\UpsiUI\UpsiUI.toc")) -and -not (Test-Path (Join-Path $game "Interface\AddOns\pfUI\pfUI.toc"))) {
    & $say "UpsiUI is not installed yet: in OctoLauncher open Addons > Add custom git addon and paste https://github.com/bdot89/UpsiUI" "info"
  }
  # (2.3.0) the PC report UpsiUI reads
  if (-not $check) { try { [void](Write-PcReport $game) } catch { } }
  $made = $false
  try { $made = @(New-PlayShortcut $game $check $say)[-1] -eq $true } catch { & $say ("Could not make the desktop shortcut: {0}" -f $_.Exception.Message) "dim" }
  # (1.5.0) a refused download is not the antivirus: say what it is
  if ($script:refused -gt 0) {
    return ("Not finished: {0} download(s) REFUSED (in red above) - not the files their release page or our list names, so they were not put in. Try again later (a broken upload is often fixed soon), or tell us on the OctoWoW Discord." -f $script:refused)
  }
  if ($check -and $missed.Count -gt 0) { return ("Check done - nothing was changed. Could not look up: {0} (see the lines above). Try again later." -f ($missed -join ", ")) }
  if ($check) { return "Check done - nothing was changed." }
  $gone = @(Test-Removed $game @($picked | ForEach-Object { $_.File }) $say)[-1]
  if ($gone -gt 0) { return "Not finished: your antivirus removed some files (named above). Restore them, then press Install / update again." }
  if ($missed.Count -gt 0) { return ("Not finished: could not download {0} (see the lines above). What you had is still in place. Try again later." -f ($missed -join ", ")) }
  $how = "From now on start the game with OctoLauncher's Play (its vanillaFixes mod on) or the ""Play OctoWoW"" desktop shortcut (= VanillaFixes.exe) - never WoW.exe itself, which loads no DLLs."
  if ($changed -gt 0 -or $script:listChanged -or $made) {
    return "Done! $how If it won't start, copy the old DLL back from the DLL-backups folder, or put dlls.txt.pfui-backup back as dlls.txt."
  }
  return "Everything you ticked is already on its pinned version - nothing to do. $how"
}

# ------------------------------------------------------------------ addons from a git link (2.0.0)
# (4 Dec 2026, user: "make it an addon installer also. People can put in the github link they want it will install
# the addon and save it there cleanly this will check the github for updates and alert them when one is ready.")
# An addon is followed on one branch (the repository's default, or the one in a /tree/<branch> link). Installing:
# the branch's newest commit as a zip, every addon folder in it found by its .toc (the folder gets the .toc's name, so
# "Addon-main" problems never happen), the old folder moved to DLL-backups\AddOns (3 kept per addon), then a clean
# copy. What is followed is kept in <game>\OctoInstaller-addons.json. GitHub, Codeberg and octowow.st/git (Gitea).
# A folder with a .git folder inside is OctoLauncher's (it updates it with git): never touched.
$ADDONFILE = "OctoInstaller-addons.json"
# (user: "Our pfui WDI octo BG / dmorph links should all be there as standard ... tickable") always in the list, with
# a tick box; Folder = the folder it lands in. (OctoBG: bdot89/OctoBG, public; 3.2.2 moved off the old octowow-bg, stuck at 1.1.0)
$OURADDONS = @(
  @{ Name = "UpsiUI"; Folder = "UpsiUI"; Url = "https://github.com/bdot89/UpsiUI"; About = "the whole UI, 26 addons in one (was pfUI Octo)" },
  @{ Name = "WhoDidIt"; Folder = "WhoDidIt"; Url = "https://github.com/bdot89/WhoDidIt"; About = "death recaps, meters, rankings" },
  @{ Name = "OctoBG"; Folder = "OctoBG"; Url = "https://github.com/bdot89/OctoBG"; About = "battleground score panel and more" },
  @{ Name = "DmorphOcto"; Folder = "DmorphOcto"; Url = "https://github.com/bdot89/DmorphOcto"; About = "become anything: morphs, mounts, glows" },
  # (3.7.0, 30 Dec 2026) Postie by Apollyx: its official release zip, unmodified (their permission: UPSIUI-PERMISSION.txt in it).
  # (30 Dec 2026, user: above BigWigs, with the credit and a link) By = who made it, shown beside the name.
  # Pin = the one release we tested, by its SHA-256. A new one: test it, then change Version, Date, Zip and Sha256 here.
  @{ Name = "Postie"; By = "Apollyx"; Folder = "Postie"; Folders = @("Postie", "Postie_Mailbox", "Postie_Diagnostics"); Url = "https://gitlab.com/apollyx/postie-releases"; Tag = "optional"
     About = "the complete mailbox by Apollyx: drafts, history, C.O.D. rules (UpsiUI's own steps aside)"
     Pin = @{ Version = "0.6.2"; Date = "2026-12-30T01:39:35Z"; Zip = "https://gitlab.com/apollyx/postie-releases/-/raw/v0.6.2-1.12/Postie-0.6.2-1.12.zip"
              Sha256 = "A59952D160FE24150B3452C83EA0CC945A15B0E00D81978A2490B2C374A004F1" } },
  # (2.2.0, user: "make this a standard addon in the list") Hapto's BigWigs for OctoWoW, not one of ours
  @{ Name = "BigWigs"; Folder = "BigWigs"; Url = "https://github.com/bdot89/BigWigs"; About = "boss timers and warnings (Hapto's OctoWoW BigWigs, mirrored from octowow.st)"; Tag = "standard" }
)

# a pasted link (or owner/repo) -> where it lives
function ConvertTo-Source([string]$text) {
  $t = ($text.Trim() -replace '\.git$', '').TrimEnd('/')
  if (-not $t) { throw "Paste the link of the addon's page first (like https://github.com/bdot89/OctoArenaFrames)." }
  if ($t -notmatch '^[a-z]+://') {
    if ($t -match '^[\w.-]+/[\w.-]+$') { $t = "https://github.com/" + $t } else { $t = "https://" + $t }
  }
  $u = $null
  if (-not [Uri]::TryCreate($t, [UriKind]::Absolute, [ref]$u)) { throw "That isn't a link. Copy the address of the addon's page, like https://github.com/bdot89/OctoArenaFrames" }
  $h = $u.Host.ToLower() -replace '^www\.', ''
  $segs = @($u.AbsolutePath.Trim('/') -split '/' | Where-Object { $_ } | ForEach-Object { [Uri]::UnescapeDataString($_) })
  $prefix = ""
  if ($h -eq "octowow.st" -and $segs.Count -gt 0 -and $segs[0] -eq "git") { $prefix = "git/"; $segs = @($segs | Select-Object -Skip 1) }
  if ($segs.Count -lt 2) { throw "That link doesn't point at one addon. Open the addon's own page and copy its address, like https://github.com/bdot89/OctoArenaFrames" }
  $branch = ""
  if ($segs.Count -ge 4 -and $segs[2] -eq "tree") { $branch = ($segs | Select-Object -Skip 3) -join "/" }
  elseif ($segs.Count -ge 5 -and $segs[2] -eq "src" -and $segs[3] -eq "branch") { $branch = ($segs | Select-Object -Skip 4) -join "/" }
  $kind = if ($h -eq "github.com") { "github" } else { "gitea" }
  if ($h -eq "codeload.github.com" -or $h -eq "raw.githubusercontent.com") { $kind = "github"; $h = "github.com" }
  return @{ Kind = $kind; Host = $h; Prefix = $prefix; Owner = $segs[0]; Repo = $segs[1]; Branch = $branch
            Page = ("https://{0}/{1}{2}/{3}" -f $h, $prefix, $segs[0], $segs[1]) }
}
function Get-RepoApi($a) {
  if ($a.Kind -eq "github") { return "https://api.github.com/repos/{0}/{1}" -f $a.Owner, $a.Repo }
  return "https://{0}/{1}api/v1/repos/{2}/{3}" -f $a.Host, $a.Prefix, $a.Owner, $a.Repo
}
function Get-ZipUrl($a, [string]$sha) {
  if ($a.Kind -eq "github") { return "https://codeload.github.com/{0}/{1}/zip/{2}" -f $a.Owner, $a.Repo, $sha }
  return "https://{0}/{1}{2}/{3}/archive/{4}.zip" -f $a.Host, $a.Prefix, $a.Owner, $a.Repo, $sha
}
# a web error in plain words
function Get-WebWhy($err, $a) {
  $code = 0
  try { $code = [int]$err.Exception.Response.StatusCode } catch { }
  if ($code -eq 404) { return "not found - the link is wrong, or the repository is private or was deleted" }
  if ($code -eq 403 -or $code -eq 429) { return "GitHub's limit for checks this hour is used up (60 an hour without an account) - try again later" }
  return (Get-Why $err)
}
# who made an addon of the list that is not ours -> " by Apollyx", else nothing
function Get-AddonBy($a) {
  foreach ($o in $OURADDONS) { if ($o.By -and (Get-AddonKey (ConvertTo-Source $o.Url)) -eq (Get-AddonKey $a)) { return " by " + $o.By } }
  return ""
}
# (3.7.0) an addon in $OURADDONS that comes as one tested release zip -> its Pin, else nothing
function Get-AddonPin($a) {
  foreach ($o in $OURADDONS) { if ($o.Pin -and (Get-AddonKey (ConvertTo-Source $o.Url)) -eq (Get-AddonKey $a)) { return $o.Pin } }
}
# the newest commit on the addon's branch -> @{ Sha; Date; Message; Branch }
function Get-Latest($a) {
  $pin = Get-AddonPin $a
  if ($pin) { return @{ Sha = "release " + $pin.Version; Date = $pin.Date; Message = "version " + $pin.Version; Branch = "main" } }
  $api = Get-RepoApi $a
  $br = $a.Branch
  if (-not $br) {
    $info = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 30
    # (2.9.2) octowow.st's BlazingFast guard: an HTML "Just a moment please..." page instead of the answer
    if ($info -is [string]) { throw "the site sent a browser check page instead of an answer - try again later" }
    $br = $info.default_branch
    if (-not $br) { throw "the repository has no branch yet" }
  }
  if ($a.Kind -eq "github") {
    $c = Invoke-RestMethod -Uri ($api + "/commits/" + [Uri]::EscapeDataString($br)) -Headers $headers -TimeoutSec 30
    return @{ Sha = $c.sha; Date = [string]$c.commit.committer.date; Message = [string]$c.commit.message; Branch = $br }
  }
  $b = Invoke-RestMethod -Uri ($api + "/branches/" + [Uri]::EscapeDataString($br)) -Headers $headers -TimeoutSec 30
  return @{ Sha = $b.commit.id; Date = [string]$b.commit.timestamp; Message = [string]$b.commit.message; Branch = $br }
}

# the addon list kept in the game folder
# (UpsiUI, 24 Dec 2026) our pfUI Octo is called UpsiUI now. Only ours: the original pfUI by Shagu, added by its own link,
# keeps its name.
function Get-ShownName($r, [string]$name) {
  if ($name -ieq "pfUI" -and $r.Host -eq "github.com" -and $r.Owner -ieq "bdot89" -and $r.Repo -match '^(pfUI(-Octo)?|UpsiUI)$') { return "UpsiUI" }
  return $name
}
# (24 Dec 2026, user: "our folder everything should work from UpsiUI", "anyone who has it in the launcher already it will
# just change") the game keeps an add-on's settings in WTF under the FOLDER's name. Copy-UpsiSettings: every saved pfUI.lua
# also as UpsiUI.lua, where there is none yet (the old file stays), and a character that had it switched off keeps it off.
# UpsiUI corrects the picture paths inside at its first start (its folder.lua).
function Copy-UpsiSettings([string]$game, $say) {
  $n = 0
  $wtf = Join-Path $game "WTF\Account"
  if (-not (Test-Path -LiteralPath $wtf)) { return 0 }
  foreach ($f in @(Get-ChildItem -LiteralPath $wtf -Recurse -File -Filter "pfUI.lua" -ErrorAction SilentlyContinue | Where-Object { $_.Directory.Name -eq "SavedVariables" })) {
    $to = Join-Path $f.Directory.FullName "UpsiUI.lua"
    if (-not (Test-Path -LiteralPath $to)) { Copy-Item -LiteralPath $f.FullName -Destination $to; $n++ }
  }
  foreach ($f in @(Get-ChildItem -LiteralPath $wtf -Recurse -File -Filter "AddOns.txt" -ErrorAction SilentlyContinue)) {
    $t = [IO.File]::ReadAllText($f.FullName)
    if ($t -match '(?m)^pfUI: (\w+)' -and $t -notmatch '(?m)^UpsiUI: ') { [IO.File]::WriteAllText($f.FullName, $t.TrimEnd() + "`r`nUpsiUI: " + $Matches[1] + "`r`n") }
  }
  if ($n) { & $say ("  UpsiUI: your settings are there under the new name too ({0} files copied, the old ones stay)." -f $n) "good" }
  return $n
}
# our add-on in a folder still called pfUI -> UpsiUI, OctoLauncher's copy too (its .git then points at the new address, so
# the launcher goes on updating it). Only once the files in it can run under both names (2.0.0: UpsiUI.toc is there).
function Move-ToUpsiUI([string]$game, $say) {
  $old = Join-Path $game "Interface\AddOns\pfUI"; $new = Join-Path $game "Interface\AddOns\UpsiUI"
  if (-not (Test-Path -LiteralPath (Join-Path $old "UpsiUI.toc")) -or -not (Test-Path -LiteralPath (Join-Path $old "folder.lua")) -or (Test-Path -LiteralPath $new)) { return $false }
  if ((Test-GameRunning $game) -or (Test-LauncherRunning)) {
    & $say "UpsiUI: its folder is still called pfUI. Close the game and OctoLauncher and press Install once more: it gets its new name, your settings come along." "info"
    return $false
  }
  [void](Copy-UpsiSettings $game $say)
  Move-Item -LiteralPath $old -Destination $new -ErrorAction Stop
  $cfg = Join-Path $new ".git\config"
  if (Test-Path -LiteralPath $cfg) {
    $t = [IO.File]::ReadAllText($cfg)
    [IO.File]::WriteAllText($cfg, ($t -replace '(?i)(github\.com/bdot89/)pfUI(-Octo)?(\.git)?(?=\s|$)', '${1}UpsiUI.git'))
  }
  $all = Read-AddonList $game; $mine = $false
  foreach ($r in $all) { if ($r.Host -eq "github.com" -and $r.Owner -ieq "bdot89" -and $r.Repo -ieq "UpsiUI") { $r.Folders = @("UpsiUI"); $mine = $true } }
  if ($mine) { Save-AddonList $game $all }
  & $say "UpsiUI: its folder is called UpsiUI now (it was pfUI). Your settings came along." "good"
  return $true
}
function Read-AddonList([string]$game) {
  $list = New-Object System.Collections.ArrayList
  $f = Join-Path $game $ADDONFILE
  if (-not (Test-Path $f)) { return ,$list }
  $raw = [IO.File]::ReadAllText($f)
  if (-not $raw.Trim()) { return ,$list }
  # (PS 5.1: ConvertFrom-Json hands back the whole array as one object - foreach on it walks the entries)
  $parsed = ConvertFrom-Json $raw
  foreach ($o in $parsed) {
    $h = @{}
    foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value }
    $h.Folders = @($h.Folders | Where-Object { $_ })
    $h.Name = Get-ShownName $h $h.Name
    # (2.9.2) BigWigs now comes from the GitHub mirror (octowow.st blocks the installer on Windows): an old entry
    # moves over, and its old commit id makes it count as "update ready" so the mirror's copy goes in
    if ($h.Host -eq "octowow.st" -and $h.Owner -eq "Hapto" -and $h.Repo -eq "Bigwigs") {
      $h.Kind = "github"; $h.Host = "github.com"; $h.Prefix = ""; $h.Owner = "bdot89"; $h.Repo = "BigWigs"
      $h.Page = "https://github.com/bdot89/BigWigs"; $h.Branch = "main"; $h.Latest = ""; $h.Error = ""
      if (-not $h.Sha) { $h.Sha = "octowow" }
    }
    # (3.2.2) OctoBG came from the old bdot89/octowow-bg (1.1.0): moved to bdot89/OctoBG (2.4.0), old commit = update ready
    if ($h.Host -eq "github.com" -and $h.Owner -eq "bdot89" -and $h.Repo -eq "octowow-bg") {
      $h.Repo = "OctoBG"; $h.Page = "https://github.com/bdot89/OctoBG"; $h.Branch = "main"; $h.Latest = ""; $h.Error = ""
      if (-not $h.Sha) { $h.Sha = "octowow-bg" }
    }
    # (24 Dec 2026) ours moved from bdot89/pfUI to bdot89/UpsiUI: the old commit makes it count as "update ready", and the
    # update puts it in a folder called UpsiUI (Install-GitAddon)
    if ($h.Host -eq "github.com" -and $h.Owner -ieq "bdot89" -and $h.Repo -match '^pfUI(-Octo)?$') {
      $h.Repo = "UpsiUI"; $h.Page = "https://github.com/bdot89/UpsiUI"; $h.Branch = ""; $h.Latest = ""; $h.Error = ""
      if (-not $h.Sha) { $h.Sha = "pfui" }
    }
    [void]$list.Add($h)
  }
  return ,$list
}
function Save-AddonList([string]$game, $list) {
  $json = ConvertTo-Json -InputObject @($list) -Depth 5
  [IO.File]::WriteAllText((Join-Path $game $ADDONFILE), $json, (New-Object Text.UTF8Encoding($false)))
}
function Get-ShortDate([string]$iso) {
  $d = [DateTime]::MinValue
  if ([DateTime]::TryParse($iso, [ref]$d)) { return $d.ToString("d MMM yyyy") }
  return ""
}

# every addon in an unpacked download: each .toc's folder (the top-most one; a .toc inside an addon's own folder is a
# library of it). Name = the .toc's name (Name_TBC.toc / Name-Classic.toc beside Name.toc = the same addon).
function Find-AddonFolders([string]$root, [string]$prefer = "") {
  $tocs = @(Get-ChildItem -Path $root -Recurse -File -Filter "*.toc" |
            Where-Object { $_.FullName -notmatch '\\\.git' } |
            Sort-Object { ($_.FullName -split '\\').Count }, { $_.BaseName -ine $prefer }, { $_.Name.Length })   # (a .toc called like the repository first: UpsiUI has pfUI.toc too)
  $picked = @()
  foreach ($t in $tocs) {
    $dir = $t.Directory.FullName
    $inside = @($picked | Where-Object { $dir -ieq $_.Dir -or $dir.StartsWith($_.Dir + "\", [StringComparison]::OrdinalIgnoreCase) })
    if ($inside.Count -gt 0) { continue }
    $name = [IO.Path]::GetFileNameWithoutExtension($t.Name) -replace '(?i)[-_](Vanilla|Classic|TBC|BCC|Wrath|WotLK|Cata|Mainline|Mists|Turtle|Era)$', ''
    $picked += @{ Dir = $dir; Name = $name; Toc = $t.FullName }
  }
  return $picked
}
# (2.9.2, 15 Dec 2026, user: "we need to make sure big wigs the new one works") Hapto's OctoWoW BigWigs keeps its
# boss modules as load-on-demand addons inside its own folder (Raids\MC\BigWigs_MC.toc). The game only sees direct
# children of Interface\AddOns, so - like the addon's own tools\link-lod-addons.bat - each nested <Name>_<X>.toc
# folder gets a junction Interface\AddOns\<Name>_<X> (no admin rights needed). A real folder of that name is left.
function Add-NestedAddonLinks([string]$addons, [string]$dst, [string]$name, $say) {
  $n = 0
  foreach ($t in @(Get-ChildItem -Path $dst -Recurse -File -Filter ($name + "_*.toc") -ErrorAction SilentlyContinue)) {
    $sub = [IO.Path]::GetFileNameWithoutExtension($t.Name)
    if ($t.Directory.FullName -ieq $dst) { continue }
    $link = Join-Path $addons $sub
    if (Test-Path (Join-Path $link $t.Name)) {
      $it = Get-Item $link -Force
      if ($it.LinkType -ne "Junction" -or (@($it.Target)[0] -ieq $t.Directory.FullName)) { continue }
      [IO.Directory]::Delete($link)   # (a junction to an old place: only the link goes)
    } elseif (Test-Path $link) {
      & $say ("  {0}: Interface\AddOns\{0} is another folder - left as it is, so this pack is not seen by the game." -f $sub) "warn"
      continue
    }
    try { New-Item -ItemType Junction -Path $link -Target $t.Directory.FullName -ErrorAction Stop | Out-Null; $n++ }
    catch { & $say ("  {0}: couldn't link it ({1})." -f $sub, (Get-Why $_)) "warn" }
  }
  if ($n) { & $say ("  {0}: {1} module pack(s) linked into Interface\AddOns so the game sees them." -f $name, $n) "good" }
}
# keep the newest $keep backups of one addon
function Remove-OldBackups([string]$game, [string]$name, [int]$keep = 3) {
  $dir = Join-Path $game "DLL-backups\AddOns"
  if (-not (Test-Path $dir)) { return }
  $old = @(Get-ChildItem -Path $dir -Directory | Where-Object { $_.Name -match ('^' + [regex]::Escape($name) + '\.\d{8}-\d{6}$') } |
           Sort-Object Name -Descending | Select-Object -Skip $keep)
  foreach ($o in $old) { Remove-Item -Recurse -Force $o.FullName -ErrorAction SilentlyContinue }
}
function Backup-AddonFolder([string]$game, [string]$name, [string]$stamp) {
  $src = Join-Path $game ("Interface\AddOns\" + $name)
  if (-not (Test-Path $src)) { return }
  $bakDir = Join-Path $game "DLL-backups\AddOns"
  if (-not (Test-Path $bakDir)) { New-Item -ItemType Directory -Path $bakDir -Force | Out-Null }
  $bak = Join-Path $bakDir ("{0}.{1}" -f $name, $stamp)
  try { Move-Item -Path $src -Destination $bak -Force }
  catch { throw "Couldn't move the old $name folder out of the way (a file in it is open). Close the game, and any window showing that folder, then try again." }
  Remove-OldBackups $game $name
}

# install (or update) one followed addon. $rec = its entry (new entries too); $latest from Get-Latest (fetched when
# not given). Returns the entry, filled in. Throws with a plain reason when nothing was changed.
function Install-GitAddon([string]$game, $rec, $latest, $all, $say) {
  if (-not (Test-GameDir $game)) { throw "Pick your game folder first - the one with WoW.exe in it." }
  $label = $rec.Repo
  if (-not $latest) {
    try { $latest = Get-Latest $rec } catch { throw ("{0}: {1}" -f $label, (Get-WebWhy $_ $rec)) }
  }
  $pin = Get-AddonPin $rec
  if ($pin) { $label = $rec.Name }
  $addons = Join-Path $game "Interface\AddOns"
  if (-not (Test-Path $addons)) { New-Item -ItemType Directory -Path $addons -Force | Out-Null }
  $temp = Join-Path $game ("Addon-download-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
  New-Item -ItemType Directory -Path $temp | Out-Null
  try {
    if ($pin) { & $say ("{0}: downloading the official release {1}..." -f $label, $pin.Version) "dim" }
    else { & $say ("{0}: downloading ({1}, {2})..." -f $label, $latest.Branch, $(if ($latest.Sha -like "refs/*") { "newest" } else { $latest.Sha.Substring(0, 7) })) "dim" }
    $zpath = Join-Path $temp "addon.zip"
    try { Save-Url $(if ($pin) { $pin.Zip } else { Get-ZipUrl $rec $latest.Sha }) $zpath 300 $say $label }
    catch { throw ("{0}: couldn't download - {1}" -f $label, (Get-WebWhy $_ $rec)) }
    if ($pin -and -not (Test-Pin $zpath $pin.Sha256)) { throw ("{0}: REFUSED - the download is not the release we tested (SHA-256 {1}, expected {2}). Nothing was changed." -f $label, (Get-Sha $zpath), $pin.Sha256) }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $un = Join-Path $temp "x"
    try { [IO.Compression.ZipFile]::ExtractToDirectory($zpath, $un) }
    catch { throw ("{0}: couldn't unpack the download - {1}" -f $label, (Get-Why $_)) }
    $found = @(Find-AddonFolders $un $(if ($pin) { $rec.Name } else { $rec.Repo }))
    if ($found.Count -eq 0) { throw ("{0}: there's no addon in it (no .toc file) - is it a WoW addon's page?" -f $label) }
    # folders that are not ours to replace
    foreach ($f in $found) {
      $dst = Join-Path $addons $f.Name
      # (2.1.0) $script:takeOver = the player said yes to taking it over from OctoLauncher: the launcher's copy is
      # moved to the backups like any old folder
      if ((Test-Path (Join-Path $dst ".git")) -and -not $script:takeOver) {
        throw ("{0}: Interface\AddOns\{1} is kept up to date by OctoLauncher (it has a .git folder) - update it there, or remove it in OctoLauncher first." -f $label, $f.Name)
      }
      $other = @($all | Where-Object { $_ -ne $rec -and @($_.Folders) -contains $f.Name })
      if ($other.Count -gt 0) { throw ("{0}: the {1} folder comes from {2} already - remove that one first." -f $label, $f.Name, $other[0].Page) }
    }
    if ($rec.Owner -ieq "bdot89" -and $rec.Repo -ieq "UpsiUI") {
      if (Test-GameRunning $game) { throw "UpsiUI: close the game first, then try again (its settings are copied to the new folder name)." }
      [void](Copy-UpsiSettings $game $say)
    }
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    # folders the old version had but this one hasn't: out (into the backups)
    foreach ($old in @($rec.Folders)) {
      if ($old -and -not (@($found | Where-Object { $_.Name -ieq $old }).Count -gt 0)) {
        Backup-AddonFolder $game $old $stamp
        & $say ("  {0}: not in the new version - moved to DLL-backups\AddOns." -f $old) "dim"
      }
    }
    foreach ($f in $found) {
      $dst = Join-Path $addons $f.Name
      $was = Test-Path $dst
      Backup-AddonFolder $game $f.Name $stamp
      New-Item -ItemType Directory -Path $dst -Force | Out-Null
      foreach ($c in @(Get-ChildItem -Path $f.Dir -Force | Where-Object { $_.Name -notmatch '^\.(git|github)$' -and $_.Name -ne '.gitattributes' })) {
        Copy-Item -Path $c.FullName -Destination $dst -Recurse -Force
      }
      $ver = Get-TocVersion (Join-Path $dst ($f.Name + ".toc"))
      & $say ("  {0}{1}: {2}." -f (Get-ShownName $rec $f.Name), $(if ($ver) { " " + $ver } else { "" }), $(if ($was) { "updated (the old one is in DLL-backups\AddOns)" } else { "installed in Interface\AddOns" })) "good"
      Add-NestedAddonLinks $addons $dst $f.Name $say
    }
    $mainToc = Join-Path $addons ($found[0].Name + "\" + $found[0].Name + ".toc")
    $rec.Folders = @($found | ForEach-Object { $_.Name })
    $rec.Name = Get-ShownName $rec $found[0].Name
    $rec.Version = Get-TocVersion $mainToc
    $rec.Sha = $latest.Sha
    $rec.Date = $latest.Date
    $rec.Latest = $latest.Sha
    $rec.LatestDate = $latest.Date
    $rec.LatestMessage = $latest.Message
    $rec.Branch = $(if ($rec.Branch) { $rec.Branch } else { $latest.Branch })
    $rec.Installed = (Get-Date).ToString("o")
    $rec.Checked = (Get-Date).ToString("o")
    $rec.Error = ""
    return $rec
  } finally {
    Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
  }
}
# a new addon from a pasted link
function Add-GitAddon([string]$game, [string]$link, $say) {
  $src = ConvertTo-Source $link
  $all = Read-AddonList $game
  $same = @($all | Where-Object { $_.Host -eq $src.Host -and $_.Owner -ieq $src.Owner -and $_.Repo -ieq $src.Repo })
  if ($same.Count -gt 0) { throw ("{0} is in your list already - tick it there and press Install / update ticked." -f $same[0].Name) }
  $name = $src.Repo
  foreach ($o in $OURADDONS) { if ($o.Pin -and (Get-AddonKey (ConvertTo-Source $o.Url)) -eq (Get-AddonKey $src)) { $name = $o.Name } }
  $rec = @{ Kind = $src.Kind; Host = $src.Host; Prefix = $src.Prefix; Owner = $src.Owner; Repo = $src.Repo; Branch = $src.Branch
            Page = $src.Page; Folders = @(); Name = $name; Version = ""; Sha = ""; Date = ""; Latest = ""; LatestDate = ""
            LatestMessage = ""; Installed = ""; Checked = ""; Error = "" }
  & $say ("Adding {0} ..." -f $src.Page) "dim"
  $rec = Install-GitAddon $game $rec $null $all $say
  [void]$all.Add($rec)
  Save-AddonList $game $all
  return $rec
}
# look for updates -> how many are ready. Not again within $minutes of the last look (GitHub allows 60 looks an hour).
function Update-AddonStatus([string]$game, $all, [int]$minutes, $say) {
  $ready = 0
  foreach ($r in $all) {
    $last = [DateTime]::MinValue
    $fresh = $minutes -gt 0 -and $r.Checked -and [DateTime]::TryParse($r.Checked, [ref]$last) -and ((Get-Date) - $last).TotalMinutes -lt $minutes -and -not $r.Error
    if (-not $fresh) {
      try {
        $l = Get-Latest $r
        $r.Latest, $r.LatestDate, $r.LatestMessage, $r.Error = $l.Sha, $l.Date, $l.Message, ""
        if (-not $r.Branch) { $r.Branch = $l.Branch }
      } catch { $r.Error = Get-WebWhy $_ $r; if ($say) { & $say ("{0}: couldn't check - {1}" -f $r.Name, $r.Error) "warn" } }
      $r.Checked = (Get-Date).ToString("o")
    }
    if ($r.Latest -and $r.Sha -and $r.Latest -ne $r.Sha) { $ready++ }
  }
  Save-AddonList $game $all
  return $ready
}
# stop following an addon; $delete = also move its folders into DLL-backups\AddOns
function Remove-GitAddon([string]$game, $rec, [bool]$delete, $say) {
  $all = Read-AddonList $game
  $keep = New-Object System.Collections.ArrayList
  foreach ($r in $all) { if (-not ($r.Host -eq $rec.Host -and $r.Owner -eq $rec.Owner -and $r.Repo -eq $rec.Repo)) { [void]$keep.Add($r) } }
  if ($delete) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    foreach ($f in @($rec.Folders)) { if ($f) { Backup-AddonFolder $game $f $stamp; & $say ("{0}: removed (a copy is in DLL-backups\AddOns)." -f $f) "good" } }
  } else { & $say ("{0}: no longer checked for updates (its files are left as they are)." -f $rec.Name) "good" }
  Save-AddonList $game $keep
}

# (2.0.0) "alert them when one is ready": a Startup shortcut runs this with -Notify when Windows starts; it looks
# once and shows a pop-up from the taskbar only when an update is ready
# (2.1.0, user: "make sure we can remove addons from the list also") ours taken off the list: one key a line
$HIDDENFILE = "OctoInstaller-hidden.txt"
function Get-Hidden([string]$game) {
  $f = Join-Path $game $HIDDENFILE
  if (-not (Test-Path $f)) { return @() }
  return @(Get-Content $f | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
}
function Set-Hidden([string]$game, [string[]]$keys) {
  $f = Join-Path $game $HIDDENFILE
  $keys = @($keys | Where-Object { $_ } | Sort-Object -Unique)
  if ($keys.Count -eq 0) { Remove-Item $f -ErrorAction SilentlyContinue } else { [IO.File]::WriteAllLines($f, [string[]]$keys) }
}
function Get-AddonKey($r) { return ("{0}/{1}/{2}" -f $r.Host, $r.Owner, $r.Repo).ToLower() }
function Get-StartupLink { return (Join-Path ([Environment]::GetFolderPath("Startup")) "Octo Installer update check.lnk") }
function Set-StartupCheck([bool]$on, [string]$game) {
  $lnk = Get-StartupLink
  if (-not $on) { Remove-Item $lnk -ErrorAction SilentlyContinue; return }
  $sh = New-Object -ComObject WScript.Shell
  $s = $sh.CreateShortcut($lnk)
  $s.TargetPath = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
  $s.Arguments = ('-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}" -Notify -GameDir "{1}"' -f $PSCommandPath, $game)
  $s.WindowStyle = 7
  $s.Description = "Octo Installer: puts new DLL and addon versions in when Windows starts"
  $s.Save()
}

# ------------------------------------------------------------------ your own DLLs from a link (2.5.0)
# (5 Dec 2026, user: "make it possible to add links for your own dlls") Paste a link on the DLLs tab: a DLL's page
# (GitHub, Codeberg, octowow.st/git - its newest release, or the one in a .../releases/tag/<tag> link), a link to the
# .dll itself, or to a .zip holding it. It is tried once (it must download and be a real DLL), then listed first in
# the extras, ticked, and installed like the others (old copy in DLL-backups, line in dlls.txt). Kept per game folder
# in <game>\OctoInstaller-dlls.json. No SHA-256 pin - you picked the link - but the file's SHA-256 is shown whenever
# it changes. Windows only for now (install-linux.sh has no own links).
$OWNFILE = "OctoInstaller-dlls.json"
$OWNKEEP = @("Name", "File", "Link", "Type", "Kind", "Host", "Prefix", "Owner", "Repo", "FixedTag", "Page", "From", "Sha256", "Installed", "Added")
# DLLs Windows or VanillaFixes load by their own name - never a dlls.txt line
$OWNNOT = @("d3d8.dll", "d3d9.dll", "d3d11.dll", "dxgi.dll", "ddraw.dll", "dinput8.dll", "dsound.dll", "version.dll", "winmm.dll", "wininet.dll", "vfpatcher.dll")
$script:own = New-Object System.Collections.ArrayList

function Read-OwnDlls([string]$game) {
  $list = New-Object System.Collections.ArrayList
  if (-not (Test-GameDir $game)) { return ,$list }
  $f = Join-Path $game $OWNFILE
  if (-not (Test-Path $f)) { return ,$list }
  $raw = [IO.File]::ReadAllText($f)
  if (-not $raw.Trim()) { return ,$list }
  foreach ($o in (ConvertFrom-Json $raw)) {
    $h = @{ Own = $true }
    foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value }
    if ($h.File -and $h.Name) { [void]$list.Add($h) }
  }
  return ,$list
}
function Save-OwnDlls([string]$game, $list = $script:own) {
  $out = @(foreach ($d in $list) { $h = [ordered]@{}; foreach ($k in $OWNKEEP) { $h[$k] = [string]$d[$k] }; [pscustomobject]$h })
  $json = ConvertTo-Json -InputObject @($out) -Depth 3
  [IO.File]::WriteAllText((Join-Path $game $OWNFILE), $json, (New-Object Text.UTF8Encoding($false)))
}

# the release's download: the DLL we had (by name), else a .dll (the one named like the repository first), else a .zip
function Select-ReleaseAsset($rel, [string]$file, [string]$repo) {
  $assets = @($rel.assets | Where-Object { $_ })
  if ($file) { $a = @($assets | Where-Object { $_.name -ieq $file }); if ($a.Count) { return $a[0] } }
  $key = ($repo -replace '[^A-Za-z0-9]', '').ToLower()
  $dlls = @($assets | Where-Object { $_.name -like "*.dll" })
  if ($dlls.Count) {
    $m = @($dlls | Where-Object { $key -and (($_.name -replace '[^A-Za-z0-9]', '').ToLower().Contains($key) -or $key.Contains(([IO.Path]::GetFileNameWithoutExtension($_.name) -replace '[^A-Za-z0-9]', '').ToLower())) })
    if ($m.Count) { return $m[0] }
    return $dlls[0]
  }
  $zips = @($assets | Where-Object { $_.name -like "*.zip" -and $_.name -notmatch '(?i)symbol|pdb|source|src|linux|mac' })
  if ($zips.Count) { return $zips[0] }
  return $null
}
# where an own DLL's link points now: sets Url (a .dll) or Archive (a .zip), and Tag
function Resolve-OwnDll($d) {
  $d.Url = $null; $d.Archive = $null
  if ($d.Type -eq "file") { $d.Url = $d.Link; $d.Tag = "(your link)"; return }
  if ($d.Type -eq "zip") { $d.Archive = $d.Link; $d.Tag = "(your link)"; return }
  $api = Get-RepoApi $d
  try {
    if ($d.FixedTag) { $rel = Invoke-RestMethod -Uri ($api + "/releases/tags/" + [Uri]::EscapeDataString($d.FixedTag)) -Headers $headers -TimeoutSec 30 }
    else { $rel = Invoke-RestMethod -Uri ($api + "/releases/latest") -Headers $headers -TimeoutSec 30 }
  } catch {
    $code = 0
    try { $code = [int]$_.Exception.Response.StatusCode } catch { }
    if ($code -eq 404) { throw ("{0} has no release{1} to download (or the link is wrong / private). Paste a link to the .dll file itself, or a .zip with it, instead." -f $d.Page, $(if ($d.FixedTag) { " called " + $d.FixedTag } else { "" })) }
    throw
  }
  $pick = Select-ReleaseAsset $rel $d.File $d.Repo
  if (-not $pick) { throw ("its release {0} has no .dll or .zip to download. Paste a link to the .dll file itself instead." -f $rel.tag_name) }
  $d.Tag = [string]$rel.tag_name
  if ($pick.name -like "*.zip") { $d.Archive = $pick.browser_download_url } else { $d.Url = $pick.browser_download_url }
}
# the DLL in an unpacked zip: the one we had (by name), else the one named like the hint, else the biggest
function Find-ZipDll([string]$dir, [string]$file, [string]$hint) {
  $all = @(Get-ChildItem -Path $dir -Recurse -File -Filter "*.dll")
  if ($all.Count -eq 0) { return $null }
  # (never d3d9.dll and the like when there is another)
  $fit = @($all | Where-Object { $OWNNOT -notcontains $_.Name.ToLower() })
  if ($fit.Count) { $all = $fit }
  if ($file) { $m = @($all | Where-Object { $_.Name -ieq $file }); if ($m.Count) { return $m[0] } }
  $key = ($hint -replace '[^A-Za-z0-9]', '').ToLower()
  if ($key) {
    $m = @($all | Where-Object { ($_.BaseName -replace '[^A-Za-z0-9]', '').ToLower() -eq $key })
    if (-not $m.Count) { $m = @($all | Where-Object { $k = ($_.BaseName -replace '[^A-Za-z0-9]', '').ToLower(); $k -and ($k.Contains($key) -or $key.Contains($k)) }) }
    if ($m.Count) { return $m[0] }
  }
  return ($all | Sort-Object Length -Descending | Select-Object -First 1)
}

# a pasted link -> a new entry in your own list (tried first: it must download and be a DLL). Throws in plain words.
function Add-OwnDll([string]$game, [string]$link, $say) {
  if (-not (Test-GameDir $game)) { throw "Pick your game folder first - the one with WoW.exe in it." }
  $t = $link.Trim()
  if (-not $t) { throw "Paste a link first: the DLL's page (GitHub, Codeberg, octowow.st/git), the .dll file itself, or a .zip with it." }
  if ($t -notmatch '^[a-z]+://') { $t = $(if ($t -match '^[\w.-]+/[\w.-]+$') { "https://github.com/" + $t } else { "https://" + $t }) }
  $u = $null
  if (-not [Uri]::TryCreate($t, [UriKind]::Absolute, [ref]$u)) { throw "That isn't a link. Copy the address of the DLL's page, or of the .dll file." }
  if ($u.Scheme -ne "https") { throw "Only https:// links, please (a plain http:// download can be changed on the way)." }
  $src = $null
  try { $src = ConvertTo-Source $t } catch { }
  $rec = @{ Own = $true; Link = $t; Type = "release"; Sha256 = ""; Installed = ""; Added = (Get-Date).ToString("yyyy-MM-dd") }
  $path = [Uri]::UnescapeDataString($u.AbsolutePath)
  if ($path -match '(?i)\.dll$') { $rec.Type = "file"; $rec.File = [IO.Path]::GetFileName($path) }
  elseif ($path -match '(?i)\.zip$') { $rec.Type = "zip" }
  elseif (-not $src) { throw "That link doesn't point at a DLL. Paste the DLL's page (like https://github.com/someone/SomeDll), the .dll file itself, or a .zip with it." }
  if ($src) { foreach ($k in @("Kind", "Host", "Prefix", "Owner", "Repo", "Page")) { $rec[$k] = $src[$k] } }
  else { $rec.Page = $t; $rec.Host = $u.Host -replace '^www\.', '' }
  if ($rec.Type -eq "release") {
    $segs = @($u.AbsolutePath.Trim('/') -split '/' | ForEach-Object { [Uri]::UnescapeDataString($_) })
    $i = [Array]::IndexOf($segs, "releases")
    if ($i -ge 0 -and $i + 2 -lt $segs.Count -and $segs[$i + 1] -eq "tag") { $rec.FixedTag = $segs[$i + 2] }
  }
  $rec.From = $(if ($rec.Owner) { "you: {0}, {1}" -f $rec.Owner, $rec.Host } else { "you: " + $rec.Host })

  # try it: download it once and look inside
  & $say ("Trying {0} ..." -f $t) "dim"
  $temp = Join-Path $game ("DLL-download-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
  New-Item -ItemType Directory -Path $temp | Out-Null
  try {
    try { Resolve-OwnDll $rec } catch { throw (Get-WebWhy $_ $rec) }
    if ($rec.Url) {
      if (-not $rec.File) { $rec.File = [IO.Path]::GetFileName([Uri]::UnescapeDataString(([Uri]$rec.Url).AbsolutePath)) }
      $got = Join-Path $temp "probe.dll"
      try { Save-Url $rec.Url $got 120 } catch { throw ("couldn't download it - " + (Get-WebWhy $_ $rec)) }
    } else {
      try { $pkg = @(Get-Zip $rec.Archive (Join-Path $temp "zip"))[-1] } catch { throw ("couldn't download or unpack the .zip - " + (Get-WebWhy $_ $rec)) }
      $hint = $(if ($rec.Repo) { $rec.Repo } else { [IO.Path]::GetFileNameWithoutExtension($path) })
      $f = Find-ZipDll $pkg "" $hint
      if (-not $f) { throw "there is no .dll in that .zip." }
      $others = @(Get-ChildItem -Path $pkg -Recurse -File -Filter "*.dll" | Where-Object { $_.FullName -ne $f.FullName } | ForEach-Object { $_.Name })
      if ($others.Count) { & $say ("  The .zip has more DLLs: {0} is used ({1} left out). Want another? Paste a link to that .dll itself." -f $f.Name, ($others -join ", ")) "warn" }
      $rec.File = $f.Name
      $got = $f.FullName
    }
    if ($rec.File -notmatch '(?i)^[^\\/:*?"<>|]+\.dll$') { throw "the download isn't named like a DLL (" + $rec.File + ")." }
    if (-not (Test-Dll $got)) { throw "the download is not a DLL (is the link the download itself, not a web page?)." }
    if ($OWNNOT -contains $rec.File.ToLower()) { throw ("{0} is loaded by Windows or VanillaFixes by its own name - it never goes in dlls.txt, so this tool doesn't handle it. Put it in the game folder yourself." -f $rec.File) }
    $ours = @($DLLS | Where-Object { $_.File -and (Split-Path $_.File -Leaf) -ieq $rec.File })
    if ($ours.Count) { throw ("{0} is in the list already ({1}) - tick it there." -f $rec.File, $ours[0].Name) }
    $mine = @($script:own | Where-Object { $_.File -ieq $rec.File })
    if ($mine.Count) { throw ("{0} is in your own list already (from {1}). Remove that one first (right-click it)." -f $rec.File, $mine[0].Link) }
    $rec.Name = [IO.Path]::GetFileNameWithoutExtension($rec.File)
    & $say ("  Found {0} {1} (SHA-256 {2})." -f $rec.File, $rec.Tag, (Get-Sha $got)) "dim"
  } finally {
    Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
  }
  $rec.Url = $null; $rec.Archive = $null
  [void]$script:own.Add($rec)
  Save-OwnDlls $game
  return $rec
}
# out of your list; $unlist = also out of dlls.txt (the file stays, so the game simply stops loading it)
function Remove-OwnDll([string]$game, $rec, [bool]$unlist, $say) {
  $script:own.Remove($rec)
  Save-OwnDlls $game
  if (-not $unlist) { & $say ("{0}: taken off your list (still in dlls.txt, so the game still loads it)." -f $rec.Name) "good"; return }
  $list = Join-Path $game "dlls.txt"
  if (-not (Test-Path $list)) { return }
  $all = [IO.File]::ReadAllLines($list)
  $keep = @($all | Where-Object { $_.Trim() -ine $rec.File })
  if ($keep.Count -ne $all.Count) {
    if (-not (Test-Path "$list.pfui-backup")) { Copy-Item $list "$list.pfui-backup" }
    [IO.File]::WriteAllLines($list, [string[]]$keep)
    try { Write-DllCache $game } catch { }
  }
  & $say ("{0}: taken off your list and out of dlls.txt - the game no longer loads it ({1} stays in the game folder)." -f $rec.Name, $rec.File) "good"
}


# ------------------------------------------------------------------ DMorph packs (3.0.0, 15 Dec 2026)
# DmorphOcto's ported models as packs you pick (Core, Races, Weapons and extras, Later armour per race, Creatures),
# downloaded from the dmorphpacks bucket on Cloudflare R2 (packs.json lists each archive's size and SHA-256).
# They are named Data\patch-Z-octo-<pack>.mpq: no single patch letter is used, so HD texture packs (Project Reforged:
# patch-A..E, T) fit beside them. The game only loads such names with DmorphHelper's archive switch, the file
# DmorphHelper_Archives.txt next to WoW.exe (the helper also lifts the game's limit of 64 archives to 256).
# Old DMorph patches (patch-?.mpq with DmorphPort.txt inside) can be removed here; nothing else in Data is ever touched.
$PACKSURL = "https://pub-d6355cde372543b28b7731b86b8bca26.r2.dev/packs.json"
$PACKSTATE = "DMorph-packs.json"        # in the game folder: which packs are in and each file's SHA-256
$PACKSWITCH = "DmorphHelper_Archives.txt"
# (3.3.1, 16 Dec 2026, Rag: #132 at 00477D15 at "Retrieving character list" on a fresh pack install) the packs carry
# 512x512 (HD) skins for the ported races; DmorphHelper switches the game's skin painter to 512 only when
# DmorphHelper_HD.txt is next to WoW.exe. Without it the painter writes 512-wide pieces into a 256 picture = crash.
# DmorphOcto's own tools\install_helper.ps1 always wrote it; the installer never did. Written on every pack install
# and whenever the window opens with packs in Data.
$PACKHD = "DmorphHelper_HD.txt"
# (3.5.2, 22 Dec 2026: #132 at 00477FE8 some seconds after every login) The HD skin needs EVERY painted texture at double
# size, the game's own clothes too, and those copies are in "items" (Armour pieces). A race pack without it, or a
# download that stopped before it, left the HD skin on with normal-size clothes = the painter reads past the picture.
# So: these three always go in, first, and both switch files are there only while all three are. Without them the game
# loads no pack at all and keeps its normal skin, which is safe.
$PACKBASE = @("core", "shared", "items")
$VHURL = "https://github.com/isfir/VanillaHelpers/releases/download/v1.1.2/VanillaHelpers.dll"   # (as install-linux.sh)
$VHSHA = "1E74DDF6484C23482550D5F9E5F9D291085C4AC538D3B3ED9D87155521841196"; $VHSIZE = 254976
function Test-PackBase([string]$game, $man) {
  $data = Join-Path $game "Data"
  foreach ($id in $PACKBASE) {
    $names = @()
    if ($man) { $names = @($man.packs | Where-Object { $_.id -eq $id } | ForEach-Object { $_.files } | ForEach-Object { $_.name } | Where-Object { $_ -match ("^patch-Z-octo-{0}(-\d+)?\.mpq$" -f $id) }) }
    if ($names.Count) { foreach ($n in $names) { if (-not (Test-Path -LiteralPath (Join-Path $data $n))) { return $false } } }
    elseif (-not @(Get-ChildItem -LiteralPath $data -File -Filter ("patch-Z-octo-{0}*.mpq" -f $id) -ErrorAction SilentlyContinue).Count) { return $false }
  }
  return $true
}
# Both switch files on when the three base packs are in, else both off. $man may be $null (no internet yet).
function Sync-PackSwitches([string]$game, $man, $say) {
  $sw = Join-Path $game $PACKSWITCH
  if (Test-PackBase $game $man) {
    if (-not (Test-Path -LiteralPath $sw)) { Set-Content -LiteralPath $sw -Value "DMorph packs: lets the game load Data\patch-Z-octo-*.mpq. The Octo Installer's Purge removes it." -Encoding ASCII }
    Set-PackHD $game $say
    return
  }
  $on = (Test-Path -LiteralPath $sw) -or (Test-Path -LiteralPath (Join-Path $game $PACKHD))
  Remove-Item -LiteralPath $sw, (Join-Path $game $PACKHD) -Force -ErrorAction SilentlyContinue
  if ($on -and $say) { & $say "DMorph packs are switched off until Core, Shared and Armour pieces are all in (the game would crash without them)." "warn" }
}
function Set-PackHD([string]$game, $say) {
  $p = Join-Path $game $PACKHD
  if (Test-Path -LiteralPath $p) { return }
  [IO.File]::WriteAllText($p, "DMorph HD skin: delete this file to go back to the normal 256x256 skin.")
  if ($say) { & $say "DmorphHelper: HD skin turned on (the packs' race skins need it)." "good" }
}
$PACKMARKER = "DmorphPort.txt"
try {
  Add-Type -Language CSharp -TypeDefinition @'
using System; using System.IO; using System.Text;
namespace Octo {
  // Just enough MPQ (v1) to ask "does this archive hold this file?", without unpacking anything.
  public static class MpqLook {
    static uint[] crypt;
    static void Init() {
      if (crypt != null) return;
      crypt = new uint[0x500]; uint seed = 0x00100001;
      for (int i = 0; i < 0x100; i++) for (int j = i, k = 0; k < 5; k++, j += 0x100) {
        seed = (seed * 125 + 3) % 0x2AAAAB; uint a = (seed & 0xFFFF) << 16;
        seed = (seed * 125 + 3) % 0x2AAAAB; crypt[j] = a | (seed & 0xFFFF);
      }
    }
    static uint Hash(string s, int t) {
      Init(); uint s1 = 0x7FED7FED, s2 = 0xEEEEEEEE;
      foreach (char c0 in s.ToUpperInvariant()) { uint c = (uint)c0; s1 = crypt[t * 0x100 + c] ^ (s1 + s2); s2 = c + s1 + s2 + (s2 << 5) + 3; }
      return s1;
    }
    public static bool Has(string path, string name) {
      using (var f = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
        var head = new byte[4096]; int got = f.Read(head, 0, head.Length); int off = -1;
        for (int i = 0; i + 32 <= got; i += 512) if (head[i] == 'M' && head[i + 1] == 'P' && head[i + 2] == 'Q' && head[i + 3] == 0x1A) { off = i; break; }
        if (off < 0) return false;
        uint hto = BitConverter.ToUInt32(head, off + 16), hte = BitConverter.ToUInt32(head, off + 24);
        if (hte == 0 || hte > (1u << 20)) return false;
        var raw = new byte[hte * 16]; f.Seek(off + hto, SeekOrigin.Begin);
        int r = 0; while (r < raw.Length) { int k = f.Read(raw, r, raw.Length - r); if (k <= 0) return false; r += k; }
        uint key = Hash("(hash table)", 3), seed = 0xEEEEEEEE;
        var t = new uint[hte * 4];
        for (int i = 0; i < t.Length; i++) {
          seed += crypt[0x400 + (key & 0xFF)]; uint v = BitConverter.ToUInt32(raw, i * 4) ^ (key + seed);
          key = ((~key << 0x15) + 0x11111111) | (key >> 0x0B); seed = v + seed + (seed << 5) + 3; t[i] = v;
        }
        uint h0 = Hash(name, 0) % hte, a = Hash(name, 1), b = Hash(name, 2);
        for (uint n = 0, i = h0; n < hte; n++, i = (i + 1) % hte) {
          if (t[i * 4 + 3] == 0xFFFFFFFF) return false;
          if (t[i * 4] == a && t[i * 4 + 1] == b && t[i * 4 + 3] != 0xFFFFFFFE) return true;
        }
        return false;
      }
    }
  }
}
'@
} catch { }

# the game in THIS folder running? (another copy of WoW elsewhere doesn't matter; no path readable = assume it is)
function Test-GameRunning([string]$game) {
  $exe = [IO.Path]::GetFullPath((Join-Path $game "WoW.exe"))
  foreach ($p in @(Get-Process -Name "WoW" -ErrorAction SilentlyContinue)) {
    $path = $null; try { $path = $p.Path } catch { }
    if ($path -and [IO.Path]::GetFullPath($path) -ieq $exe) { return $true }
    if (-not $path) {
      # (a game started as admin hides its path) a running WoW.exe can't be opened for writing
      try { $f = [IO.File]::Open($exe, "Open", "ReadWrite", "None"); $f.Close() } catch { return $true }
    }
  }
  return $false
}
# (2 Jan 2027) DMorph-hold.txt next to WoW.exe = a test build of DMorph is in this game folder; the file holds the SHA-256 of
# the helper players had at that time. Nothing of DMorph's packs or helper is touched while packs.json still names that
# helper. As soon as it names another one (the release is out) the hold is over and the file goes.
$PACKHOLD = "DMorph-hold.txt"
$PACKHOLDTEXT = "A test build of DMorph is in this game folder, so nothing was changed. Delete $PACKHOLD next to WoW.exe to go back to the released version."
function Test-PackHold([string]$game, $man) {
  $p = Join-Path $game $PACKHOLD
  if (-not (Test-Path -LiteralPath $p)) { return $false }
  $was = @(Get-Content -LiteralPath $p | Where-Object { $_ -match '^[0-9A-Fa-f]{64}$' })[0]
  $x = @($man.extras | Where-Object { $_.id -eq "helper" })[0]
  if ($was -and $x -and $x.file.sha256 -ine $was) { Remove-Item -LiteralPath $p -Force; return $false }
  return $true
}
function Get-PackManifest {
  if ($PackManifest) { return (Get-Content -LiteralPath $PackManifest -Raw | ConvertFrom-Json) }   # (tests: a local packs.json)
  $r = Invoke-WebRequest -Uri ($PACKSURL + "?t=" + [DateTime]::UtcNow.Ticks) -UseBasicParsing -Headers $headers -TimeoutSec 60
  $m = ([Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())) | ConvertFrom-Json
  if ($m.format -ne 1) { throw "packs.json is a newer format - update the Octo Installer first." }
  return $m
}
function Read-PackState([string]$game) {
  $p = Join-Path $game $PACKSTATE
  $s = @{}
  if (Test-Path -LiteralPath $p) { try { (Get-Content -LiteralPath $p -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $s[$_.Name] = $_.Value } } catch { } }
  return $s
}
function Save-PackState([string]$game, $state) {
  ($state | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Join-Path $game $PACKSTATE) -Encoding UTF8
}
# What this PC has of a pack: "in" (every archive, same size and SHA-256 as packs.json), "update", "part" or "".
function Get-PackHave([string]$game, $pack, $state) {
  $data = Join-Path $game "Data"
  $have = 0; $same = 0
  foreach ($f in $pack.files) {
    $p = Join-Path $data $f.name
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $have++
    $st = $state[$f.name]
    if ($st -and $st.sha256 -eq $f.sha256 -and $st.size -eq (Get-Item -LiteralPath $p).Length) { $same++ }
  }
  if ($have -eq 0) { return "" }
  if ($same -eq @($pack.files).Count) { return "in" }
  if ($have -eq @($pack.files).Count) { return "update" }
  return "part"
}
# Every old DMorph archive in Data: patch*.mpq with DmorphPort.txt inside that isn't one of the packs.
function Find-OldDmorphPatches([string]$game) {
  $data = Join-Path $game "Data"
  if (-not (Test-Path -LiteralPath $data)) { return @() }
  return @(Get-ChildItem -LiteralPath $data -File | Where-Object {
    $_.Name -match '^patch.*\.mpq$' -and $_.Name -notmatch '^patch-(Z-octo|hd|Z-zhd)-' -and $(try { [Octo.MpqLook]::Has($_.FullName, $PACKMARKER) } catch { $false })
  })
}
# The ticked packs plus what they need (core, shared and items always, and first: see $PACKBASE).
function Resolve-Packs($man, [string[]]$ids) {
  $byId = @{}; foreach ($p in $man.packs) { $byId[$p.id] = $p }
  $want = New-Object System.Collections.Generic.List[string]
  $todo = New-Object System.Collections.Generic.Queue[string]
  foreach ($i in $PACKBASE + $ids) { if ($byId.ContainsKey($i)) { $todo.Enqueue($i) } }
  while ($todo.Count) {
    $i = $todo.Dequeue()
    if ($want.Contains($i)) { continue }
    $want.Add($i)
    foreach ($n in @($byId[$i].needs)) { if ($n -and $byId.ContainsKey($n)) { $todo.Enqueue($n) } }
  }
  return @(@($man.packs | Where-Object { $PACKBASE -contains $_.id }) + @($man.packs | Where-Object { $want.Contains($_.id) -and $PACKBASE -notcontains $_.id }))
}
# One file from the bucket into $dest: resumes a .part left by a broken download, checks the SHA-256.
function Get-PackFile([string]$url, [string]$dest, [long]$size, [string]$sha, $say, [string]$label) {
  $part = $dest + ".part"
  for ($try = 1; $try -le 5; $try++) {
    $from = $(if (Test-Path -LiteralPath $part) { (Get-Item -LiteralPath $part).Length } else { 0 })
    if ($from -gt $size) { Remove-Item -LiteralPath $part; $from = 0 }
    if ($from -lt $size) {
      try {
        $req = [Net.HttpWebRequest]::Create($url)
        $req.UserAgent = "Octo-Installer"
        $req.Timeout = 60000; $req.ReadWriteTimeout = 120000
        if ($from -gt 0) { $req.AddRange([long]$from) }
        $resp = $req.GetResponse()
        $append = ($from -gt 0 -and [int]$resp.StatusCode -eq 206)
        if (-not $append) { $from = 0 }
        $in = $resp.GetResponseStream()
        $out = New-Object IO.FileStream($part, $(if ($append) { [IO.FileMode]::Append } else { [IO.FileMode]::Create }), [IO.FileAccess]::Write)
        try {
          $buf = New-Object byte[] (1MB); $done = $from; $tick = [DateTime]::Now; $t0 = [DateTime]::Now; $start = $from
          while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            $out.Write($buf, 0, $n); $done += $n; $script:packDone = [long]$done   # (the HD tab's bar)
            if (([DateTime]::Now - $tick).TotalSeconds -ge 3) {
              $tick = [DateTime]::Now
              $rate = ($done - $start) / [Math]::Max(1, ([DateTime]::Now - $t0).TotalSeconds)
              & $say ("  {0}: {1:0}% ({2:0} of {3:0} MB, {4:0.0} MB/s)" -f $label, (100.0 * $done / $size), ($done / 1MB), ($size / 1MB), ($rate / 1MB)) "dim"
            }
            if ($script:uiUp) { [Windows.Forms.Application]::DoEvents() }
          }
        } finally { $out.Close(); $in.Close(); $resp.Close() }
      } catch {
        & $say ("  {0}: the download stopped ({1}) - trying again ({2} of 5)..." -f $label, $_.Exception.Message, $try) "warn"
        Start-Sleep -Seconds (3 * $try)
        continue
      }
    }
    if ((Get-Item -LiteralPath $part).Length -ne $size) { continue }
    if ((Get-HdSha $part) -ne $sha) { Remove-Item -LiteralPath $part; & $say ("  {0}: the file came down damaged - downloading it again..." -f $label) "warn"; continue }
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Force }
    Move-Item -LiteralPath $part -Destination $dest
    return
  }
  throw ("{0}: couldn't download it (5 tries)." -f $label)
}
# DmorphHelper with the archive switch (any helper whose DLL names DmorphHelper_Archives.txt), in dlls.txt.
function Install-PackHelper([string]$game, $man, [string]$stamp, $say) {
  $dll = Join-Path $game "DmorphHelper.dll"
  $ok = $false
  $x = @($man.extras | Where-Object { $_.id -eq "helper" })[0]
  if (-not $x) { throw "packs.json has no helper." }
  # (3.1.2) the helper the packs list names: a newer DMorph needs its newer helper (v38: morphs without hovering),
  # so any other copy is replaced (kept in DLL-backups); before, only one without the pack switch was.
  if (Test-Path -LiteralPath $dll) { $ok = (Get-FileHash -LiteralPath $dll -Algorithm SHA256).Hash -eq $x.file.sha256 }
  if (-not $ok) {
    $tmp = Join-Path $env:TEMP ("DmorphHelper." + $stamp + ".dll")
    Get-PackFile ($man.baseUrl + $x.file.key) $tmp $x.file.size $x.file.sha256 $say "DmorphHelper"
    $had = Test-Path -LiteralPath $dll
    if ($had) {
      $backups = Join-Path $game "DLL-backups"
      if (-not (Test-Path $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
      Copy-Item -LiteralPath $dll (Join-Path $backups ("DmorphHelper.dll.{0}.bak" -f $stamp)) -Force
    }
    Move-Item -LiteralPath $tmp -Destination $dll -Force
    & $say $(if ($had) { "DmorphHelper: updated to the newest (the old one is in DLL-backups)." } else { "DmorphHelper: in (it lets the game load the packs)." }) "good"
  }
  # (3.5.2, 22 Dec 2026: a player whose dlls.txt held DmorphHelper alone crashed at 00477FE8 after every login)
  # VanillaHelpers too, in the folder AND the list: morphs need it, and its paint hooks skip a picture that doesn't fit.
  $vh = Join-Path $game "VanillaHelpers.dll"
  if (-not (Test-Path -LiteralPath $vh)) {
    Get-PackFile $VHURL $vh $VHSIZE $VHSHA $say "VanillaHelpers"
    & $say "VanillaHelpers: in (the packs need it)." "good"
  }
  $list = Join-Path $game "dlls.txt"
  $lines = @(); if (Test-Path -LiteralPath $list) { $lines = @(Get-Content -LiteralPath $list) }
  $hasVh = @($lines | Where-Object { $_.Trim() -ieq "VanillaHelpers.dll" }).Count -gt 0
  $hasDh = @($lines | Where-Object { $_.Trim() -ieq "DmorphHelper.dll" }).Count -gt 0
  if (-not ($hasVh -and $hasDh)) {
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($l in $lines) {
      $n = $l.Trim()
      if (-not $hasVh -and $n -ieq "DmorphHelper.dll") { $out.Add("VanillaHelpers.dll") }
      $out.Add($l)
      if (-not $hasDh -and $n -ieq "VanillaHelpers.dll") { $out.Add("DmorphHelper.dll"); $hasDh = $true }
    }
    if (-not $hasVh -and -not $hasDh) { $out.Add("VanillaHelpers.dll"); $out.Add("DmorphHelper.dll") }
    Set-Content -LiteralPath $list -Value $out -Encoding ASCII
    & $say "VanillaHelpers and DmorphHelper: in dlls.txt." "good"
  }
  Sync-PackSwitches $game $man $say
}
function Install-PackAddon([string]$game, $man, [string]$stamp, $say) {
  $x = @($man.extras | Where-Object { $_.id -eq "addon" })[0]
  if (-not $x) { return }
  $dst = Join-Path $game "Interface\AddOns\DMorph_Ported"
  $state = Read-PackState $game
  if ((Test-Path -LiteralPath $dst) -and $state["addon"] -and $state["addon"].sha256 -eq $x.file.sha256) { return }
  $zip = Join-Path $env:TEMP ("DMorph_Ported." + $stamp + ".zip")
  Get-PackFile ($man.baseUrl + $x.file.key) $zip $x.file.size $x.file.sha256 $say "DMorph_Ported"
  $tmp = Join-Path $env:TEMP ("DMorph_Ported." + $stamp)
  Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
  $src = Join-Path $tmp "DMorph_Ported"
  if (-not (Test-Path -LiteralPath (Join-Path $src "DMorph_Ported.toc"))) { throw "DMorph_Ported.zip has no DMorph_Ported.toc." }
  if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
  Move-Item -LiteralPath $src -Destination $dst
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
  $state = Read-PackState $game
  $state["addon"] = @{ sha256 = $x.file.sha256; size = $x.file.size }
  Save-PackState $game $state
  & $say "DMorph_Ported (the list of ported models DmorphOcto reads): in." "good"
}
# (3.5.4, 23 Dec 2026, user: the packs tab put every pack in but not the addon itself) the newest DmorphOcto, the same
# way the Addons tab does it (followed for updates, the old copy in the backups). OctoLauncher's own copy is left alone.
# -> "in" (newest now), "launcher" (its copy stays), "old" (couldn't update, theirs stays), "no" (still missing)
function Install-DmorphAddon([string]$game, $say) {
  $dst = Join-Path $game "Interface\AddOns\DmorphOcto"
  $toc = Join-Path $dst "DmorphOcto.toc"
  $has = Test-Path -LiteralPath $toc
  if (Test-Path -LiteralPath (Join-Path $dst ".git")) {
    & $say ("DmorphOcto addon {0}: OctoLauncher keeps this one up to date, so update it there." -f (Get-TocVersion $toc)) "info"
    return "launcher"
  }
  try {
    $link = @($OURADDONS | Where-Object { $_.Folder -eq "DmorphOcto" })[0].Url
    $src = ConvertTo-Source $link
    $all = Read-AddonList $game
    $rec = @($all | Where-Object { $_.Host -eq $src.Host -and $_.Owner -ieq $src.Owner -and $_.Repo -ieq $src.Repo })[0]
    $new = -not $rec
    if ($new) {
      $rec = @{ Kind = $src.Kind; Host = $src.Host; Prefix = $src.Prefix; Owner = $src.Owner; Repo = $src.Repo; Branch = $src.Branch
                Page = $src.Page; Folders = @(); Name = $src.Repo; Version = ""; Sha = ""; Date = ""; Latest = ""; LatestDate = ""
                LatestMessage = ""; Installed = ""; Checked = ""; Error = "" }
    }
    $latest = $null
    try { $latest = Get-Latest $rec }
    catch {
      if ($has) { throw (Get-WebWhy $_ $rec) }
      # GitHub's hourly limit for checks doesn't count for the download itself
      $latest = @{ Sha = "refs/heads/main"; Date = ""; Message = ""; Branch = "main" }
    }
    if ($has -and $rec.Sha -and $rec.Sha -eq $latest.Sha) {
      & $say ("DmorphOcto addon {0}: you have the newest." -f (Get-TocVersion $toc)) "good"
      return "in"
    }
    [void](Install-GitAddon $game $rec $latest $all $say)
    if ($new) { [void]$all.Add($rec) }
    Save-AddonList $game $all
    return "in"
  } catch {
    $why = $_.Exception.Message
    if (Test-Path -LiteralPath $toc) { & $say ("DmorphOcto addon: couldn't update it ({0}). Yours ({1}) stays." -f $why, (Get-TocVersion $toc)) "warn"; return "old" }
    & $say ("DmorphOcto addon: couldn't put it in ({0}). The packs do nothing without it: press Install again later, or use the Addons tab." -f $why) "bad"
    return "no"
  }
}
# (29 Dec 2026, Latebat: "another 30gb download?") The files of these packs that still have to download: not in, or not
# the version packs.json names. Install and the line under the list both count with this.
function Get-PackMissing([string]$game, $packs, $state) {
  $data = Join-Path $game "Data"
  foreach ($p in $packs) { foreach ($f in $p.files) {
    $st = $state[$f.name]; $at = Join-Path $data $f.name
    if (-not ($st -and $st.sha256 -eq $f.sha256 -and (Test-Path -LiteralPath $at) -and (Get-Item -LiteralPath $at).Length -eq $f.size)) { $f }
  } }
}
# Puts the ticked packs (and what they need) in; $removeOld also deletes the old DMorph patches; $addon = the newest
# DmorphOcto too (the Install button; the start-up check only updates the addons you follow).
function Install-Packs([string]$game, $man, [string[]]$ids, [bool]$removeOld, $say, [bool]$addon = $false) {
  if (Test-GameRunning $game) { throw "Close the game first." }
  if (Test-PackHold $game $man) { throw $PACKHOLDTEXT }
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $data = Join-Path $game "Data"
  $packs = Resolve-Packs $man $ids
  $state = Read-PackState $game
  $need = [long](Get-PackMissing $game $packs $state | Measure-Object -Property size -Sum).Sum
  $free = (New-Object IO.DriveInfo((Get-Item -LiteralPath $game).PSDrive.Name)).AvailableFreeSpace
  $all = $need + [long](Get-HdWaiting $game $man | Measure-Object -Property size -Sum).Sum   # (HD packs need some files more beside DMorph)
  if ($all -gt $free - 1GB) { throw ("Not enough room: {0:0.0} GB to download, {1:0.0} GB free on that drive." -f ($all / 1GB), ($free / 1GB)) }
  & $say ("{0} pack(s), {1:0.00} GB to download." -f $packs.Count, ($need / 1GB)) "info"
  Install-PackHelper $game $man $stamp $say
  # (3.3.0, Rag: crash at "Retrieving character list" after a fresh pack install) a fresh install is complete on its own:
  # VanillaFixes (it loads dlls.txt, so the helper) goes in when missing, and old DMorph patches ALWAYS go: old and new
  # together load the same tables and looks twice.
  try { [void](Install-VanillaFixes $game $env:TEMP $false $say) } catch { & $say ("VanillaFixes: not done - " + $_.Exception.Message) "bad" }
  $removeOld = $true
  $dm = $(if ($addon) { @(Install-DmorphAddon $game $say)[-1] } else { "" })
  Install-PackAddon $game $man $stamp $say
  foreach ($p in $packs) {
    $i = 0
    foreach ($f in $p.files) {
      $i++
      $dest = Join-Path $data $f.name
      $st = $state[$f.name]
      if ($st -and $st.sha256 -eq $f.sha256 -and (Test-Path -LiteralPath $dest) -and (Get-Item -LiteralPath $dest).Length -eq $f.size) { continue }
      $label = "{0} ({1} of {2})" -f $p.name, $i, @($p.files).Count
      & $say ("{0}: downloading {1:0} MB..." -f $label, ($f.size / 1MB)) "info"
      Get-PackFile ($man.baseUrl + $f.key) $dest $f.size $f.sha256 $say $label
      $state[$f.name] = @{ sha256 = $f.sha256; size = $f.size; pack = $p.id }
      Save-PackState $game $state
    }
    # a pack's old parts that packs.json no longer names (it was split differently)
    $names = @($p.files | ForEach-Object { $_.name })
    Get-ChildItem -LiteralPath $data -Filter ("patch-Z-octo-{0}*.mpq" -f $p.id) | Where-Object { $_.Name -match ("^patch-Z-octo-{0}(-\d+)?\.mpq$" -f [regex]::Escape($p.id)) -and $names -notcontains $_.Name } | ForEach-Object {
      Remove-Item -LiteralPath $_.FullName -Force; $state.Remove($_.Name); & $say ("  {0}: an old part removed." -f $_.Name) "dim"
    }
    Save-PackState $game $state
    & $say ("{0}: in." -f $p.name) "good"
    if ($PACKBASE -contains $p.id) { Sync-PackSwitches $game $man $null }
  }
  if ($removeOld) {
    $old = Find-OldDmorphPatches $game
    foreach ($o in $old) { Remove-Item -LiteralPath $o.FullName -Force; & $say ("Old DMorph patch removed: {0} ({1:0} MB)." -f $o.Name, ($o.Length / 1MB)) "good" }
  }
  Sync-HdPatches $game $man $say
  try { Sync-HdNames $game $man $say $true } catch { & $say ("HD packs: not finished - {0} Press Install on the HD packs tab to try again." -f $_.Exception.Message) "bad" }
  try { Write-PackStatus $game (Get-PackDue $game $man) } catch { }
  if ($dm -eq "no") { return ("DMorph packs: done ({0} pack(s)), but the DmorphOcto addon is still MISSING (see above)." -f $packs.Count) }
  return ("{1}: done ({0} pack(s)). Start the game as usual." -f $packs.Count, $(if ($dm -eq "in") { "DMorph addon and packs" } else { "DMorph packs" }))
}
# Takes ticked packs out (the base packs stay: only Clear-AllPacks takes those).
function Remove-Packs([string]$game, $man, [string[]]$ids, $say) {
  if (Test-GameRunning $game) { throw "Close the game first." }
  $data = Join-Path $game "Data"
  $state = Read-PackState $game
  foreach ($p in @($man.packs | Where-Object { $ids -contains $_.id })) {
    if ($PACKBASE -contains $p.id) { & $say ("{0}: stays - every other pack needs it. Remove all packs takes it out too." -f $p.name) "warn"; continue }
    Get-ChildItem -LiteralPath $data -Filter ("patch-Z-octo-{0}*.mpq" -f $p.id) | Where-Object { $_.Name -match ("^patch-Z-octo-{0}(-\d+)?\.mpq$" -f [regex]::Escape($p.id)) } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force; $state.Remove($_.Name) }
    & $say ("{0}: removed." -f $p.name) "good"
  }
  Save-PackState $game $state
  try { Write-PackStatus $game (Get-PackDue $game $man) } catch { }
}
# Everything DMorph out of Data: every pack, every old DMorph patch, the switch file and the pack list. Addons stay, and
# so do HD packs (they get the names they have without DMorph; $man = the pack list, when there is one).
function Clear-AllPacks([string]$game, $say, $man = $null) {
  if (Test-GameRunning $game) { throw "Close the game first." }
  $data = Join-Path $game "Data"
  $n = 0; $mb = 0
  foreach ($f in @(Get-ChildItem -LiteralPath $data -File -Filter "patch-Z-octo-*.mpq") + @(Find-OldDmorphPatches $game)) { $mb += $f.Length / 1MB; Remove-Item -LiteralPath $f.FullName -Force; $n++ }
  Get-ChildItem -LiteralPath $data -File -Filter "patch-Z-octo-*.part" -ErrorAction SilentlyContinue | Remove-Item -Force
  Restore-HdPatches $game $say $man
  Remove-Item -LiteralPath (Join-Path $game $PACKSWITCH), (Join-Path $game $PACKHD) -Force -ErrorAction SilentlyContinue   # (3.5.2: the HD skin too, else the game's own clothes crash it)
  Remove-Item -LiteralPath (Join-Path $game $PACKSTATE) -ErrorAction SilentlyContinue
  & $say ("Purged: {0} DMorph archive(s), {1:0.0} GB freed. The switch files are gone; your addons are untouched." -f $n, ($mb / 1024)) "good"
}

# (3.1.0, 15 Dec 2026) Packs this PC has that packs.json now has a newer copy of: id, name, bytes to download.
function Get-PackDue([string]$game, $man) {
  $state = Read-PackState $game
  $due = @()
  $any = @($man.packs | Where-Object { (Get-PackHave $game $_ $state) -ne "" }).Count -gt 0
  foreach ($p in $man.packs) {
    $h = Get-PackHave $game $p $state
    # (3.5.2) a base pack that is missing while others are in is due too
    if ($h -ne "update" -and $h -ne "part" -and -not ($h -eq "" -and $any -and $PACKBASE -contains $p.id)) { continue }
    $size = 0
    foreach ($f in $p.files) { $st = $state[$f.name]; if (-not ($st -and $st.sha256 -eq $f.sha256)) { $size += $f.size } }
    $due += [pscustomobject]@{ id = $p.id; name = $p.name; size = $size }
  }
  return ,$due
}
# (3.1.0) Interface\AddOns\DMorph_Ported\PackStatus.lua: what DMorph tells you at login (PackNotice.lua there reads it).
function Write-PackStatus([string]$game, $due) {
  $dir = Join-Path $game "Interface\AddOns\DMorph_Ported"
  if (-not (Test-Path -LiteralPath $dir)) { return }
  $q = { param($s) '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }
  $rows = @($due | ForEach-Object { "  {{ id = {0}, name = {1}, mb = {2} }}," -f (& $q $_.id), (& $q $_.name), [int][Math]::Ceiling($_.size / 1MB) })
  $text = @("-- Written by the Octo Installer: DMorph packs with a newer version ready. Don't edit.",
    ("DMorphPackStatus = {{ checked = {0}, due = {{" -f (& $q (Get-Date -Format "yyyy-MM-dd HH:mm")))) + $rows + @("} }")
  Set-Content -LiteralPath (Join-Path $dir "PackStatus.lua") -Value $text -Encoding ASCII
}

# (3.2.0, 16 Dec 2026, user: "yes HD wins") HD PACK SUPPORT - for players who ALSO use the HD texture patches
# (patch-A: HD characters, patch-G: HD weapons/items, patch-U: HD armour textures). Without this, DMorph's packs load
# after those patches and overrule them: the HD look gets mixed with DMorph's or lost. With it:
#   - those exact HD files (size + SHA-256 from packs.json "hd") are renamed patch-Z-zhd-<letter>.mpq, so they load
#     AFTER every DMorph pack and win for the normal races and normal armour;
#   - patch-Z-zzhd.mpq (loads last) holds the tables both ship, merged: DMorph's, plus every row the HD patches change.
# Nothing happens for anyone without those HD files. Other versions of them are left alone (and said so).
# The names don't start with patch-Z-octo- on purpose: Purge must never delete someone's HD files (it renames them back).
function Get-HdState([string]$game, $man) {
  $hd = $man.hd
  $r = [pscustomobject]@{ known = $false; found = @(); other = @(); tablesOk = $false }
  if (-not $hd -or $man.hdswitch) { return $r }   # (2 Jan 2027: the HD packs of our own list took its place)
  $r.known = $true
  $data = Join-Path $game "Data"
  $need = 0; $have = 0
  foreach ($f in $hd.files) {
    if ($f.tables) { $need++ }
    $orig = Join-Path $data $f.name; $as = Join-Path $data $f.as
    if (Test-Path -LiteralPath $as) { $r.found += $f.name; if ($f.tables) { $have++ } }
    elseif (Test-Path -LiteralPath $orig) {
      if ((Get-Item -LiteralPath $orig).Length -eq [long]$f.size) { $r.found += $f.name; if ($f.tables) { $have++ } } else { $r.other += $f.name }
    }
  }
  $r.tablesOk = ($need -gt 0 -and $have -eq $need)
  return $r
}
function Sync-HdPatches([string]$game, $man, $say) {
  $hd = $man.hd
  if (-not $hd -or $man.hdswitch) { return }
  $data = Join-Path $game "Data"
  $state = Read-PackState $game
  # Each HD file: moved (already renamed), match (the exact version, own name), other (another version) or none.
  # The ones that ship game tables (A, G) only move all together WITH the merged tables: one of them moved alone
  # would replace DMorph's whole tables and break the ported races. Files without tables (U) move on their own.
  $how = @{}
  foreach ($f in $hd.files) {
    $orig = Join-Path $data $f.name; $as = Join-Path $data $f.as
    $how[$f.name] = $(if (Test-Path -LiteralPath $as) { "moved" }
      elseif (-not (Test-Path -LiteralPath $orig)) { "none" }
      elseif ((Get-Item -LiteralPath $orig).Length -eq [long]$f.size -and (Get-Sha $orig) -eq $f.sha256) { "match" }
      else { "other" })
    if ($how[$f.name] -eq "other") { & $say ("HD pack support: {0} is a different version than the one DMorph was matched to - left as it is (DMorph's own files win over it)." -f $f.name) "warn" }
  }
  $tabFiles = @($hd.files | Where-Object { $_.tables })
  $ready = $tabFiles.Count -gt 0 -and -not @($tabFiles | Where-Object { $how[$_.name] -ne "moved" -and $how[$_.name] -ne "match" }).Count
  $t = $hd.tables; $tp = Join-Path $data $t.name
  if ($ready) {
    # the merged tables first: if the download fails, nothing has been renamed
    $st = $state[$t.name]
    if (-not ($st -and $st.sha256 -eq $t.sha256 -and (Test-Path -LiteralPath $tp) -and (Get-Item -LiteralPath $tp).Length -eq [long]$t.size)) {
      Get-PackFile ($man.baseUrl + $t.key) $tp ([long]$t.size) $t.sha256 $say "HD pack support"
      $state[$t.name] = @{ sha256 = $t.sha256; size = $t.size; pack = "hd" }
      Save-PackState $game $state
      & $say "HD pack support: in. Your HD patches and DMorph now work together (HD characters, items and armour + every DMorph morph)." "good"
    }
  }
  foreach ($f in $hd.files) {
    $orig = Join-Path $data $f.name; $as = Join-Path $data $f.as
    if ($how[$f.name] -eq "match" -and ($ready -or -not $f.tables)) {
      Move-Item -LiteralPath $orig -Destination $as
      & $say ("HD pack support: your HD patch {0} ({1}) now loads after the DMorph packs, so the HD look wins (file renamed to {2})." -f $f.name, $f.about, $f.as) "good"
    } elseif ($how[$f.name] -eq "moved" -and $f.tables -and -not $ready -and -not (Test-Path -LiteralPath $orig)) {
      Move-Item -LiteralPath $as -Destination $orig
      & $say ("HD pack support: {0} has its own name back (it can't win without the other HD patch beside it)." -f $f.name) "info"
    }
  }
  if (-not $ready) {
    if (Test-Path -LiteralPath $tp) {
      Remove-Item -LiteralPath $tp -Force; $state.Remove($t.name); Save-PackState $game $state
      & $say "HD pack support: taken out (the HD patches it was made for aren't all there any more)." "info"
    }
    $some = @($tabFiles | Where-Object { $how[$_.name] -ne "none" }).Count
    if ($some) { & $say ("HD pack support: needs {0} together (the exact versions), so the HD characters and items stay under DMorph's." -f (($tabFiles | ForEach-Object { $_.name }) -join " and ")) "warn" }
  }
}
# Purge: HD patches get their own names back, the merged tables go. (Rule: patch-Z-zhd-X.mpq <- patch-X.mpq.)
# (2 Jan 2027) The HD packs use such names too: Sync-HdNames sees to theirs, only what is left is of this older kind.
function Restore-HdPatches([string]$game, $say, $man = $null) {
  $data = Join-Path $game "Data"
  Sync-HdNames $game $man $say $false
  $packs = @(Get-HdKnown $game $man | ForEach-Object { Get-HdNames $_ })
  foreach ($f in @(Get-ChildItem -LiteralPath $data -File -Filter "patch-Z-zhd-*.mpq" -ErrorAction SilentlyContinue | Where-Object { $packs -notcontains $_.Name -and $_.Name -match "^patch-Z-zhd-[A-Z]\.mpq$" })) {
    $orig = Join-Path $data ("patch-" + $f.Name.Substring(12))
    if (-not (Test-Path -LiteralPath $orig)) { Move-Item -LiteralPath $f.FullName -Destination $orig; & $say ("HD patch {0}: its own name is back." -f (Split-Path $orig -Leaf)) "good" }
  }
  Remove-Item -LiteralPath (Join-Path $data "patch-Z-zzhd.mpq") -Force -ErrorAction SilentlyContinue
}

# ------------------------------------------------------------------ HD packs (2 Jan 2027)
# Project Reforged's HD graphics with our repairs, switched on and off in the game by DmorphHelper's HD switch. A player
# can have only these, only DMorph's packs, or both. The list is "hdswitch" in packs.json (a list without it = not out yet),
# the files lie in the same bucket as DMorph's packs.
# How they differ from DMorph's packs:
#   - HD characters and gear must load AFTER DMorph's packs: next to those they have another name (withDmorph) and need
#     merged game tables (only = "dmorph"), which must not be there without DMorph. Sync-HdNames keeps that right.
#   - a big file without its small ones (our repairs, the game tables) can break the game. So a pack's files are all
#     downloaded first (Data\<name>.<sha>.ready), then put in place, the small ones first; taking out goes the other way.
#   - the helper only loads them with DmorphHelper_HDSwitch.txt next to WoW.exe, and without DMorph's own switch file it
#     loads nothing but patch-hd-*.
# What is in has a file of its own, not DMorph-packs.json: an older installer reads that one and knows nothing of HD.
$HDRECORD = "HD-packs.json"
$HDSWITCHFILE = "DmorphHelper_HDSwitch.txt"
$HDKEEP = "HD-backups"                 # in the game folder: what we set aside, never deleted
$HDNOTOUT = "HD packs aren't out yet."
# DMorph's packs are in AND on. A DMorph install that stopped halfway is off: the helper then skips every patch-Z-* name,
# so HD has to keep the names it has alone until DMorph is whole (Sync-PackSwitches says when).
function Test-HdDmorph([string]$game) { return ((Test-Path -LiteralPath (Join-Path $game "Data\patch-Z-octo-core.mpq")) -and (Test-Path -LiteralPath (Join-Path $game $PACKSWITCH))) }
function Read-HdRecord([string]$game) {
  $s = @{}
  $p = Join-Path $game $HDRECORD
  if (Test-Path -LiteralPath $p) { try { (Get-Content -LiteralPath $p -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $s[$_.Name] = $_.Value } } catch { } }
  return $s
}
function Save-HdRecord([string]$game, $state) {
  ($state | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Join-Path $game $HDRECORD) -Encoding UTF8
}
function New-HdNote($f, [string]$pack, [string]$sha) { return @{ sha256 = $sha; size = $f.size; pack = $pack; only = $f.only; withDmorph = $f.withDmorph } }
# What the window shows while it works: one line and a bar. The functions only note it here, the HD packs tab draws it.
$script:packDone = [long]0; $script:hdWork = $null
function Set-HdWork([string]$text, [long]$done, [long]$of) { $script:packDone = [long]0; $script:hdWork = @{ text = $text; done = $done; of = $of } }
# Get-Sha in pieces: the window stays alive over a 2 GB file, and Windows' own SHA-256 is three times as fast.
function Get-HdSha([string]$path, [bool]$count = $false) {   # $count = the bar follows it
  $sha = New-Object Security.Cryptography.SHA256Cng
  $in = New-Object IO.FileStream($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
  try {
    $buf = New-Object byte[] (4MB)
    while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
      [void]$sha.TransformBlock($buf, 0, $n, $null, 0)
      if ($count) { $script:packDone += $n }
      if ($script:uiUp) { [Windows.Forms.Application]::DoEvents() }
    }
    [void]$sha.TransformFinalBlock($buf, 0, 0)
    return ([BitConverter]::ToString($sha.Hash) -replace "-", "")
  } finally { $in.Close(); $sha.Dispose() }
}
function Get-HdFree([string]$game) { return (New-Object IO.DriveInfo((Get-Item -LiteralPath $game).PSDrive.Name)).AvailableFreeSpace }
function Test-HdRoom([string]$game, [long]$need) {
  if ($need -le 0) { return }
  $free = Get-HdFree $game
  if ($need -gt $free - 1GB) { throw ("Not enough room: {0:0.0} GB needed, {1:0.0} GB free on that drive." -f (($need + 1GB) / 1GB), ($free / 1GB)) }   # (1 GB stays free)
}

# The files of a pack this player needs: our small ones first, the big ones last (see above). Big = Project Reforged's own,
# the ones with a name from before ("was").
function Get-HdFiles($pack, [bool]$dm) {
  $in = @($pack.files | Where-Object { $dm -or $_.only -ne "dmorph" })
  return @(@($in | Where-Object { -not $_.was }) + @($in | Where-Object { $_.was }))
}
function Get-HdSize($pack, [bool]$dm) { return [long](Get-HdFiles $pack $dm | Measure-Object -Property size -Sum).Sum }
function Get-HdName($f, [bool]$dm) { if ($dm -and $f.withDmorph) { return $f.withDmorph } return $f.name }
function Get-HdNames($f) { $f.name; if ($f.withDmorph) { $f.withDmorph } }
# What Data has of one file: is = "in" (the right one), "check" (its name and size, but never looked into: copied in by
# hand), "other" (another version) or ""; at = the name it has there.
function Get-HdLook([string]$game, $f, $state) {
  $r = @{ is = ""; at = "" }
  $st = $state[$f.name]
  foreach ($n in Get-HdNames $f) {
    $p = Join-Path $game ("Data\" + $n)
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $len = (Get-Item -LiteralPath $p).Length
    $is = $(if ($len -ne $f.size) { "other" } elseif ($st -and $st.sha256 -eq $f.sha256) { "in" } elseif ($st -and $st.size -eq $len) { "other" } else { "check" })
    if (-not $r.is -or ($r.is -eq "other" -and $is -ne "other")) { $r.is = $is; $r.at = $n }
  }
  return $r
}
# HD Switch 1.2.7 (and Project Reforged itself) call the same file patch-<letter>.mpq: its path when one of that size is there.
function Get-HdWas([string]$game, $f) {
  if (-not $f.was) { return "" }
  $p = Join-Path $game ("Data\" + $f.was)
  if ((Test-Path -LiteralPath $p) -and (Get-Item -LiteralPath $p).Length -eq $f.size) { return $p }
  return ""
}
# A pack on this PC: "in", "update", "part", "check" (all there, copied in by hand), "was" (from HD Switch 1.2.7) or "".
function Get-HdHave([string]$game, $pack, $state) {
  $dm = Test-HdDmorph $game
  $files = @(Get-HdFiles $pack $dm)
  $there = 0; $good = 0; $named = 0; $new = 0
  foreach ($f in $files) {
    $l = Get-HdLook $game $f $state
    if (-not $l.is) { continue }
    $there++
    if ($l.is -ne "other") { $good++ }
    if ($l.is -eq "check") { $new++ }
    if ($l.is -eq "in" -and $l.at -eq (Get-HdName $f $dm)) { $named++ }
  }
  if (-not $there) {
    if (@($files | Where-Object { Get-HdWas $game $_ }).Count) { return "was" }
    return ""
  }
  if ($named -eq $files.Count) {
    # (DMorph's packs taken out by hand: the tables made for them have to go too)
    if (-not $dm -and @($pack.files | Where-Object { $_.only -eq "dmorph" -and (Test-Path -LiteralPath (Join-Path $game ("Data\" + $_.name))) }).Count) { return "part" }
    return "in"
  }
  if ($good -eq $files.Count) { if ($new) { return "check" } return "part" }
  if ($there -eq $files.Count) { return "update" }
  return "part"
}
# The ticked packs and what they need, in the list's order.
function Resolve-HdPacks($man, [string[]]$ids) {
  $all = @($man.hdswitch.packs)
  $want = @($ids | Where-Object { $_ })
  do {
    $n = $want.Count
    foreach ($p in $all) { if ($want -contains $p.id) { foreach ($x in @($p.needs)) { if ($x -and $want -notcontains $x) { $want += $x } } } }
  } while ($want.Count -ne $n)
  return @($all | Where-Object { $want -contains $_.id })
}
# The files that still have to download. Ones copied in by hand or left by 1.2.7 are looked into first, so not counted.
function Get-HdToGet([string]$game, $packs, $state) {
  $dm = Test-HdDmorph $game
  foreach ($p in $packs) { foreach ($f in Get-HdFiles $p $dm) {
    if ((Get-HdLook $game $f $state).is -in @("in", "check") -or (Get-HdWas $game $f)) { continue }
    $f
  } }
}
# Packs this PC has with something to do: a newer version in the list, or a part missing.
function Get-HdDue([string]$game, $man) {
  $state = Read-HdRecord $game
  foreach ($p in @($man.hdswitch.packs | Where-Object { $_ })) {
    if ((Get-HdHave $game $p $state) -notin @("update", "part")) { continue }
    [pscustomobject]@{ id = $p.id; name = $p.name; size = [long](Get-HdToGet $game @($p) $state | Measure-Object -Property size -Sum).Sum }
  }
}

# patch-Z-zhd-<letter>.mpq was also the name of an older idea (see Get-HdState): files of that are not ours.
function Test-HdOldKind([string]$game) {
  $state = Read-HdRecord $game
  return (-not @($state.Keys | Where-Object { $_ -like "*.mpq" }).Count -and (Test-Path -LiteralPath (Join-Path $game "Data\patch-Z-zzhd.mpq")) -and -not (Test-Path -LiteralPath (Join-Path $game $HDSWITCHFILE)))
}
# Every HD file we know: from the list, from our record, and last by its name (no internet and nothing written down).
function Get-HdKnown([string]$game, $man) {
  if (Test-HdOldKind $game) { return }
  $seen = @{}
  $one = { param($pack, $name, $f, [bool]$big) foreach ($n in $name, $f.withDmorph) { if ($n) { $seen[$n] = $true } }
    [pscustomobject]@{ pack = $pack; name = $name; withDmorph = $f.withDmorph; only = $f.only; size = $f.size; sha256 = $f.sha256; big = $big } }
  foreach ($p in @($man.hdswitch.packs | Where-Object { $_ })) { foreach ($f in $p.files) { & $one $p.id $f.name $f ([bool]$f.was) } }
  $state = Read-HdRecord $game
  foreach ($k in @($state.Keys | Where-Object { $_ -like "*.mpq" -and -not $seen[$_] })) { & $one $state[$k].pack $k $state[$k] ($k -match "^patch-hd-[^HR]\.mpq$") }
  foreach ($i in @(Get-ChildItem -LiteralPath (Join-Path $game "Data") -File -Filter "patch-*hd-*.mpq" -ErrorAction SilentlyContinue)) {
    if ($seen[$i.Name] -or $i.Name -notmatch "^patch-(hd|Z-zhd)-([A-Z])(2?)\.mpq$") { continue }
    $late = $Matches[1] -ne "hd"; $x = $Matches[2].ToUpper(); $two = $Matches[3] -eq "2"
    if ($two) { & $one $x $i.Name @{ only = $(if ($late) { "dmorph" }) } $false; continue }
    if ($x -notin @("A", "G", "T")) { if (-not $late) { & $one $x $i.Name @{} ($x -notin @("H", "R")) }; continue }
    & $one $x "patch-hd-$x.mpq" @{ withDmorph = "patch-Z-zhd-$x.mpq" } $true
    # (beside DMorph it only works with its tables)
    if (-not $seen["patch-Z-zhd-${x}2.mpq"]) { & $one $x "patch-Z-zhd-${x}2.mpq" @{ only = "dmorph" } $false }
  }
}
# Those that are in Data, as files.
function Get-HdThere([string]$game, $known) {
  foreach ($f in $known) { foreach ($n in Get-HdNames $f) { $p = Join-Path $game ("Data\" + $n); if (Test-Path -LiteralPath $p) { Get-Item -LiteralPath $p } } }
}

# The ways a file in Data changes (the tests stop an install at every single one of them).
function Move-HdFile([string]$from, [string]$to) {
  if (-not (Test-Path -LiteralPath $to)) { Move-Item -LiteralPath $from -Destination $to; return }
  # over the old one in one step, so there is no moment without it
  try { [IO.File]::Replace($from, $to, [NullString]::Value) } catch { Remove-Item -LiteralPath $to -Force; Move-Item -LiteralPath $from -Destination $to }
}
function Remove-HdFile([string]$path) { Remove-Item -LiteralPath $path -Force }
function Move-ToHdKeep([string]$game, [string]$path) {
  $dir = Join-Path $game $HDKEEP
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $to = Join-Path $dir (Split-Path $path -Leaf)
  if (Test-Path -LiteralPath $to) { $to = Join-Path $dir ("{0}-{1}" -f (Get-Date -Format "yyyyMMdd-HHmmss-fff"), (Split-Path $path -Leaf)) }
  Move-Item -LiteralPath $path -Destination $to
}
# A finished download waits here. The SHA in its name: one of an older list is never taken for the new file.
function Get-HdStage([string]$game, $f) { return (Join-Path $game ("Data\{0}.{1}.ready" -f $f.name, $f.sha256.Substring(0, 8).ToLower())) }
function Clear-HdStages([string]$game, $man) {   # $man = keep the ones this list still wants
  $keep = @($man.hdswitch.packs | Where-Object { $_ } | ForEach-Object { $_.files } | ForEach-Object { Split-Path (Get-HdStage $game $_) -Leaf })
  Get-ChildItem -LiteralPath (Join-Path $game "Data") -File -Filter "patch-*.ready*" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^(patch-(hd|Z-zhd)-.+\.[0-9a-f]{8}\.ready)(\.part)?$" -and $keep -notcontains $Matches[1] } | Remove-Item -Force
}
function Get-HdDownload([string]$game, $man, $f, $say, [string]$label) {
  $tmp = Get-HdStage $game $f
  if ((Test-Path -LiteralPath $tmp) -and (Get-Item -LiteralPath $tmp).Length -eq $f.size) { return }   # (from the last try, checked then)
  & $say ("{0}: downloading {1:0} MB..." -f $label, ($f.size / 1MB)) "info"
  Get-PackFile ($man.baseUrl + $f.key) $tmp $f.size $f.sha256 $say $label
}
# One file into its place: $from = the new file (a finished download, or 1.2.7's same one under its old name); without it
# the right one is in Data already and at most needs its other name. Never there under two names.
function Set-HdFile([string]$game, $f, [string]$pack, [bool]$dm, [string]$from, $state) {
  $want = Join-Path $game ("Data\" + (Get-HdName $f $dm))
  foreach ($n in Get-HdNames $f) {
    $p = Join-Path $game ("Data\" + $n)
    if ($p -eq $want -or -not (Test-Path -LiteralPath $p)) { continue }
    if ((Test-Path -LiteralPath $want) -and ($from -or (Get-HdLook $game $f $state).at -ne $n)) { Remove-HdFile $p } else { Move-HdFile $p $want }
  }
  if (-not $from) { return }
  # (the old note goes first: stopped in between, the new file is looked into instead of downloaded again)
  if ($state[$f.name]) { $state.Remove($f.name); Save-HdRecord $game $state }
  Move-HdFile $from $want
  $state[$f.name] = New-HdNote $f $pack $f.sha256
  Save-HdRecord $game $state
}
# The switch file: there once a pack is completely in, gone with the last HD file.
function Sync-HdSwitchFile([string]$game, $man) {
  $p = Join-Path $game $HDSWITCHFILE
  if (-not @(Get-HdThere $game @(Get-HdKnown $game $man)).Count) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue; return }
  if (Test-Path -LiteralPath $p) { return }
  $state = Read-HdRecord $game
  if (@($man.hdswitch.packs | Where-Object { $_ -and (Get-HdHave $game $_ $state) -eq "in" }).Count) { Set-Content -LiteralPath $p -Value "HD packs: lets DmorphHelper load Data\patch-hd-*.mpq and switch them in the game. The Octo Installer's HD packs tab makes it and takes it away." -Encoding ASCII }
}
# The "dmorph" files missing beside the HD packs this player has (DMorph's packs came after them).
function Get-HdWaiting([string]$game, $man) {
  foreach ($p in @($man.hdswitch.packs | Where-Object { $_ })) {
    if (-not @(Get-HdThere $game @($p.files | Where-Object { $_.only -ne "dmorph" })).Count) { continue }
    foreach ($f in $p.files) { if ($f.only -eq "dmorph" -and -not (Test-Path -LiteralPath (Join-Path $game ("Data\" + $f.name)))) { [pscustomobject]@{ pack = $p.id; name = $p.name; file = $f; size = $f.size } } }
  }
}
# HD beside DMorph's packs and HD alone need other names (and the "dmorph" files). Puts that right after DMorph's packs came
# or went, however that happened. $fetch = also download the files DMorph makes necessary; without them the HD packs keep
# the names they have alone: DMorph's tables then win, which the game can run with. $man may be $null (no internet).
function Sync-HdNames([string]$game, $man, $say, [bool]$fetch) {
  $known = @(Get-HdKnown $game $man)
  if (@(Get-HdThere $game $known).Count) {
    $dm = Test-HdDmorph $game
    $state = Read-HdRecord $game
    if ($dm -and $fetch) {
      $get = @(Get-HdWaiting $game $man)
      if ($get.Count) {
        $miss = [long]($get | Measure-Object -Property size -Sum).Sum
        & $say ("HD packs: {0} file(s) that go with DMorph's packs ({1:0} MB)." -f $get.Count, ($miss / 1MB)) "info"
        Test-HdRoom $game $miss
        $sum = [long]0
        foreach ($g in $get) { Set-HdWork ("Downloading " + $g.name) $sum $miss; Get-HdDownload $game $man $g.file $say ("HD " + $g.name); $sum += $g.size }
        foreach ($g in $get) { Set-HdFile $game $g.file $g.pack $dm (Get-HdStage $game $g.file) $state }
      }
    }
    $n = 0
    foreach ($grp in @($known | Group-Object -Property pack)) {
      $extra = @($grp.Group | Where-Object { $_.only -eq "dmorph" })
      $late = $dm -and -not @($extra | Where-Object { -not (Test-Path -LiteralPath (Join-Path $game ("Data\" + $_.name))) }).Count
      foreach ($f in @($grp.Group | Where-Object { $_.withDmorph })) {
        $at = @(Get-HdThere $game @($f) | ForEach-Object { $_.Name })
        if (-not $at.Count -or ($at.Count -eq 1 -and $at[0] -eq (Get-HdName $f $late))) { continue }
        Set-HdFile $game $f $grp.Name $late "" $state; $n++
      }
      if (-not $dm) { foreach ($f in $extra) {
        $p = Join-Path $game ("Data\" + $f.name)
        if (Test-Path -LiteralPath $p) { Remove-HdFile $p; $n++ }
        if ($state[$f.name]) { $state.Remove($f.name); Save-HdRecord $game $state }
      } }
    }
    if ($n) { & $say $(if ($dm) { "HD packs: set up to work together with DMorph's packs." } else { "HD packs: set up to work without DMorph's packs." }) "good" }
  }
  Sync-HdSwitchFile $game $man
}

# ---- what HD Switch 1.2.7 left
# Its DLL does the job DmorphHelper does now, and the two must never run together. Only its line goes: the rest of dlls.txt
# stays byte for byte, and the DLL stays in the folder.
function Remove-HdToggle([string]$game, $say) {
  $list = Join-Path $game "dlls.txt"
  if (-not (Test-Path -LiteralPath $list)) { return }
  $enc = [Text.Encoding]::GetEncoding(28591)   # (one character per byte)
  $t = $enc.GetString([IO.File]::ReadAllBytes($list))
  $new = [regex]::Replace($t, '(?im)^(\xEF\xBB\xBF)?[ \t]*(?:[^\r\n#]*[\\/])?HDToggle\.dll[ \t]*(?:\r?\n|\r?\z)', '$1')
  if ($new -ceq $t) { return }
  $keep = Join-Path $game $HDKEEP
  if (-not (Test-Path -LiteralPath $keep)) { New-Item -ItemType Directory -Path $keep | Out-Null }
  Copy-Item -LiteralPath $list (Join-Path $keep ("dlls.txt." + (Get-Date -Format "yyyyMMdd-HHmmss"))) -Force
  [IO.File]::WriteAllBytes($list, $enc.GetBytes($new))
  try { Write-DllCache $game } catch { }
  & $say "HD Switch's old HDToggle.dll: taken out of dlls.txt, DmorphHelper does its job now (the old dlls.txt is in $HDKEEP)." "good"
}
# The very same files under their old names: f.name -> path. Looked into (size is not enough), then renamed, not downloaded.
function Find-HdWas([string]$game, $packs, $say) {
  $r = @{}
  $dm = Test-HdDmorph $game
  $all = @(foreach ($p in $packs) { foreach ($f in Get-HdFiles $p $dm) { if (Get-HdWas $game $f) { $f } } })
  if (-not $all.Count) { return $r }
  & $say ("Checking {0} HD file(s) you have from before ({1:0.0} GB): the right ones are renamed, not downloaded again. This can take a few minutes." -f $all.Count, (($all | Measure-Object -Property size -Sum).Sum / 1GB)) "info"
  $of = [long]($all | Measure-Object -Property size -Sum).Sum; $sum = [long]0
  foreach ($f in $all) {
    & $say ("  {0}..." -f $f.was) "dim"
    Set-HdWork "Checking the files you have" $sum $of; $sum += $f.size
    $p = Get-HdWas $game $f
    if ((Get-HdSha $p $true) -eq $f.sha256) { $r[$f.name] = $p }
  }
  return $r
}
# 1.2.7's own small packs, and the tables of our first HD tries: ours take their place.
function Move-HdAside([string]$game, $man, $say) {
  $data = Join-Path $game "Data"
  $go = @(foreach ($a in @($man.hdswitch.aside | Where-Object { $_ })) {
    $p = Join-Path $data $a.name
    if ((Test-Path -LiteralPath $p) -and (Get-Item -LiteralPath $p).Length -eq $a.size -and (Get-HdSha $p) -eq $a.sha256) { $a.name }
  })
  $go += @("patch-hd-zz.mpq", "patch-Z-zzhd.mpq" | Where-Object { Test-Path -LiteralPath (Join-Path $data $_) })
  foreach ($n in $go) { Move-ToHdKeep $game (Join-Path $data $n); & $say ("{0}: moved to {1}, the new HD packs have what was in it." -f $n, $HDKEEP) "good" }
}
# patch-<letter>.mpq files still in Data: the game loads those by itself, always, and over ours. Never touched, only named.
function Show-HdLetters([string]$game, $man, $say) {
  $state = Read-HdRecord $game
  foreach ($p in @($man.hdswitch.packs | Where-Object { $_ })) { foreach ($f in @($p.files | Where-Object { $_.was })) {
    $i = @(Get-ChildItem -LiteralPath (Join-Path $game "Data") -File -Filter $f.was -ErrorAction SilentlyContinue)[0]
    if (-not $i) { continue }
    if ($i.Length -eq $f.size -and (Get-HdHave $game $p $state) -eq "was") { & $say ("{0} from before is still in Data, and the game loads it by itself, even with HD switched off. Tick ""{1}"" and press Install to take it over." -f $i.Name, $p.name) "bad" }
    elseif ($i.Length -lt 1MB) { & $say ("{0}: a small file of something else (OctoWoW's own login screens have that name), left alone." -f $i.Name) "dim" }
    else { & $say ("{0} ({1:0} MB) is not one of our files, so it was left alone. But the game loads it by itself and it covers the HD packs: if you don't need it, take it out of the Data folder." -f $i.Name, ($i.Length / 1MB)) "bad" }
  } }
}

# The addon with the HD window (/hd). One from 1.2.7 goes to DLL-backups; its settings are in WTF and stay.
function Install-HdAddon([string]$game, $man, [string]$stamp, $say) {
  $x = $man.hdswitch.addon
  if (-not $x) { return }
  $addons = Join-Path $game "Interface\AddOns"
  $dst = Join-Path $addons "HDSwitch"
  $state = Read-HdRecord $game
  if ((Test-Path -LiteralPath (Join-Path $dst "HDSwitch.toc")) -and $state["addon"] -and $state["addon"].sha256 -eq $x.sha256) { return }
  $zip = Join-Path $env:TEMP ("HDSwitch." + $stamp + ".zip")
  $tmp = Join-Path $env:TEMP ("HDSwitch." + $stamp)
  try {
    Get-PackFile ($man.baseUrl + $x.key) $zip $x.size $x.sha256 $say "HDSwitch"
    Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
    $src = Join-Path $tmp "HDSwitch"
    if (-not (Test-Path -LiteralPath (Join-Path $src "HDSwitch.toc"))) { throw "HDSwitch.zip has no HDSwitch.toc." }
    if (-not (Test-Path -LiteralPath $addons)) { New-Item -ItemType Directory -Path $addons -Force | Out-Null }
    $had = Test-Path -LiteralPath $dst
    Backup-AddonFolder $game "HDSwitch" $stamp
    Move-Item -LiteralPath $src -Destination $dst
  } finally { foreach ($x2 in $zip, $tmp) { if (Test-Path -LiteralPath $x2) { Remove-Item -LiteralPath $x2 -Recurse -Force -ErrorAction SilentlyContinue } } }
  $state = Read-HdRecord $game
  $state["addon"] = @{ sha256 = $x.sha256; size = $x.size }
  Save-HdRecord $game $state
  & $say $(if ($had) { "HDSwitch addon: updated (the old one is in DLL-backups\AddOns). In the game: /hd." } else { "HDSwitch addon: in. In the game: /hd." }) "good"
}

# Puts the ticked HD packs (and what they need) in, pack by pack.
function Install-HdPacks([string]$game, $man, [string[]]$ids, $say) {
  if (-not $man.hdswitch) { throw $HDNOTOUT }
  if (Test-GameRunning $game) { throw "Close the game first." }
  if (Test-PackHold $game $man) { throw $PACKHOLDTEXT }
  $packs = @(Resolve-HdPacks $man $ids)
  if (-not $packs.Count) { throw "Tick at least one HD pack." }
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  # DMorph's packs on or off first: the names below depend on it
  if (@(Get-ChildItem -LiteralPath (Join-Path $game "Data") -File -Filter "patch-Z-octo-*.mpq").Count) { Sync-PackSwitches $game $man $say }
  $dm = Test-HdDmorph $game
  $state = Read-HdRecord $game
  Clear-HdStages $game $man
  # files copied in by hand: looked into once, not downloaded again
  $check = @(foreach ($p in $packs) { foreach ($f in Get-HdFiles $p $dm) { $l = Get-HdLook $game $f $state; if ($l.is -eq "check") { [pscustomobject]@{ f = $f; pack = $p.id; at = $l.at; size = $f.size } } } })
  if ($check.Count) {
    & $say ("Checking {0} HD file(s) that are in Data already ({1:0.0} GB). This can take a few minutes, but only this once." -f $check.Count, (($check | Measure-Object -Property size -Sum).Sum / 1GB)) "info"
    $of = [long]($check | Measure-Object -Property size -Sum).Sum; $sum = [long]0
    foreach ($c in $check) {
      & $say ("  {0}..." -f $c.at) "dim"
      Set-HdWork "Checking the files you have" $sum $of; $sum += $c.size
      $sha = Get-HdSha (Join-Path $game ("Data\" + $c.at)) $true
      $state[$c.f.name] = New-HdNote $c.f $c.pack $sha
      Save-HdRecord $game $state
      if ($sha -ne $c.f.sha256) { & $say ("  {0} is another version: the right one is downloaded." -f $c.at) "info" }
    }
  }
  $was = Find-HdWas $game $packs $say
  $todo = @{}; $need = [long]0; $of = [long]0; $sum = [long]0
  foreach ($p in $packs) {
    $todo[$p.id] = @(Get-HdFiles $p $dm | Where-Object { (Get-HdLook $game $_ $state).is -ne "in" -and -not $was[$_.name] })
    foreach ($f in $todo[$p.id]) {
      $need += $f.size; $of += $f.size
      $tmp = Get-HdStage $game $f
      foreach ($x in $tmp, ($tmp + ".part")) { if (Test-Path -LiteralPath $x) { $need -= (Get-Item -LiteralPath $x).Length } }   # (what the last try left)
    }
  }
  Test-HdRoom $game $need
  & $say ("{0} HD pack(s), {1:0.00} GB to download." -f $packs.Count, ([Math]::Max([long]0, [long]$need) / 1GB)) "info"
  Set-HdWork "Getting ready" 0 0
  Install-PackHelper $game $man $stamp $say
  Remove-HdToggle $game $say
  try { [void](Install-VanillaFixes $game $env:TEMP $false $say) } catch { & $say ("VanillaFixes: not done - " + $_.Exception.Message) "bad" }
  Install-HdAddon $game $man $stamp $say
  $state = Read-HdRecord $game
  foreach ($p in $packs) {
    # everything of a pack first, then in with it: stopped at any point, no big file is there without its small ones
    $i = 0
    foreach ($f in $todo[$p.id]) {
      $i++; Set-HdWork ("Downloading " + $p.name) $sum $of; $sum += $f.size
      Get-HdDownload $game $man $f $say ("{0} ({1} of {2})" -f $p.name, $i, $todo[$p.id].Count)
    }
    foreach ($f in Get-HdFiles $p $dm) {
      if ((Get-HdLook $game $f $state).is -eq "in") {
        Set-HdFile $game $f $p.id $dm "" $state
        if ($was[$f.name]) { Remove-HdFile $was[$f.name]; & $say ("  {0}: the same file as {1}, so the second copy is gone." -f $f.was, (Get-HdName $f $dm)) "dim" }
      } elseif ($was[$f.name]) {
        Set-HdFile $game $f $p.id $dm $was[$f.name] $state
        & $say ("  {0} is now {1}." -f $f.was, (Get-HdName $f $dm)) "dim"
      } else { Set-HdFile $game $f $p.id $dm (Get-HdStage $game $f) $state }
    }
    # files of this pack the list no longer names
    $names = @($p.files | ForEach-Object { $_.name })
    foreach ($k in @($state.Keys | Where-Object { $state[$_].pack -eq $p.id -and $names -notcontains $_ })) {
      foreach ($o in @(Get-HdThere $game @([pscustomobject]@{ name = $k; withDmorph = $state[$k].withDmorph }))) { Remove-HdFile $o.FullName }
      $state.Remove($k); Save-HdRecord $game $state
    }
    Sync-HdSwitchFile $game $man
    & $say ("{0}: in." -f $p.name) "good"
  }
  Set-HdWork "Finishing" $of $of
  Move-HdAside $game $man $say
  Sync-HdNames $game $man $say $true
  Show-HdLetters $game $man $say
  return ("Done: {0} HD pack{1} in. Start the game as usual." -f $packs.Count, $(if ($packs.Count -eq 1) { " is" } else { "s are" }))
}
# Takes ticked HD packs out: the big files first, so none is ever there without its small ones.
function Remove-HdPacks([string]$game, $man, [string[]]$ids, $say) {
  if (Test-GameRunning $game) { throw "Close the game first." }
  $state = Read-HdRecord $game
  foreach ($p in @($man.hdswitch.packs | Where-Object { $_ -and $ids -contains $_.id })) {
    $by = @($man.hdswitch.packs | Where-Object { @($_.needs) -contains $p.id -and $ids -notcontains $_.id -and (Get-HdHave $game $_ $state) -notin @("", "was") })
    if ($by.Count) { & $say ("{0}: stays - ""{1}"" needs it." -f $p.name, $by[0].name) "warn"; continue }
    $files = @(Get-HdFiles $p $true); [array]::Reverse($files)
    foreach ($f in $files) {
      foreach ($i in @(Get-HdThere $game @($f))) { Remove-HdFile $i.FullName }
      if ($state[$f.name]) { $state.Remove($f.name); Save-HdRecord $game $state }
    }
    & $say ("{0}: removed." -f $p.name) "good"
  }
  Sync-HdSwitchFile $game $man
}
# Every HD pack out. DMorph's packs, the addons, the helper (DMorph uses it too) and what we set aside stay.
function Clear-AllHdPacks([string]$game, $man, $say) {
  if (Test-GameRunning $game) { throw "Close the game first." }
  $known = @(Get-HdKnown $game $man)
  $n = 0; $b = [long]0
  foreach ($i in @(Get-HdThere $game @($known | Where-Object { $_.big })) + @(Get-HdThere $game @($known | Where-Object { -not $_.big }))) { $b += $i.Length; Remove-HdFile $i.FullName; $n++ }
  Clear-HdStages $game $null
  Sync-HdSwitchFile $game $man
  Remove-Item -LiteralPath (Join-Path $game $HDRECORD) -Force -ErrorAction SilentlyContinue
  & $say ("Removed: {0} HD file(s), {1:0.0} GB freed. Your addons and DMorph's packs are untouched." -f $n, ($b / 1GB)) "good"
}
# The start-up run: the HD packs this player has come up to date by themselves while the game is closed.
# -> @{ done = names; left = names that wait }
function Update-HdPacks([string]$game, $man, $say) {
  $r = @{ done = @(); left = @() }
  if (-not $man.hdswitch -or -not @(Get-HdThere $game @(Get-HdKnown $game $man)).Count) { return $r }
  if (Test-PackHold $game $man) { return $r }
  $mine = @((Read-HdRecord $game).Keys | Where-Object { $_ -like "*.mpq" }).Count -gt 0   # (only copied in by hand: their names are kept right, no more)
  $due = @(if ($mine) { Get-HdDue $game $man })
  if (Test-GameRunning $game) { $r.left = @($due | ForEach-Object { $_.name }); return $r }
  try {
    Sync-HdNames $game $man $say $true
    if ($mine) {
      $now = @(Get-HdDue $game $man)
      if ($now.Count) { [void](Install-HdPacks $game $man @($now | ForEach-Object { $_.id }) $say) }
      else {
        $st = Get-Date -Format "yyyyMMdd-HHmmss"
        Install-PackHelper $game $man $st $say
        Remove-HdToggle $game $say
        Install-HdAddon $game $man $st $say
      }
    }
  } catch { Add-Content -LiteralPath (Join-Path $env:TEMP "OctoInstaller-notify.log") ("{0} HD packs: {1} @ line {2}" -f (Get-Date), $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
  $still = @(if ($mine) { Get-HdDue $game $man | ForEach-Object { $_.id } })
  foreach ($d in $due) { if ($still -contains $d.id) { $r.left += $d.name } else { $r.done += $d.name } }
  return $r
}

# -PackCmd (no window): list | old | due | install:<id,id>[:removeold] | remove:<id,id> | purge | hd
#   and for the HD packs: hdlist | hddue | hdinstall:<id,id> | hdremove:<id,id> | hdpurge
if ($PackCmd) {
  $g = $(if (Test-GameDir $GameDir) { $GameDir } else { Find-GameDir })
  if (-not $g) { Write-Host "No game folder found (pass -GameDir)."; exit 1 }
  $sayHost = { param($m, $c) Write-Host $m }
  try {
    $parts = $PackCmd.Split(":")
    switch ($parts[0]) {
      "old" { Find-OldDmorphPatches $g | ForEach-Object { Write-Host ("{0}  {1:0} MB" -f $_.Name, ($_.Length / 1MB)) } }
      "purge" { Clear-AllPacks $g $sayHost $(try { Get-PackManifest } catch { $null }) }
      "hdpurge" { Clear-AllHdPacks $g $(try { Get-PackManifest } catch { $null }) $sayHost }
      default {
        $man = $(if ($PackManifest) { Get-Content -LiteralPath $PackManifest -Raw | ConvertFrom-Json } else { Get-PackManifest })
        $state = Read-PackState $g
        if ($parts[0] -eq "list") { foreach ($p in $man.packs) { Write-Host ("{0,-26} {1,-20} {2,7:0} MB  std={3}  have={4}" -f $p.id, $p.group, ($p.size / 1MB), $p.standard, (Get-PackHave $g $p $state)) } }
        elseif ($parts[0] -eq "due") {
          $due = Get-PackDue $g $man; Write-PackStatus $g $due
          if (-not $due.Count) { Write-Host "No pack updates due." }
          foreach ($d in $due) { Write-Host ("{0,-26} {1,-20} {2,7:0} MB" -f $d.id, $d.name, ($d.size / 1MB)) }
        }
        elseif ($parts[0] -eq "install") { Write-Host (Install-Packs $g $man ($parts[1].Split(",")) ($parts.Count -gt 2 -and $parts[2] -eq "removeold") $sayHost $true); Resolve-Launcher $g @("vanillahelpers.dll") $sayHost $null }
        elseif ($parts[0] -eq "remove") { Remove-Packs $g $man ($parts[1].Split(",")) $sayHost }
        elseif ($parts[0] -eq "hd") { if (Test-GameRunning $g) { throw "Close the game first." }; Sync-HdPatches $g $man $sayHost; $h = Get-HdState $g $man; Write-Host ("HD patches found: {0}; other versions: {1}; merged tables: {2}" -f ($h.found -join ","), ($h.other -join ","), (Test-Path -LiteralPath (Join-Path $g "Data\patch-Z-zzhd.mpq"))) }
        elseif ($parts[0] -like "hd*" -and -not $man.hdswitch) { Write-Host $HDNOTOUT }
        elseif ($parts[0] -eq "hdlist") { $rec = Read-HdRecord $g; $both = Test-HdDmorph $g; foreach ($p in $man.hdswitch.packs) { Write-Host ("{0,-12} {1,-12} {2,7:0} MB  have={3}" -f $p.id, $p.group, ((Get-HdSize $p $both) / 1MB), (Get-HdHave $g $p $rec)) } }
        elseif ($parts[0] -eq "hddue") {
          $due = @(Get-HdDue $g $man)
          if (-not $due.Count) { Write-Host "No HD pack updates due." }
          foreach ($d in $due) { Write-Host ("{0,-12} {1,-34} {2,7:0} MB" -f $d.id, $d.name, ($d.size / 1MB)) }
        }
        elseif ($parts[0] -eq "hdinstall") { Write-Host (Install-HdPacks $g $man ("$($parts[1])".Split(",")) $sayHost); Resolve-Launcher $g @("vanillahelpers.dll") $sayHost $null }
        elseif ($parts[0] -eq "hdremove") { Remove-HdPacks $g $man ("$($parts[1])".Split(",")) $sayHost }
        else { throw "unknown -PackCmd" }
      }
    }
    exit 0
  } catch { Write-Host ("Not done: " + $_.Exception.Message); exit 1 }
}

# (2.3.0) -PcReport: write Interface\AddOns\OctoPC for UpsiUI and stop (no window)
if ($PcReport) {
  $g = $(if (Test-GameDir $GameDir) { $GameDir } else { Find-GameDir })
  if (Write-PcReport $g) { Write-Host ("PC report written to " + (Join-Path $g "Interface\AddOns\OctoPC")); exit 0 }
  Write-Host "No game folder found (pass -GameDir)."; exit 1
}
if ($NoWindow) { return }

# ---- (3.3.0, 16 Dec 2026, user: "WE SHOULDN'T NEED TO KEEP UPDATING OCTO INSTALLER!") the installer updates itself:
# on every start (window and Windows-start run) it asks GitHub for its newest release; a newer one is downloaded,
# checked against GitHub's SHA-256, put over these files (the old script kept as OctoInstaller.ps1.old) and started
# again with the same arguments. Any failure = this version carries on. OCTO_NOSELFUPDATE=1 turns it off (tests).
function Update-Self {
  if ($Snapshot -or $env:OCTO_NOSELFUPDATE -eq "1") { return $false }
  $log = Join-Path $env:TEMP "OctoInstaller-selfupdate.log"
  try {
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/bdot89/OctoInstaller/releases/latest" -Headers $headers -TimeoutSec 15
    $tag = ([string]$rel.tag_name).TrimStart("v")
    if (-not $tag -or ([version]$tag) -le ([version]$VERSION)) { return $false }
    $asset = @($rel.assets | Where-Object { $_.name -like "OctoInstaller-*.zip" })[0]
    if (-not $asset) { return $false }
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $zip = Join-Path $env:TEMP ("OctoInstaller-self." + $stamp + ".zip")
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -Headers $headers -UseBasicParsing -TimeoutSec 120
    $want = ([string]$asset.digest) -replace "^sha256:", ""
    if ($want -and (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $want.ToUpper()) { throw "download does not match GitHub's SHA-256" }
    $tmp = Join-Path $env:TEMP ("OctoInstaller-self." + $stamp)
    Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
    $src = Join-Path $tmp "Octo Installer"
    if (-not (Test-Path -LiteralPath (Join-Path $src "installer\OctoInstaller.ps1"))) { throw "the release zip has no installer\OctoInstaller.ps1" }
    $root = Split-Path -Parent $PSScriptRoot
    Copy-Item -LiteralPath $PSCommandPath ($PSCommandPath + ".old") -Force
    foreach ($f in Get-ChildItem -LiteralPath $src -Recurse -File) {
      $dst = Join-Path $root $f.FullName.Substring($src.Length + 1)
      $dir = Split-Path -Parent $dst
      if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
      Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
    }
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    Add-Content -LiteralPath $log ("{0} updated {1} -> {2}" -f (Get-Date), $VERSION, $tag)
    $a = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-STA", "-WindowStyle", "Hidden", "-File", ('"{0}"' -f $PSCommandPath))
    foreach ($k in $BOUND.Keys) {
      $v = $BOUND[$k]
      if ($v -is [System.Management.Automation.SwitchParameter]) { if ($v) { $a += "-$k" } } else { $a += "-$k"; $a += ('"{0}"' -f $v) }
    }
    Start-Process powershell -ArgumentList $a
    return $true
  } catch {
    try { Add-Content -LiteralPath $log ("{0} self-update skipped: {1}" -f (Get-Date), $_.Exception.Message) } catch { }
    return $false
  }
}
if (Update-Self) { exit 0 }

# ------------------------------------------------------------------ the window
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
# started hidden from the .bat: a problem opening the window is shown, not swallowed
trap {
  if ($Snapshot) { Write-Host ("Snapshot failed: " + $_.Exception.Message + " @ line " + $_.InvocationInfo.ScriptLineNumber); exit 1 }
  if ($Notify) { exit 0 }
  [void][Windows.Forms.MessageBox]::Show("The installer couldn't start:`n`n" + $_.Exception.Message, "Octo Installer", "OK", "Error")
  exit 1
}
$script:me = $PSCommandPath
$script:psexe = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"

# ---- -Notify (the Startup shortcut, 2.0.0): look once, and a pop-up only when an addon update is ready
if ($Notify) {
  try { if ($GameDir -and @(Get-ChildItem -LiteralPath (Join-Path $GameDir "Data") -Filter "patch-Z-octo-*.mpq" -ErrorAction SilentlyContinue).Count) { Sync-PackSwitches $GameDir $null $null } } catch { }   # (3.3.1, 3.5.2)
  Start-Sleep -Seconds 45   # (the internet is often not up yet right after Windows starts)
  if (-not (Test-GameDir $GameDir)) { exit 0 }
  try { [void](Write-PcReport $GameDir) } catch { }
  # (2.9.2, 15 Dec 2026, user: "THEY SHOULD FETCH ALL NEW UPDATES AUTOMATICALLY") it no longer only tells: it puts
  # every new version in by itself - the DLLs you have and every followed addon - unless the game is running
  $quiet = { param($m, $c) }
  $running = @(Get-Process -Name "WoW" -ErrorAction SilentlyContinue).Count -gt 0
  $names = @()
  if (-not $running) {
    $have = @($DLLS | Where-Object { $_.File -and (Test-Path (Join-Path $GameDir $_.File)) })
    $before = @{}; foreach ($d in $have) { $before[$d.Name] = Get-Sha (Join-Path $GameDir $d.File) }
    try { [void](Invoke-Install $GameDir $have $false $quiet) } catch { }
    foreach ($d in $have) { $p = Join-Path $GameDir $d.File; if ((Test-Path $p) -and (Get-Sha $p) -ne $before[$d.Name]) { $names += $d.Name } }
  }
  $list = Read-AddonList $GameDir
  if ($list.Count -gt 0) { [void](@(Update-AddonStatus $GameDir $list 0 $null)[-1]) }
  $ready = @($list | Where-Object { $_.Latest -and $_.Sha -and $_.Latest -ne $_.Sha })
  $left = @()
  foreach ($r in $ready) {
    if ($running) { $left += $r.Name; continue }
    try { [void](Install-GitAddon $GameDir $r $null $list $quiet); $names += $r.Name } catch { $left += $r.Name }
    Save-AddonList $GameDir $list
  }
  # (3.1.0, 15 Dec 2026, user: tell people which DMorph packs have updates) packs you have with a newer copy online
  # come in by themselves while the game is closed; with the game running they are named in the pop-up and DMorph
  # says so at login (PackStatus.lua). Packs you never took stay out.
  $packTab = $false
  try {
    $state = Read-PackState $GameDir
    if ($state.Count) {
      $prun = Test-GameRunning $GameDir   # (only the game in THIS folder holds the packs back)
      $man = Get-PackManifest
      $hold = Test-PackHold $GameDir $man
      if ($hold) { $due = @(); $prun = $true }   # (a test build: as if the game were running, nothing goes in)
      else { $due = Get-PackDue $GameDir $man }
      # DMorph_Ported (the look list + this notice) changes on its own too: 2 MB, put in while the game is closed
      if (-not $prun -and -not $due.Count) {
        $st = Get-Date -Format "yyyyMMdd-HHmmss"
        try { Install-PackAddon $GameDir $man $st $quiet } catch { }
        try { Install-PackHelper $GameDir $man $st $quiet } catch { }   # (3.1.2) a newer helper too
        try { Sync-HdPatches $GameDir $man $quiet } catch { }           # (3.2.0) HD patches added since: they win, tables merged
      }
      if ($due.Count -and -not $prun) {
        try { [void](Install-Packs $GameDir $man @($due | ForEach-Object { $_.id }) $false $quiet) } catch { Add-Content -LiteralPath (Join-Path $env:TEMP "OctoInstaller-notify.log") ("{0} packs: {1} @ line {2}" -f (Get-Date), $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
        $due2 = Get-PackDue $GameDir $man
        foreach ($d in $due) { if (@($due2 | Where-Object { $_.id -eq $d.id }).Count) { $left += "DMorph " + $d.name } else { $names += "DMorph " + $d.name } }
        $due = $due2
      } else {
        foreach ($d in $due) { $left += "DMorph " + $d.name }
      }
      Write-PackStatus $GameDir $due
      $packTab = $due.Count -gt 0
    }
  } catch { Add-Content -LiteralPath (Join-Path $env:TEMP "OctoInstaller-notify.log") ("{0} pack check: {1} @ line {2}" -f (Get-Date), $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
  # (2 Jan 2027) the HD packs too, for players without DMorph's as well
  $hdTab = $false
  try {
    if (@(Get-ChildItem -LiteralPath (Join-Path $GameDir "Data") -File -Filter "patch-*hd-*.mpq").Count) {
      if (-not $man) { $man = Get-PackManifest }
      $h = Update-HdPacks $GameDir $man $quiet
      foreach ($d in $h.done) { $names += "HD " + $d }
      foreach ($d in $h.left) { $left += "HD " + $d; $hdTab = $true }
    }
  } catch { Add-Content -LiteralPath (Join-Path $env:TEMP "OctoInstaller-notify.log") ("{0} HD pack check: {1} @ line {2}" -f (Get-Date), $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
  $n = $names.Count + $left.Count
  if (-not $n) { exit 0 }
  $ni = New-Object Windows.Forms.NotifyIcon
  $ni.Icon = [Drawing.SystemIcons]::Information
  try { $ni.Icon = [Drawing.Icon]::ExtractAssociatedIcon((Join-Path $GameDir "WoW.exe")) } catch { }
  $ni.Text = "Octo Installer - updates"
  $ni.Visible = $true
  $open = {
    Start-Process $script:psexe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}" -Tab {2} -GameDir "{1}"' -f $script:me, $GameDir, $(if ($packTab) { "Packs" } elseif ($hdTab) { "HD" } else { "Addons" }))
    [Windows.Forms.Application]::Exit()
  }
  $ni.Add_BalloonTipClicked($open)
  $ni.Add_Click($open)
  $body = ""
  if ($names.Count) { $body += "Updated: " + ($names -join ", ") + ". " }
  if ($left.Count) { $body += "Not yet" + $(if ($running) { " (the game is running)" } else { "" }) + ": " + ($left -join ", ") + " - click to open the Octo Installer." }
  $ni.ShowBalloonTip(30000, ("Octo Installer: {0} update{1}" -f $n, $(if ($n -ne 1) { "s" } else { "" })), $body.Trim(), "Info")
  # (the taskbar icon stays for 15 minutes, so the pop-up can still be clicked from the notification list)
  $quit = New-Object Windows.Forms.Timer
  $quit.Interval = 15 * 60 * 1000
  $quit.Add_Tick({ [Windows.Forms.Application]::Exit() })
  $quit.Start()
  [Windows.Forms.Application]::Run()
  $ni.Visible = $false
  $ni.Dispose()
  exit 0
}

$bg = [Drawing.Color]::FromArgb(24, 25, 30)
$panel = [Drawing.Color]::FromArgb(34, 36, 43)
$line = [Drawing.Color]::FromArgb(52, 55, 66)
$fg = [Drawing.Color]::FromArgb(230, 230, 235)
$dim = [Drawing.Color]::FromArgb(150, 152, 165)
$accent = [Drawing.Color]::FromArgb(80, 200, 255)
$green = [Drawing.Color]::FromArgb(80, 220, 120)
$gold = [Drawing.Color]::FromArgb(255, 200, 70)
$red = [Drawing.Color]::FromArgb(255, 95, 95)
$font = New-Object Drawing.Font("Segoe UI", 10)
$bold = New-Object Drawing.Font("Segoe UI Semibold", 10)
$big = New-Object Drawing.Font("Segoe UI Semibold", 12)

$W = 920   # width of the lists, the log and the rows of buttons
$form = New-Object Windows.Forms.Form
$form.Text = "Octo Installer"
$form.ClientSize = New-Object Drawing.Size((22 + $W + 22), 700)
$form.StartPosition = "CenterScreen"
$form.BackColor = $bg
$form.ForeColor = $fg
$form.Font = $font
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

# controls go into $script:into: the window, or one of the tab pages
$script:into = $form
function Label($text, $x, $y, $w, $h, $color, $f) {
  $l = New-Object Windows.Forms.Label
  $l.Text = $text
  $l.Location = New-Object Drawing.Point($x, $y)
  $l.Size = New-Object Drawing.Size($w, $h)
  $l.ForeColor = $(if ($color) { $color } else { $fg })
  if ($f) { $l.Font = $f }
  $script:into.Controls.Add($l)
  return $l
}
function Button($text, $x, $y, $w, $color) {
  $b = New-Object Windows.Forms.Button
  $b.Text = $text
  $b.Location = New-Object Drawing.Point($x, $y)
  $b.Size = New-Object Drawing.Size($w, 34)
  $b.FlatStyle = "Flat"
  $b.FlatAppearance.BorderColor = $color
  $b.ForeColor = $color
  $b.BackColor = $panel
  $b.Font = $bold
  $b.Cursor = [Windows.Forms.Cursors]::Hand
  $script:into.Controls.Add($b)
  return $b
}

# ---- (24 Dec 2026, user: "i want our coffee link also putting onto all our addons ... same icon on the header in its
# own spot that clicks and gives the link") the cup at the top right. Only ever opens on a click, and as a window beside
# this one (Show, not ShowDialog: a ShowDialog from a click during an install would hold the install until it is closed).
# installer\coffee.png: Buy Me a Coffee's own cup, made by tools\MakeCoffee.ps1 from OctoBG\tools\bmc-logo.svg.
$COFFEEURL = "https://buymeacoffee.com/bdot89"
$COFFEETEXT = "I make my add-ons in my free time, and they are free and will stay free. If they make your game better, a coffee helps me keep building and fixing them. Thank you for your support!"
function Open-CoffeePage { try { Start-Process $COFFEEURL } catch { $script:coffeeNote.Text = "The browser did not open - copy the link instead." } }
function Copy-CoffeeLink {
  try { [Windows.Forms.Clipboard]::SetText($COFFEEURL); $script:coffeeNote.Text = "Link copied." }
  catch { $script:coffeeNote.Text = "Could not copy - select the link and press Ctrl+C." }
}
# (25 Dec 2026, user: "make sure the button on hover says Support our projects! ... Big!") the big panel under the cup
# while the mouse is on it: part of this window, so it never takes the focus; a click or leaving hides it.
# (25 Dec 2026) the hours of work and the active hours: the same words and hours as OctoBG, UpsiUI and DMorph
# (OctoBG\modules\Coffee.lua, Coffee.Active): 20-24 UTC, an hour earlier from April to October, shown in this PC's own
# clock. Worked out here: nothing is asked or sent.
$COFFEEWORK = "About 530 hours of work on all my add-ons"
$COFFEEFROM = 20; $COFFEETO = 24
function Get-CoffeeActive([datetime]$utc, [int]$offset) {   # $offset = this PC's minutes ahead of UTC
  $now = $utc.Hour * 60 + $utc.Minute
  $early = $(if ($utc.Month -gt 3 -and $utc.Month -lt 11) { 60 } else { 0 })
  $from = ($COFFEEFROM * 60 - $early + $offset + 2880) % 1440
  $to = ($COFFEETO * 60 - $early + $offset + 2880) % 1440
  $mine = ($now + $offset + 2880) % 1440
  $on = (($mine - $from + 1440) % 1440) -lt (($to - $from + 1440) % 1440)
  $clock = "{0:00}:{1:00} - {2:00}:{3:00}" -f [Math]::Floor($from / 60), ($from % 60), [Math]::Floor($to / 60), ($to % 60)
  return @{ On = $on; Text = "Active and replying all day, most of all " + $clock }
}
function Update-CoffeeHours {   # at every mouse-over: it changes with the clock
  $u = [datetime]::UtcNow
  $a = Get-CoffeeActive $u ([int][TimeZoneInfo]::Local.GetUtcOffset($u).TotalMinutes)
  $script:coffeeHours.Text = $a.Text
  $script:coffeeHours.ForeColor = $(if ($a.On) { [Drawing.Color]::FromArgb(140, 230, 140) } else { [Drawing.Color]::White })
}
function New-CoffeePanel([int]$right, [int]$top) {
  $yellow = [Drawing.Color]::FromArgb(255, 222, 0); $lime = [Drawing.Color]::FromArgb(140, 230, 140)
  $p = New-Object Windows.Forms.Panel
  $p.Size = New-Object Drawing.Size(600, 382)
  $p.Location = New-Object Drawing.Point(($right - 600), $top)
  $p.BackColor = $panel; $p.BorderStyle = "FixedSingle"; $p.Visible = $false
  $pic = New-Object Windows.Forms.PictureBox
  $pic.Location = New-Object Drawing.Point(18, 18); $pic.Size = New-Object Drawing.Size(64, 64)
  $pic.SizeMode = "Zoom"; $pic.Image = $script:coffeePic
  $p.Controls.Add($pic)
  $was = $script:into; $script:into = $p
  try {
    $f1 = New-Object Drawing.Font("Segoe UI Semibold", 22); $f2 = New-Object Drawing.Font("Segoe UI Semibold", 18); $f3 = New-Object Drawing.Font("Segoe UI Semibold", 14)
    [void](Label "Support our projects!" 92 8 400 46 $yellow $f1)
    [void](Label "Support your future!" 94 56 398 38 ([Drawing.Color]::White) $f2)
    [void](Label "Highly active!" 96 100 396 32 $lime $f3)
    [void](Label "Fast response to requests!" 96 132 396 32 $lime $f3)
    [void](Label "Even faster bug fixing!" 96 164 396 32 $lime $f3)
    [void](Label $COFFEEWORK 96 206 496 32 ([Drawing.Color]::White) $f3)
    $script:coffeeHours = Label "" 96 238 496 32 ([Drawing.Color]::White) $f3
    Update-CoffeeHours
    [void](Label "Look at our page for future projects!" 96 280 496 32 $yellow $f3)
    $grey = [Drawing.Color]::FromArgb(200, 202, 210)
    [void](Label "Octo Installer is free and stays free." 96 322 494 24 $grey $font)
    [void](Label "Click if you would like to support it." 96 346 494 24 $grey $font)
  } finally { $script:into = $was }
  $script:into.Controls.Add($p)
  return $p
}
function Show-Coffee {
  if ($script:coffeeWin -and -not $script:coffeeWin.IsDisposed) { $script:coffeeWin.Activate(); return }
  $c = New-Object Windows.Forms.Form
  $c.Text = "Buy me a coffee"
  $c.ClientSize = New-Object Drawing.Size(540, 318)
  $c.StartPosition = "Manual"
  $c.Location = New-Object Drawing.Point(($form.Left + [int](($form.Width - $c.Width) / 2)), ($form.Top + 120))
  $c.BackColor = $bg; $c.ForeColor = $fg; $c.Font = $font
  $c.FormBorderStyle = "FixedDialog"; $c.MaximizeBox = $false; $c.MinimizeBox = $false; $c.ShowInTaskbar = $false
  if ($form.Icon) { $c.Icon = $form.Icon }
  $was = $script:into; $script:into = $c
  try {
    $pic = New-Object Windows.Forms.PictureBox
    $pic.Location = New-Object Drawing.Point(20, 18); $pic.Size = New-Object Drawing.Size(52, 52)
    $pic.SizeMode = "Zoom"; $pic.Image = $script:coffeePic
    $c.Controls.Add($pic)
    [void](Label "Enjoying Octo Installer?" 84 24 436 40 $gold (New-Object Drawing.Font("Segoe UI Semibold", 17)))
    [void](Label $COFFEETEXT 20 86 500 118 $fg (New-Object Drawing.Font("Segoe UI", 12)))
    $u = New-Object Windows.Forms.TextBox
    $u.Text = $COFFEEURL; $u.ReadOnly = $true; $u.BorderStyle = "FixedSingle"
    $u.BackColor = $panel; $u.ForeColor = $accent
    $u.Font = New-Object Drawing.Font("Segoe UI", 12)
    $u.Location = New-Object Drawing.Point(20, 214); $u.Size = New-Object Drawing.Size(500, 30)
    $c.Controls.Add($u)
    $open = Button "Open page" 20 264 120 $gold
    $copy = Button "Copy link" 150 264 120 $accent
    $script:coffeeNote = Label "" 282 260 238 44 $fg
    $script:coffeeNote.TextAlign = "MiddleLeft"
  } finally { $script:into = $was }
  $open.Add_Click({ Open-CoffeePage })
  $copy.Add_Click({ Copy-CoffeeLink })
  $c.KeyPreview = $true
  $c.Add_KeyDown({ if ($_.KeyCode -eq "Escape") { $this.Close() } })
  $c.ActiveControl = $open
  $script:coffeeWin = $c
  $c.Show($form)
}

Label "Octo Installer" 20 12 190 34 $accent (New-Object Drawing.Font("Segoe UI Semibold", 18)) | Out-Null
Label ("v" + $VERSION) 212 24 80 20 $dim | Out-Null
Label "Addons and client DLLs for OctoWoW: install from a link, kept up to date, and the old copy always kept." 22 48 $W 22 $dim | Out-Null
$coffeeFile = Join-Path $PSScriptRoot "coffee.png"
if (Test-Path -LiteralPath $coffeeFile) {
  try {
    $script:coffeePic = New-Object Drawing.Bitmap((New-Object IO.MemoryStream(, [IO.File]::ReadAllBytes($coffeeFile))))
    $coffee = Button "" (22 + $W - 36) 10 36 $bg
    $coffee.Height = 36
    $coffee.BackColor = $bg
    $coffee.FlatAppearance.BorderSize = 0
    $coffee.FlatAppearance.MouseOverBackColor = $line
    $coffee.FlatAppearance.MouseDownBackColor = $panel
    $coffee.BackgroundImage = $script:coffeePic
    $coffee.BackgroundImageLayout = "Zoom"
    $coffee.AccessibleName = "Buy me a coffee"
    $script:coffeeBig = New-CoffeePanel (22 + $W) 52
    $coffee.Add_MouseEnter({ Update-CoffeeHours; $script:coffeeBig.BringToFront(); $script:coffeeBig.Visible = $true })
    $coffee.Add_MouseLeave({ $script:coffeeBig.Visible = $false })
    $coffee.Add_Click({ $script:coffeeBig.Visible = $false; Show-Coffee })
  } catch { }
}

Label "Game folder" 22 78 120 22 $dim $bold | Out-Null
$dirBox = New-Object Windows.Forms.TextBox
$dirBox.Location = New-Object Drawing.Point(22, 102)
$dirBox.Size = New-Object Drawing.Size(($W - 140), 26)
$dirBox.BackColor = $panel
$dirBox.ForeColor = $fg
$dirBox.BorderStyle = "FixedSingle"
$form.Controls.Add($dirBox)
$browse = Button "Browse..." (22 + $W - 130) 98 130 $accent
$dirState = Label "" 22 130 $W 22 $dim

# ---- the tabs: big buttons over a page each (four of 224 with gaps of 8 = the line under them, edge to edge)
$tabAdd = Button "Addons" 22 160 224 $accent
$tabDll = Button "DLLs" 254 160 224 $accent
$tabPk = Button "DMorph packs" 486 160 224 $accent
$tabHd = Button "HD packs" 718 160 224 $accent
foreach ($t in @($tabAdd, $tabDll, $tabPk, $tabHd)) { $t.Height = 42; $t.Font = $big }
$tabLine = New-Object Windows.Forms.Panel
$tabLine.Location = New-Object Drawing.Point(22, 202)
$tabLine.Size = New-Object Drawing.Size($W, 2)
$tabLine.BackColor = $accent
$form.Controls.Add($tabLine)

$pageTop = 216
function New-Page {
  $p = New-Object Windows.Forms.Panel
  $p.Location = New-Object Drawing.Point(0, $pageTop)
  $p.Size = New-Object Drawing.Size((22 + $W + 22), 100)
  $p.BackColor = $bg
  $form.Controls.Add($p)
  return $p
}
$pageAdd = New-Page
$pageDll = New-Page
$pagePk = New-Page
$pageHd = New-Page
$script:uiUp = $true

# ================================================================== DLLs page
$script:into = $pageDll
Label ("Close the game, tick the DLLs you want (the ones our addons need are ticked already) and press Install / update.`n" +
       "Then start the game from OctoLauncher, or the ""Play OctoWoW"" desktop shortcut this makes.") 22 0 $W 44 $fg | Out-Null
$oursHead = Label "For our addons" 22 0 150 22 $green $bold
$oursHint = Label "UpsiUI, OctoBG and the rest use these - ticked to start with (WeirdUtils is optional)." 172 0 ($W - 150) 22 $dim
$moreHead = Label "Optional extras" 22 0 150 22 $accent $bold
$moreHint = Label "Your own DLLs (blue, add one below), DmorphOcto's helper, the Vanilla Addon Index's list. Right-click: its page." 172 0 ($W - 150) 22 $dim
$menu = New-Object Windows.Forms.ContextMenuStrip
$openItem = $menu.Items.Add("Open its page")
$openItem.Add_Click({
  $it = $menu.Tag
  if ($it -and $it.Tag) { $p = Get-Page $it.Tag; if ($p) { try { Start-Process $p } catch { } } }
})
# (2.5.0) your own DLLs: off your list again
$dropItem = $menu.Items.Add("Remove from my list...")
$dropItem.Add_Click({
  $it = $menu.Tag
  if (-not $it -or -not $it.Tag -or -not $it.Tag.Own) { return }
  $d = $it.Tag
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { return }
  $q = ("Remove {0} from your own DLLs?`n`nYes: and take {1} out of dlls.txt, so the game stops loading it (the file stays in the game folder).`nNo: off this list only - the game keeps loading it.`nCancel: keep it." -f $d.Name, $d.File)
  $r = [Windows.Forms.MessageBox]::Show($form, $q, "Your own DLL", "YesNoCancel", "Question")
  if ($r -eq "Cancel") { return }
  try { Remove-OwnDll $g $d ($r -eq "Yes") ${function:Say} } catch { Say ("Not done: " + $_.Exception.Message) "bad" }
  Refresh-State
})
function New-DllItem($d, $v) {
  $item = New-Object Windows.Forms.ListViewItem($d.Name)
  $item.UseItemStyleForSubItems = $false
  [void]$item.SubItems.Add("")
  if ($d.Ours) { $s = $item.SubItems.Add($d.Used); $s.ForeColor = $(if ($d.Optional) { $dim } else { $green }) }
  else { $s = $item.SubItems.Add($d.From); $s.ForeColor = $dim }
  $about = $d.About
  if ($d.Own) { $about = "Your own link: " + $d.Link }
  $s = $item.SubItems.Add($(if ($d.Warn) { "(!) " + $d.Warn + " " + $about } else { $about }))
  if ($d.Warn) { $s.ForeColor = $gold }
  $tip = $about
  if ($d.Warn) { $tip = "Careful: " + $d.Warn + "`n" + $tip }
  if ($d.Used) { $tip += "`nUsed by: " + $d.Used }
  if ($d.Tag -and -not $d.Own) { $tip += $(if ($d.Url -or $d.Archive -or $d.Local) { "`nInstalls: " + $d.Tag + " (the tested file, checked by its SHA-256)" } else { "`nInstalls: its newest release, each time (tested: " + $d.Tag + ")" }) }
  if ($d.Own) {
    $tip += $(if ($d.Type -eq "release") { "`nInstalls: " + $(if ($d.FixedTag) { "release " + $d.FixedTag } else { "its newest release, each time" }) } else { "`nInstalls: what the link holds, each time" })
    $tip += "`nNot checked by us - you added this link." + $(if ($d.Installed) { " Last put in: " + $d.Installed + "." } else { "" })
    $tip += "`nRight-click: open its page, or remove it from your list."
    $item.ForeColor = $accent
    $item.SubItems[2].ForeColor = $accent
  } else {
    $tip += "`nRight-click: open its page."
  }
  $item.ToolTipText = $tip
  # (2.4.1, user: DucielPerf "make sure this is a prio") the priority DLL stands out: bold, gold, PRIORITY in front
  if ($d.Prio) {
    $item.Font = New-Object Drawing.Font($v.Font, [Drawing.FontStyle]::Bold)
    $item.ForeColor = $gold
    $item.SubItems[3].Text = "PRIORITY - " + $item.SubItems[3].Text
    $item.SubItems[3].ForeColor = $gold
  }
  $item.Checked = [bool](($d.Ours -and -not $d.Optional) -or $d.Own)
  $item.Tag = $d
  return $item
}
function New-List($third, [int]$thirdW, $entries) {
  $v = New-Object Windows.Forms.ListView
  $v.Location = New-Object Drawing.Point(22, 0)
  $v.Size = New-Object Drawing.Size($W, 100)
  $v.View = "Details"
  $v.CheckBoxes = $true
  $v.FullRowSelect = $true
  $v.BackColor = $panel
  $v.ForeColor = $fg
  $v.BorderStyle = "FixedSingle"
  $v.HeaderStyle = "Nonclickable"
  $v.ShowItemToolTips = $true
  [void]$v.Columns.Add("DLL", 170)
  [void]$v.Columns.Add("You have", 165)
  [void]$v.Columns.Add($third, $thirdW)
  [void]$v.Columns.Add("What it does", ($W - 22 - 170 - 165 - $thirdW))
  foreach ($d in $entries) { [void]$v.Items.Add((New-DllItem $d $v)) }
  $v.Add_MouseUp({
    param($s, $e)
    if ($e.Button -ne [Windows.Forms.MouseButtons]::Right) { return }
    $hit = $s.HitTest($e.Location)
    if ($hit.Item) {
      $menu.Tag = $hit.Item
      $openItem.Text = "Open " + $hit.Item.Tag.Name + "'s page"
      $dropItem.Visible = [bool]$hit.Item.Tag.Own
      $menu.Show($s, $e.Location)
    }
  })
  $script:into.Controls.Add($v)
  return $v
}
$viewOurs = New-List "Used by" 220 @($DLLS | Where-Object { $_.Ours })
$viewMore = New-List "From" 150 @($DLLS | Where-Object { -not $_.Ours })
$views = @($viewOurs, $viewMore)

# (2.5.0) your own DLL from a link: listed first in the extras, ticked
$ownHead = Label "Your own DLL" 22 0 150 22 $accent $bold
$dllBox = New-Object Windows.Forms.TextBox
$dllBox.Location = New-Object Drawing.Point(172, 0)
$dllBox.Size = New-Object Drawing.Size(($W - 150 - 178), 28)
$dllBox.BackColor = $panel
$dllBox.ForeColor = $fg
$dllBox.BorderStyle = "FixedSingle"
$dllBox.Font = New-Object Drawing.Font("Segoe UI", 11)
$pageDll.Controls.Add($dllBox)
$dllAdd = Button "Add DLL" (22 + $W - 170) 0 170 $accent
$dllAdd.Height = 30

$oursBtn = Button "Tick ours only" 22 0 150 $dim
$none = Button "Untick all" 180 0 110 $dim
# (3.5.2, 22 Dec 2026, user: "there should be a setting to click that selects all dlls needed for dmorph")
$dmBtn = Button "Tick all for DMorph" 298 0 170 $green
$checkBtn = Button "Check for updates" (22 + $W - 350) 0 170 $accent
$install = Button "Install / update" (22 + $W - 170) 0 170 $green

# ================================================================== Addons page
$script:into = $pageAdd
Label ("Ours, Postie by Apollyx and BigWigs: tick them, press Install / update ticked. Any other addon: paste its link (GitHub, Codeberg, octowow.st/git).`n" +
       "Each goes into Interface\AddOns the right way (the old copy kept in DLL-backups) and is checked for updates every time you open this.") 22 0 $W 44 $fg | Out-Null
$urlBox = New-Object Windows.Forms.TextBox
$urlBox.Location = New-Object Drawing.Point(22, 52)
$urlBox.Size = New-Object Drawing.Size(($W - 190), 30)
$urlBox.BackColor = $panel
$urlBox.ForeColor = $fg
$urlBox.BorderStyle = "FixedSingle"
$urlBox.Font = New-Object Drawing.Font("Segoe UI", 12)
$pageAdd.Controls.Add($urlBox)
$addBtn = Button "Install addon" (22 + $W - 180) 50 180 $green
$addBtn.Height = 32
$listHead = Label "Your addons" 22 96 170 22 $green $bold
$showOurs = New-Object Windows.Forms.LinkLabel
$showOurs.Location = New-Object Drawing.Point(196, 98)
$showOurs.AutoSize = $true
$showOurs.LinkColor = $accent
$showOurs.LinkBehavior = "HoverUnderline"
$showOurs.Visible = $false
$showOurs.Add_LinkClicked({ $g = $dirBox.Text.Trim(); if (Test-GameDir $g) { Set-Hidden $g @(); Show-Addons } })
$pageAdd.Controls.Add($showOurs)
# (30 Dec 2026) Postie's own page, always in sight: Apollyx's link
$postieLink = New-Object Windows.Forms.LinkLabel
$postieLink.Location = New-Object Drawing.Point(340, 98)
$postieLink.AutoSize = $true
$postieLink.LinkColor = $accent
$postieLink.LinkBehavior = "HoverUnderline"
$postieLink.Text = "Postie, created by Apollyx"
$postieLink.Add_LinkClicked({ try { Start-Process "https://octowow.st/git/vibraloop/Postie-1.12" } catch { } })
$pageAdd.Controls.Add($postieLink)
$checkedLbl = Label "" (22 + $W - 400) 96 400 22 $dim
$checkedLbl.TextAlign = "MiddleRight"
$addView = New-Object Windows.Forms.ListView
$addView.CheckBoxes = $true
$addView.Location = New-Object Drawing.Point(22, 120)
$addView.Size = New-Object Drawing.Size($W, 200)
$addView.View = "Details"
$addView.FullRowSelect = $true
$addView.MultiSelect = $true
$addView.HideSelection = $false
$addView.BackColor = $panel
$addView.ForeColor = $fg
$addView.BorderStyle = "FixedSingle"
$addView.HeaderStyle = "Nonclickable"
$addView.ShowItemToolTips = $true
[void]$addView.Columns.Add("Addon", 200)
[void]$addView.Columns.Add("Version", 110)
[void]$addView.Columns.Add("Yours is from", 120)
[void]$addView.Columns.Add("Status", 250)
[void]$addView.Columns.Add("From", ($W - 22 - 200 - 110 - 120 - 250))
$pageAdd.Controls.Add($addView)
$startupBox = New-Object Windows.Forms.CheckBox
$startupBox.Text = "Update automatically: each time Windows starts, new DLL and addon versions go in by themselves (a pop-up says what changed)"
$startupBox.Location = New-Object Drawing.Point(22, 0)
$startupBox.Size = New-Object Drawing.Size($W, 24)
$startupBox.ForeColor = $fg
$pageAdd.Controls.Add($startupBox)
$addCheck = Button "Check for updates" 22 0 170 $accent
$addOpen = Button "Open page" 200 0 120 $dim
$addRemove = Button "Remove" 328 0 110 $red
$addUpd = Button "Install / update ticked" (22 + $W - 410) 0 220 $green
$addUpdAll = Button "Update all" (22 + $W - 180) 0 180 $green
$addMenu = New-Object Windows.Forms.ContextMenuStrip
$amUpdate = $addMenu.Items.Add("Update now")
$amPage = $addMenu.Items.Add("Open its page")
$amFolder = $addMenu.Items.Add("Open its folder")
$amRemove = $addMenu.Items.Add("Remove...")


# ================================================================== DMorph packs page (3.0.0, user: "make sure its simple")
# One line on top, one list (a bold row per group ticks the whole group), three tick buttons, Remove all, Install.
$script:into = $pagePk
Label "Tick what you want and press Install (close the game first). The newest DMorph addon goes in with it." 22 0 $W 22 $fg | Out-Null
$pkView = New-Object Windows.Forms.ListView
$pkView.CheckBoxes = $true
$pkView.Location = New-Object Drawing.Point(22, 30)
$pkView.Size = New-Object Drawing.Size($W, 200)
$pkView.View = "Details"
$pkView.FullRowSelect = $true
$pkView.BackColor = $panel
$pkView.ForeColor = $fg
$pkView.BorderStyle = "FixedSingle"
$pkView.HeaderStyle = "Nonclickable"
$pkView.ShowItemToolTips = $true
[void]$pkView.Columns.Add("Pack", 420)
[void]$pkView.Columns.Add("Size", 120)
[void]$pkView.Columns.Add("Installed", ($W - 22 - 420 - 120))
$pagePk.Controls.Add($pkView)
$pkSum = Label "" 22 0 ($W - 330) 22 $dim
$pkOld = New-Object Windows.Forms.CheckBox
$pkOld.Text = "Old DMorph patches (from before the packs) are always taken out"; $pkOld.Checked = $true; $pkOld.Enabled = $false
$pkOld.Location = New-Object Drawing.Point(22, 0)
$pkOld.Size = New-Object Drawing.Size(($W - 330), 24)
$pkOld.ForeColor = $fg
$pagePk.Controls.Add($pkOld)
$pkStd = Button "Standard" 22 0 110 $dim
$pkAll = Button "Everything" 140 0 110 $dim
$pkNone = Button "Nothing" 258 0 110 $dim
$pkPurge = Button "Remove all DMorph packs" (22 + $W - 170 - 8 - 232) 0 232 $red
$pkInstall = Button "Install" (22 + $W - 170) 0 170 $green

$script:packMan = $null
$script:pkBusy = $false
function Format-Size([long]$b) { if ($b -ge 1GB) { return "{0:0.0} GB" -f ($b / 1GB) } return "{0:0} MB" -f ($b / 1MB) }
function Get-PackItems { return @($pkView.Items | Where-Object { $_.Tag -and -not $_.Tag.header }) }
function Show-PackSum {
  if (-not $script:packMan) { $pkSum.Text = ""; return }
  $ids = @(Get-PackItems | Where-Object { $_.Checked } | ForEach-Object { $_.Tag.id })
  $all = Resolve-Packs $script:packMan $ids
  $g = $dirBox.Text.Trim()
  $picked = Format-Size (($all | Measure-Object -Property size -Sum).Sum)
  if (-not (Test-GameDir $g)) { $pkSum.Text = "You picked {0} - {1} pack(s) with what they need." -f $picked, @($all).Count; return }
  $need = [long](Get-PackMissing $g $all (Read-PackState $g) | Measure-Object -Property size -Sum).Sum
  $pkSum.Text = $(if ($need) { "To download: {0}. ({1} picked in {2} packs, the rest is already in.)" -f (Format-Size $need), $picked, @($all).Count }
    else { "Nothing to download: all {0} picked packs are in ({1})." -f @($all).Count, $picked })
  if ($need -and $need -eq [long]($all | Measure-Object -Property size -Sum).Sum) { $pkSum.Text = "To download: {0} - {1} pack(s) with what they need." -f (Format-Size $need), @($all).Count }
}
# a group's bold row: ticked when every pack in it is
function Sync-PackHeaders {
  $script:pkBusy = $true
  foreach ($h in @($pkView.Items | Where-Object { $_.Tag.header })) {
    $in = @(Get-PackItems | Where-Object { $_.Tag.group -eq $h.Tag.header })
    $h.Checked = ($in.Count -gt 0 -and @($in | Where-Object { -not $_.Checked }).Count -eq 0)
  }
  $script:pkBusy = $false
}
function Show-Packs([bool]$fetch) {
  $g = $dirBox.Text.Trim()
  if ($fetch -or -not $script:packMan) {
    try { $script:packMan = Get-PackManifest } catch { $script:packMan = $null; Say ("DMorph packs: couldn't get the pack list (" + $_.Exception.Message + ").") "warn"; return }
  }
  $ticked = @{}; foreach ($it in Get-PackItems) { $ticked[$it.Tag.id] = $it.Checked }
  $fresh = ($ticked.Count -eq 0)
  $state = $(if (Test-GameDir $g) { Read-PackState $g } else { @{} })
  $script:pkBusy = $true
  $pkView.BeginUpdate()
  $pkView.Items.Clear()
  $boldF = New-Object Drawing.Font($pkView.Font, [Drawing.FontStyle]::Bold)
  foreach ($grp in @($script:packMan.packs | ForEach-Object { $_.group } | Select-Object -Unique)) {
    $in = @($script:packMan.packs | Where-Object { $_.group -eq $grp })
    $h = New-Object Windows.Forms.ListViewItem(("{0}  ({1})" -f $grp, $in.Count))
    $h.Font = $boldF; $h.ForeColor = $accent; $h.UseItemStyleForSubItems = $true
    [void]$h.SubItems.Add((Format-Size (($in | Measure-Object -Property size -Sum).Sum)))
    [void]$h.SubItems.Add("")
    $h.Tag = @{ header = $grp }
    $h.ToolTipText = "Tick or untick the whole group."
    [void]$pkView.Items.Add($h)
    foreach ($p in $in) {
      $it = New-Object Windows.Forms.ListViewItem(("      " + $p.name))
      $it.UseItemStyleForSubItems = $false
      [void]$it.SubItems.Add((Format-Size $p.size))
      $have = $(if (Test-GameDir $g) { Get-PackHave $g $p $state } else { "" })
      $s = $it.SubItems.Add($(switch ($have) { "in" { "yes" } "update" { "update ready" } "part" { "partly" } default { "" } }))
      $s.ForeColor = $(if ($have -eq "in") { $green } else { $gold })
      $it.Tag = $p
      $it.ToolTipText = $p.description + $(if (@($p.needs).Count) { "`nComes with what it needs." } else { "" })
      $it.Checked = $(if ($fresh) { [bool]$p.standard -or $have -ne "" } elseif ($ticked.ContainsKey($p.id)) { $ticked[$p.id] } else { [bool]$p.standard })
      if ($p.id -in $PACKBASE) { $it.Checked = $true }
      [void]$pkView.Items.Add($it)
    }
  }
  $pkView.EndUpdate()
  $script:pkBusy = $false
  Sync-PackHeaders
  Show-PackSum
  # (3.1.0) name the packs with a newer copy online, and tell DMorph in game
  if (Test-GameDir $g) {
    $due = Get-PackDue $g $script:packMan
    try { Write-PackStatus $g $due } catch { }
    if ($due.Count) {
      $tot = ($due | Measure-Object -Property size -Sum).Sum
      Say ("DMorph pack updates ready: {0} ({1}). They're ticked - press Install; only the changed files download." -f (($due | ForEach-Object { $_.name }) -join ", "), (Format-Size $tot)) "info"
    }
    # (3.5.4) the addon itself: missing, or a newer one known
    $dmToc = Join-Path $g "Interface\AddOns\DmorphOcto\DmorphOcto.toc"
    $dmRec = @((Read-AddonList $g) | Where-Object { $_.Owner -ieq "bdot89" -and $_.Repo -ieq "DmorphOcto" })[0]
    if ($state.Count -and -not (Test-Path -LiteralPath $dmToc)) { Say "The DmorphOcto addon is missing, and the packs do nothing without it: press Install." "warn" }
    elseif ($dmRec -and (Test-Ready $dmRec)) { Say "DmorphOcto addon update ready: press Install." "info" }
    # (3.1.1) the DMorph list addon (race list, ported models) updates on its own too
    $ax = @($script:packMan.extras | Where-Object { $_.id -eq "addon" })[0]
    $ast = (Read-PackState $g)["addon"]
    if ($ax -and $ast -and $ast.sha256 -ne $ax.file.sha256) { Say "DMorph list update ready (races and ported models, 2 MB): press Install." "info" }
    # (3.2.0) say plainly what HD pack support is and whether it applies here
    $hs = Get-HdState $g $script:packMan
    if ($hs.known -and $hs.found.Count) {
      $on = Test-Path -LiteralPath (Join-Path $g "Data\patch-Z-zzhd.mpq")
      Say ("HD PACK SUPPORT - you use the HD texture patches ({0}). {1}" -f ($hs.found -join ", "), $(if ($on) { "It's ON: the HD look wins for the normal races and armour, and DMorph's morphs still work." } else { "Press Install to turn it on: the HD look then wins for the normal races and armour, and DMorph's morphs still work. Nothing is downloaded but a 2 MB table file." })) "info"
    } elseif ($hs.known -and $hs.other.Count) {
      Say ("HD texture patches found ({0}), but not the version DMorph was matched to: DMorph's own files win over them." -f ($hs.other -join ", ")) "warn"
    }
  }
}
$pkView.Add_ItemChecked({
  param($s, $e)
  if ($script:pkBusy -or -not $e.Item.Tag) { return }
  $script:pkBusy = $true
  if ($e.Item.Tag.header) {
    foreach ($it in Get-PackItems) { if ($it.Tag.group -eq $e.Item.Tag.header) { $it.Checked = $e.Item.Checked -or $it.Tag.id -in $PACKBASE } }
  } elseif ($e.Item.Tag.id -in $PACKBASE -and -not $e.Item.Checked) { $e.Item.Checked = $true }
  $script:pkBusy = $false
  Sync-PackHeaders
  Show-PackSum
})
function Set-PackTicks($pick) {
  $script:pkBusy = $true
  foreach ($it in Get-PackItems) { $it.Checked = [bool](& $pick $it.Tag) -or $it.Tag.id -in $PACKBASE }
  $script:pkBusy = $false
  Sync-PackHeaders; Show-PackSum
}
$pkStd.Add_Click({ Set-PackTicks { param($p) $p.standard } })
$pkAll.Add_Click({ Set-PackTicks { param($p) $true } })
$pkNone.Add_Click({ Set-PackTicks { param($p) $false } })
$pkInstall.Add_Click({
  if ($script:busyNow) { return }
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Say "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  try { $script:packMan = Get-PackManifest } catch { }   # (3.1.1) the newest list, not the one from when the window opened
  if (-not $script:packMan) { Show-Packs $true; if (-not $script:packMan) { return } }
  $ids = @(Get-PackItems | Where-Object { $_.Checked } | ForEach-Object { $_.Tag.id })
  $state = Read-PackState $g
  $off = @(Get-PackItems | Where-Object { -not $_.Checked -and (Get-PackHave $g $_.Tag $state) -ne "" } | ForEach-Object { $_.Tag })
  $r = "No"
  if ($off.Count) {
    $q = "You unticked packs you have:`n`n" + (($off | ForEach-Object { "  - " + $_.name + " (" + (Format-Size $_.size) + ")" }) -join "`n") + "`n`nDelete them?"
    $r = [Windows.Forms.MessageBox]::Show($form, $q, "DMorph packs", "YesNoCancel", "Question")
    if ($r -eq "Cancel") { return }
  }
  $log.Clear()
  Set-Busy $true
  try {
    if ($r -eq "Yes") { Remove-Packs $g $script:packMan @($off | ForEach-Object { $_.id }) ${function:Say} }
    $msg = Install-Packs $g $script:packMan $ids $pkOld.Checked ${function:Say} $true
    Say "" ""; Say $msg $(if ($msg -like "*MISSING*") { "bad" } else { "good" })
    Resolve-Launcher $g @("vanillahelpers.dll") ${function:Say} ${function:Ask-Launcher}
  } catch { Say ("Not done: " + $_.Exception.Message) "bad" }
  finally { Set-Busy $false; Show-Packs $false; Show-HdAgain; Show-Addons }
})
$pkPurge.Add_Click({
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Say "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  $packs = @(Get-ChildItem -LiteralPath (Join-Path $g "Data") -File -Filter "patch-Z-octo-*.mpq" -ErrorAction SilentlyContinue)
  $old = @(Find-OldDmorphPatches $g)
  if (-not ($packs.Count + $old.Count)) { Say "There are no DMorph packs in this game folder." "dim"; return }
  $gb = ((@($packs) + @($old) | Measure-Object -Property Length -Sum).Sum) / 1GB
  $q = ("Delete every DMorph pack and old DMorph patch ({0:0.0} GB)?`n`nYour addons and the game's own files stay." -f $gb)
  if ([Windows.Forms.MessageBox]::Show($form, $q, "Remove all DMorph packs", "YesNo", "Warning") -ne "Yes") { return }
  Set-Busy $true
  try { Clear-AllPacks $g ${function:Say} $script:packMan } catch { Say ("Not done: " + $_.Exception.Message) "bad" }
  finally { Set-Busy $false; Show-Packs $false; Show-HdAgain }
})

# ================================================================== HD packs page (2 Jan 2027, the same way: "simple")
$script:into = $pageHd
$hdTop = Label "" 22 0 $W 22 $fg
$hdView = New-Object Windows.Forms.ListView
$hdView.CheckBoxes = $true
$hdView.Location = New-Object Drawing.Point(22, 30)
$hdView.Size = New-Object Drawing.Size($W, 200)
$hdView.View = "Details"
$hdView.FullRowSelect = $true
$hdView.BackColor = $panel
$hdView.ForeColor = $fg
$hdView.BorderStyle = "FixedSingle"
$hdView.HeaderStyle = "Nonclickable"
$hdView.ShowItemToolTips = $true
[void]$hdView.Columns.Add("Pack", 420)
[void]$hdView.Columns.Add("Size", 120)
[void]$hdView.Columns.Add("Installed", ($W - 22 - 420 - 120))
$pageHd.Controls.Add($hdView)
$hdSum = Label "" 22 0 $W 22 $dim
$hdCredits = Label "" 22 0 $W 22 $dim (New-Object Drawing.Font("Segoe UI", 8.5))
$hdAll = Button "Everything" 22 0 110 $dim
$hdNone = Button "Nothing" 140 0 110 $dim
$hdPurge = Button "Remove all HD packs" (22 + $W - 170 - 8 - 232) 0 232 $red
$hdInstall = Button "Install" (22 + $W - 170) 0 170 $green

# (2 Jan 2027, user: "TIDY and not flooded with info") this tab has no list of messages: one line and a bar where the other
# tabs have theirs. Every detail goes into a log file, which "Details" opens.
$HDLOGFILE = Join-Path $env:TEMP "OctoInstaller-hd.log"
$script:into = $form
$hdBox = New-Object Windows.Forms.Panel
$hdBox.Location = New-Object Drawing.Point(22, 0)
$hdBox.Size = New-Object Drawing.Size($W, 92)
$hdBox.BackColor = $panel
$hdBox.Visible = $false
$form.Controls.Add($hdBox)
$script:into = $hdBox
$hdLine = Label "" 10 0 ($W - 24 - 70) 22 $dim   # (a label's text starts 2 further in: in line with the bar)
$hdMore = New-Object Windows.Forms.LinkLabel
$hdMore.Text = "Details"; $hdMore.TextAlign = "TopRight"
$hdMore.Location = New-Object Drawing.Point(($W - 10 - 70), 0)
$hdMore.Size = New-Object Drawing.Size(70, 22)
$hdMore.LinkColor = $accent; $hdMore.ActiveLinkColor = $accent; $hdMore.LinkBehavior = "HoverUnderline"
$hdMore.Visible = $false
$hdMore.Add_LinkClicked({ try { Start-Process notepad.exe ('"{0}"' -f $HDLOGFILE) } catch { } })
$hdBox.Controls.Add($hdMore)
$hdBar = New-Object Windows.Forms.Panel
$hdBar.Location = New-Object Drawing.Point(12, 0); $hdBar.Size = New-Object Drawing.Size(($W - 24), 10)
$hdBar.BackColor = $line; $hdBar.Visible = $false
$hdFill = New-Object Windows.Forms.Panel
$hdFill.Location = New-Object Drawing.Point(0, 0); $hdFill.Size = New-Object Drawing.Size(0, 10)
$hdFill.BackColor = $green
$hdBar.Controls.Add($hdFill)
$hdBox.Controls.Add($hdBar)
function Set-HdBar([bool]$on) {   # the line alone in the middle of its box, or the line and the bar 8 below it
  $hdBar.Visible = $on
  $top = [int](($hdBox.Height - 22 - $(if ($on) { 8 + $hdBar.Height } else { 0 })) / 2)
  $hdLine.Top = $top; $hdMore.Top = $top; $hdBar.Top = $top + 30
}
function Set-HdLine([string]$text, [string]$kind) {
  $hdMore.Visible = $false   # (only after a job, see Start-HdJob)
  $hdLine.Text = $text
  $hdLine.ForeColor = $(switch ($kind) { "good" { $green } "warn" { $gold } "bad" { $red } default { $fg } })
}
$script:hdFlag = ""   # something in the log needs the player: that in one sentence, and what to do in another
$script:hdVf = $false  # VanillaFixes is new here (kept until an install is through: the player has to start the game with it)
function Write-HdLog([string]$text, [string]$kind) {
  if ($text -like "VanillaFixes: installed*") { $script:hdVf = $true }
  if ($kind -eq "bad") {
    $script:hdFlag = "The HD packs are in, but " + $(if ($text -match "OctoLauncher") { "OctoLauncher has VanillaHelpers switched off. Switch it on in its Mods list." }
      elseif ($text -match "the game loads it by itself") { "another graphics file covers them. Click Details to see which one." } else { "one more step is needed. Click Details to see it." })
  }
  try { Add-Content -LiteralPath $HDLOGFILE -Value ("{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $text) -Encoding UTF8 } catch { }
  [Windows.Forms.Application]::DoEvents()
}
function Show-HdWork {
  $w = $script:hdWork
  if (-not $w) { return }
  $now = [Math]::Min([long]$w.of, [long]($w.done + $script:packDone))   # (both long: with an int first, 5.1 throws above 2 GB)
  Set-HdLine $(if ($w.of -ge 1GB) { "{0}: {1:0.0} of {2:0.0} GB" -f $w.text, ($now / 1GB), ($w.of / 1GB) }
    elseif ($w.of) { "{0}: {1:0} of {2:0} MB" -f $w.text, ($now / 1MB), ($w.of / 1MB) } else { $w.text + "..." }) ""
  $hdFill.Width = $(if ($w.of) { [int]($hdBar.Width * ($now / $w.of)) } else { 0 })
}
$hdTimer = New-Object Windows.Forms.Timer
$hdTimer.Interval = 250
$hdTimer.Add_Tick({ Show-HdWork })
# A job of this tab: buttons off, the bar on, then one sentence for what happened and one for what to do ($work returns it).
function Start-HdJob([string]$head, [scriptblock]$work) {
  try { if ((Test-Path -LiteralPath $HDLOGFILE) -and (Get-Item -LiteralPath $HDLOGFILE).Length -gt 1MB) { Remove-Item -LiteralPath $HDLOGFILE } } catch { }
  $script:hdFlag = ""
  Write-HdLog ("---- {0:d MMM yyyy}, {1}" -f (Get-Date), $head) ""
  Set-HdWork "Getting ready" 0 0
  Set-Busy $true
  Set-HdBar $true; Show-HdWork; $hdTimer.Start()
  $kind = "good"
  try {
    $text = [string](& $work)
    if ($script:hdFlag) { $text = $script:hdFlag; $kind = "warn" }
    elseif ($script:hdVf -and $head -eq "Install") { $text = "The HD packs are in. From now on start the game with VanillaFixes, or turn that on in OctoLauncher."; $kind = "warn"; $script:hdVf = $false }
  } catch {
    $why = $_.Exception.Message; $kind = "bad"
    Write-HdLog ("Not done: {0} @ line {1}" -f $why, $_.InvocationInfo.ScriptLineNumber) ""
    $text = $(if ($why -eq "Close the game first.") { "The game is running. Close it, then try again." }
      elseif ($why -like "Not enough room*") { $why + " Make some room, then press Install again." }
      elseif ($why -eq $PACKHOLDTEXT) { "A test build of DMorph is in this game folder, so nothing was changed." }
      elseif ($why -like "*couldn't download it*") { "The download stopped. Press Install again, it goes on where it was." }
      else { "It stopped before the end. Press {0} again to go on from there." -f $head })
  } finally {
    $hdTimer.Stop(); $script:hdWork = $null; Set-HdBar $false
    Set-Busy $false
    Show-HdPacks $false; Show-Addons
  }
  Write-HdLog $text ""
  Set-HdLine $text $kind
  $hdMore.Visible = $true
}
$script:into = $pageHd

$script:hdBusy = $false
function Get-HdItems { return @($hdView.Items | Where-Object { $_.Tag -and -not $_.Tag.header }) }
function Get-HdTicked { return @(Get-HdItems | Where-Object { $_.Checked } | ForEach-Object { $_.Tag.id }) }
function Show-HdSum {
  $hdSum.Text = ""
  if (-not $script:packMan.hdswitch) { return }
  $all = @(Resolve-HdPacks $script:packMan (Get-HdTicked))
  if (-not $all.Count) { $hdSum.Text = "Nothing ticked."; return }
  $g = $dirBox.Text.Trim(); $there = Test-GameDir $g
  $dm = $(if ($there) { Test-HdDmorph $g } else { $false })
  $sum = [long]($all | ForEach-Object { Get-HdSize $_ $dm } | Measure-Object -Sum).Sum
  $packs = "{0} pack{1}" -f $all.Count, $(if ($all.Count -ne 1) { "s" } else { "" })
  $need = $(if ($there) { [long](Get-HdToGet $g $all (Read-HdRecord $g) | Measure-Object -Property size -Sum).Sum } else { $sum })
  $hdSum.Text = $(if (-not $need) { "Nothing to download - {0}, {1}." -f $packs, (Format-Size $sum) }
    elseif ($need -eq $sum) { "To download: {0} - {1}." -f (Format-Size $need), $packs }
    else { "To download: {0} of {1} - {2}." -f (Format-Size $need), (Format-Size $sum), $packs })
}
function Sync-HdHeaders {
  $script:hdBusy = $true
  foreach ($h in @($hdView.Items | Where-Object { $_.Tag.header })) {
    $in = @(Get-HdItems | Where-Object { $_.Tag.group -eq $h.Tag.header })
    $h.Checked = ($in.Count -gt 0 -and @($in | Where-Object { -not $_.Checked }).Count -eq 0)
  }
  $script:hdBusy = $false
}
function Show-HdPacks([bool]$fetch) {
  $g = $dirBox.Text.Trim()
  $why = ""
  if ($fetch -or -not $script:packMan) { try { $script:packMan = Get-PackManifest } catch { $script:packMan = $null; $why = $_.Exception.Message } }
  $ticked = @{}; foreach ($it in Get-HdItems) { $ticked[$it.Tag.id] = $it.Checked }
  $hd = $script:packMan.hdswitch
  $hdTop.Text = $(if ($hd) { "Tick what you want and press Install (close the game first)." }
    elseif ($script:packMan) { $HDNOTOUT } else { "Couldn't get the list of HD packs. Click the tab again to try once more." })
  $hdCredits.Text = $(if ($hd.credits) { "Thanks to: " + $hd.credits } else { "" })
  if ($why) { Write-HdLog ("Couldn't get the pack list: " + $why) "" }
  $there = Test-GameDir $g
  $state = $(if ($there) { Read-HdRecord $g } else { @{} })
  $dm = $(if ($there) { Test-HdDmorph $g } else { $false })
  $script:hdBusy = $true
  $hdView.BeginUpdate()
  $hdView.Items.Clear()
  $boldF = New-Object Drawing.Font($hdView.Font, [Drawing.FontStyle]::Bold)
  $packs = @($hd.packs | Where-Object { $_ })
  $have = @{}; foreach ($p in $packs) { $have[$p.id] = $(if ($there) { Get-HdHave $g $p $state } else { "" }) }
  # the first time everything is ticked; later only what this player has
  $first = -not @($have.Values | Where-Object { $_ -notin @("", "was") }).Count
  foreach ($grp in @($packs | ForEach-Object { $_.group } | Select-Object -Unique)) {
    $in = @($packs | Where-Object { $_.group -eq $grp })
    $h = New-Object Windows.Forms.ListViewItem(("{0}  ({1})" -f $grp, $in.Count))
    $h.Font = $boldF; $h.ForeColor = $accent; $h.UseItemStyleForSubItems = $true
    [void]$h.SubItems.Add((Format-Size (($in | ForEach-Object { Get-HdSize $_ $dm } | Measure-Object -Sum).Sum)))
    [void]$h.SubItems.Add("")
    $h.Tag = @{ header = $grp }
    $h.ToolTipText = "Tick or untick the whole group."
    [void]$hdView.Items.Add($h)
    foreach ($p in $in) {
      $it = New-Object Windows.Forms.ListViewItem(("      " + $p.name))
      $it.UseItemStyleForSubItems = $false
      [void]$it.SubItems.Add((Format-Size (Get-HdSize $p $dm)))
      $s = $it.SubItems.Add($(switch ($have[$p.id]) { "in" { "yes" } "update" { "update ready" } "part" { "partly" } "check" { "yes, not checked" } "was" { "yes, from before" } default { "" } }))
      $s.ForeColor = $(if ($have[$p.id] -eq "in") { $green } else { $gold })
      $it.Tag = $p
      $needs = @($packs | Where-Object { @($p.needs) -contains $_.id } | ForEach-Object { """" + $_.name + """" })
      $it.ToolTipText = $p.description + $(if ($needs.Count) { "`nNeeds " + ($needs -join ", ") + "." } else { "" })
      $it.Checked = $(if ($ticked.ContainsKey($p.id)) { $ticked[$p.id] } else { $first -or $have[$p.id] -ne "" })
      [void]$hdView.Items.Add($it)
    }
  }
  foreach ($it in Get-HdItems) { if ($it.Checked) { Set-HdTick $it $true } }   # (what it needs too)
  $hdView.EndUpdate()
  $script:hdBusy = $false
  Sync-HdHeaders
  Show-HdSum
  foreach ($b in @($hdAll, $hdNone, $hdInstall)) { $b.Visible = [bool]$hd }   # (no list: nothing to press)
  $hdPurge.Visible = [bool]($hd -or ($there -and @(Get-HdThere $g @(Get-HdKnown $g $null)).Count))
  $n = $(if ($hd -and $there) { @(Get-HdDue $g $script:packMan).Count } else { 0 })
  if ($n) { Set-HdLine ("{0} pack{1} an update. Press Install." -f $n, $(if ($n -eq 1) { " has" } else { "s have" })) "warn" } else { Set-HdLine "" "" }
}
# the DMorph tab changed something: HD's sizes and files depend on it
function Show-HdAgain { if ($hdView.Items.Count) { Show-HdPacks $false } }
# a tick takes what it needs along, an untick what needs it
function Set-HdTick($item, [bool]$on) {
  $item.Checked = $on
  foreach ($it in Get-HdItems) {
    if ($it.Checked -eq $on) { continue }
    if (($on -and @($item.Tag.needs) -contains $it.Tag.id) -or (-not $on -and @($it.Tag.needs) -contains $item.Tag.id)) { Set-HdTick $it $on }
  }
}
$hdView.Add_ItemChecked({
  param($s, $e)
  if ($script:hdBusy -or -not $e.Item.Tag) { return }
  $script:hdBusy = $true
  if ($e.Item.Tag.header) { foreach ($it in Get-HdItems) { if ($it.Tag.group -eq $e.Item.Tag.header) { Set-HdTick $it $e.Item.Checked } } }
  else { Set-HdTick $e.Item $e.Item.Checked }
  $script:hdBusy = $false
  Sync-HdHeaders
  Show-HdSum
})
function Set-HdTicks([bool]$on) {
  $script:hdBusy = $true
  foreach ($it in Get-HdItems) { $it.Checked = $on }
  $script:hdBusy = $false
  Sync-HdHeaders; Show-HdSum
}
$hdAll.Add_Click({ Set-HdTicks $true })
$hdNone.Add_Click({ Set-HdTicks $false })
$hdInstall.Add_Click({
  if ($script:busyNow) { return }
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Set-HdLine "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  try { $script:packMan = Get-PackManifest } catch { }   # (the newest list, not the one from when the window opened)
  if (-not $script:packMan.hdswitch) { Show-HdPacks $false; return }
  $script:hdIds = @(Get-HdTicked)
  $state = Read-HdRecord $g
  $script:hdOff = @(Get-HdItems | Where-Object { -not $_.Checked -and (Get-HdHave $g $_.Tag $state) -notin @("", "was") } | ForEach-Object { $_.Tag })
  if (-not ($script:hdIds.Count + $script:hdOff.Count)) { Set-HdLine "Tick at least one pack first." "warn"; return }
  if ($script:hdOff.Count) {
    $dm = Test-HdDmorph $g
    $q = "You unticked packs you have:`n`n" + (($script:hdOff | ForEach-Object { "  - " + $_.name + " (" + (Format-Size (Get-HdSize $_ $dm)) + ")" }) -join "`n") + "`n`nDelete them?"
    $r = [Windows.Forms.MessageBox]::Show($form, $q, "HD packs", "YesNoCancel", "Question")
    if ($r -eq "Cancel") { return }
    if ($r -ne "Yes") { $script:hdOff = @() }
  }
  Start-HdJob "Install" {
    $g = $dirBox.Text.Trim(); $end = "Nothing was changed."
    if ($script:hdOff.Count) { Remove-HdPacks $g $script:packMan @($script:hdOff | ForEach-Object { $_.id }) ${function:Write-HdLog}; $end = "Done: the packs you unticked are gone." }
    if ($script:hdIds.Count) {
      $end = Install-HdPacks $g $script:packMan $script:hdIds ${function:Write-HdLog}
      Resolve-Launcher $g @("vanillahelpers.dll") ${function:Write-HdLog} ${function:Ask-Launcher}
    }
    return $end
  }
})
$hdPurge.Add_Click({
  if ($script:busyNow) { return }
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Set-HdLine "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  $files = @(Get-HdThere $g @(Get-HdKnown $g $script:packMan))
  if (-not $files.Count) { Set-HdLine "There are no HD packs in this game folder." ""; return }
  $q = ("Delete every HD pack ({0})?`n`nDMorph's packs, your addons and the game's own files stay." -f (Format-Size (($files | Measure-Object -Property Length -Sum).Sum)))
  if ([Windows.Forms.MessageBox]::Show($form, $q, "Remove all HD packs", "YesNo", "Warning") -ne "Yes") { return }
  Start-HdJob "Remove all HD packs" { Clear-AllHdPacks $dirBox.Text.Trim() $script:packMan ${function:Write-HdLog}; return "Done: all HD packs are gone." }
})

# ================================================================== under both pages
$script:into = $form
$progHead = Label "Progress" 22 0 300 22 $dim $bold
$shortcut = New-Object Windows.Forms.LinkLabel
$shortcut.Text = "Put an Octo Installer shortcut on my desktop"
$shortcut.AutoSize = $true
$shortcut.LinkColor = $dim
$shortcut.ActiveLinkColor = $accent
$shortcut.LinkBehavior = "HoverUnderline"
$form.Controls.Add($shortcut)
$log = New-Object Windows.Forms.RichTextBox
$log.Location = New-Object Drawing.Point(22, 0)
$log.Size = New-Object Drawing.Size($W, 92)
$log.BackColor = $panel
$log.ForeColor = $fg
$log.BorderStyle = "None"
$log.ReadOnly = $true
$log.Font = New-Object Drawing.Font("Consolas", 9)
$form.Controls.Add($log)
$footer = Label "Old DLLs and addons are kept in DLL-backups in the game folder. Antivirus often blocks SuperWoW: see Antivirus help." 22 0 ($W - 330) 34 $dim
$avBtn = Button "Antivirus help" (22 + $W - 150) 0 150 $gold
$winBtn = Button "Set up Windows" (22 + $W - 310) 0 150 $accent

# the window's height from the DLL lists' rows (the Addons page gets the same room); on a small screen the extras
# list and the log give up room first, then the window scrolls
function Get-ListHeight($v, [int]$rows) {
  $top, $rh = 26, 20
  try {
    [void]$v.Handle
    $r = $v.GetItemRect(0)
    if ($r.Height -ge 12) { $top, $rh = $r.Top, $r.Height }
  } catch { }
  return ($top + $rh * $rows + 4)
}
function Set-Layout([int]$moreRows, [int]$logH, [int]$less = 0) {   # $less = that much off the one long list of the other tabs
  $y = 52
  $oursHead.Top = $y; $oursHint.Top = $y; $y += 24
  $viewOurs.Top = $y; $viewOurs.Height = Get-ListHeight $viewOurs $viewOurs.Items.Count; $y += $viewOurs.Height + 12
  $moreHead.Top = $y; $moreHint.Top = $y; $y += 24
  $viewMore.Top = $y; $viewMore.Height = Get-ListHeight $viewMore $moreRows; $y += $viewMore.Height + 8
  $ownHead.Top = $y + 4; $dllBox.Top = $y + 1; $dllAdd.Top = $y; $y += 38
  foreach ($b in @($oursBtn, $none, $dmBtn, $checkBtn, $install)) { $b.Top = $y }
  $pageDll.Height = $y + 36
  $y = [Math]::Max([Math]::Min($y, 202), $y - $less)   # (202: four rows are left)
  $pageH = $y + 36
  $pageAdd.Height = $pageH
  $pagePk.Height = $pageH
  $pageHd.Height = $pageH
  foreach ($b in @($hdAll, $hdNone, $hdPurge, $hdInstall)) { $b.Top = $y }
  $hdCredits.Top = $y - 28; $hdSum.Top = $y - 54
  $hdView.Height = [Math]::Max(80, $hdSum.Top - 6 - $hdView.Top)
  foreach ($b in @($pkStd, $pkAll, $pkNone, $pkPurge, $pkInstall)) { $b.Top = $y }
  $pkOld.Top = $y - 30; $pkSum.Top = $y - 54
  $pkView.Height = [Math]::Max(80, $pkSum.Top - 6 - $pkView.Top)
  foreach ($b in @($addCheck, $addOpen, $addRemove, $addUpd, $addUpdAll)) { $b.Top = $y }
  $startupBox.Top = $y - 30
  $addView.Height = [Math]::Max(80, $startupBox.Top - 6 - $addView.Top)
  $y = $pageTop + $pageH + 8
  $progHead.Top = $y; $shortcut.Top = $y; $shortcut.Left = 22 + $W - $shortcut.PreferredWidth; $y += 24
  $log.Top = $y; $log.Height = $logH
  $hdBox.Top = $y; $hdBox.Height = $logH; Set-HdBar $hdBar.Visible; $y += $logH + 10
  $footer.Top = $y + 4; $avBtn.Top = $y; $winBtn.Top = $y; $y += 44
  return $y
}
# (2.5.0) again whenever your own DLLs change the extras list's rows
$script:tight = $false   # (a low screen: the tabs differ, Select-Tab fits the window again)
function Fit-Window {
  $form.AutoScrollPosition = New-Object Drawing.Point(0, 0); $form.AutoScroll = $false
  $form.ClientSize = New-Object Drawing.Size((22 + $W + 22), $form.ClientSize.Height)
  $wide = $form.Width
  $need = Set-Layout $viewMore.Items.Count 92
  $edge = $form.Height - $form.ClientSize.Height
  $room = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Height - $edge - 8
  if ($need -gt $room) { $need = Set-Layout ([Math]::Max(3, $viewMore.Items.Count - [Math]::Ceiling(($need - $room) / 20))) 92 }
  if ($need -gt $room) { $need = Set-Layout 3 60 }
  # (2 Jan 2027) still too tall: the tabs with one long list take it off that list, so their buttons stay in sight
  $script:tight = $need -gt $room
  if ($script:tight -and $script:curTab -ne "DLLs") { $need = Set-Layout 3 60 ($need - $room) }
  if ($need -gt $room) { $form.AutoScroll = $true; $form.AutoScrollMinSize = New-Object Drawing.Size(0, $need); $need = $room }
  $form.Size = New-Object Drawing.Size($wide, ($need + $edge))   # (the scroll bar goes into the right margin)
}
Fit-Window

# a grey hint in the empty link box
try {
  Add-Type -Namespace Octo -Name Cue -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, string l);
'@
  $form.Add_Load({
    [void][Octo.Cue]::SendMessage($urlBox.Handle, 0x1501, [IntPtr]1, "https://github.com/someone/SomeAddon")
    [void][Octo.Cue]::SendMessage($dllBox.Handle, 0x1501, [IntPtr]1, "Paste a link: the DLL's page (GitHub, Codeberg, octowow.st), its .dll or a .zip")
  })
} catch { }

$AVHELP = @"
Windows Defender (and other antivirus programs) often block SuperWoW. It changes how the game runs, which looks like what cheats and viruses do. It's a well-known OctoWoW / Turtle WoW mod, but only allow it if you trust it.

The easy way - allow what was blocked:
  1. Open Windows Security (the button below does it).
  2. Virus & threat protection > Protection history.
  3. Click the newest SuperWoW item > Actions > Allow on device.
  4. Press Install / update here again.

If it keeps getting blocked - exclude the game folder:
  1. Windows Security > Virus & threat protection.
  2. Under 'Virus & threat protection settings' click Manage settings.
  3. Scroll to Exclusions > Add or remove exclusions.
  4. Add an exclusion > Folder > pick your game folder (the one with WoW.exe).
  5. Press Install / update here again. (This tool downloads into the game folder, so the exclusion covers it.)

Another antivirus (Avast, Norton, McAfee ...): find its Quarantine or Exceptions, restore SuperWoWhook.dll or add the game folder as an exception.

Open Windows Security now?
"@
$avBtn.Add_Click({
  $r = [Windows.Forms.MessageBox]::Show($form, $AVHELP, "Antivirus help - allowing SuperWoW", "YesNo", "Information")
  if ($r -eq "Yes") { try { Start-Process "windowsdefender://threat" } catch { Start-Process "ms-settings:windowsdefender" } }
})

# (2.3.0) Set up Windows for the game: shows what would change, asks, then does it (Put back offered when all set)
$winBtn.Add_Click({
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Say "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  $ch = Get-WinChanges $g
  $canUndo = Test-Path (Join-Path $g $WINSAVE)
  if ($ch.Count -eq 0) {
    $msg = "Windows is already set up for the most FPS (Game Mode, no background recording, the fast graphics card, best performance power)."
    if ($canUndo) {
      if ([Windows.Forms.MessageBox]::Show($form, "$msg`n`nPut Windows back the way it was before the Installer changed it?", "Set up Windows", "YesNo", "Information") -eq "Yes") { [void](Undo-WinChanges $g ${function:Say}) }
    } else { [void][Windows.Forms.MessageBox]::Show($form, $msg, "Set up Windows", "OK", "Information") }
    return
  }
  $lines = ($ch | ForEach-Object { "  - " + $_.What }) -join "`n"
  $q = "These Windows settings would change for the most FPS:`n`n$lines`n`nOnly your own user's settings, no admin. The old values are saved - press this button again later to put them back. Your graphics card's app (NVIDIA / AMD) is not touched: UpsiUI's Performance page lists those steps.`n`nChange them now?"
  if ([Windows.Forms.MessageBox]::Show($form, $q, "Set up Windows", "YesNo", "Question") -ne "Yes") { return }
  Set-Busy $true
  try {
    $n = Set-WinChanges $g $ch ${function:Say}
    try { [void](Write-PcReport $g) } catch { }
    Say ("Windows: $n setting(s) changed. Restart the game if it is running (the graphics card choice counts from its next start).") "good"
  } finally { Set-Busy $false }
})

function Ask-Launcher([string]$q) { return [Windows.Forms.MessageBox]::Show($form, $q, "OctoLauncher", "YesNo", "Question") -eq "Yes" }
function Say([string]$text, [string]$kind) {
  $c = switch ($kind) { "good" { $green } "warn" { $gold } "bad" { $red } "info" { $accent } "dim" { $dim } default { $fg } }
  $log.SelectionStart = $log.TextLength
  $log.SelectionLength = 0
  $log.SelectionColor = $c
  $log.AppendText($text + "`r`n")
  $log.ScrollToCaret()
  [System.Windows.Forms.Application]::DoEvents()
}

# ---- tabs
$script:curTab = ""
$script:ready = 0
function Show-TabLooks {
  foreach ($t in @(@($tabAdd, "Addons"), @($tabDll, "DLLs"), @($tabPk, "Packs"), @($tabHd, "HD"))) {
    $b, $name = $t[0], $t[1]
    if ($script:curTab -eq $name) {
      $b.BackColor = $accent; $b.ForeColor = $bg; $b.FlatAppearance.BorderColor = $accent
    } else {
      $b.BackColor = $panel; $b.FlatAppearance.BorderColor = $line
      $b.ForeColor = $(if ($name -eq "Addons" -and $script:ready -gt 0) { $gold } else { $fg })
    }
  }
  $tabAdd.Text = $(if ($script:ready -gt 0) { "Addons  -  {0} update{1}" -f $script:ready, $(if ($script:ready -ne 1) { "s" } else { "" }) } else { "Addons" })
}
function Select-Tab([string]$name) {
  $script:curTab = $name
  $pageAdd.Visible = ($name -eq "Addons")
  $pageDll.Visible = ($name -eq "DLLs")
  $pagePk.Visible = ($name -eq "Packs")
  $pageHd.Visible = ($name -eq "HD"); $hdBox.Visible = ($name -eq "HD"); $log.Visible = ($name -ne "HD")
  # (both packs tabs read the one list: whichever opens first gets it)
  if ($name -eq "Packs" -and -not $pkView.Items.Count) { Show-Packs $false }
  if ($name -eq "HD" -and -not $hdView.Items.Count) { Show-HdPacks $false }
  Show-TabLooks
  if ($script:tight) { Fit-Window }
}
$tabAdd.Add_Click({ Select-Tab "Addons" })
$tabDll.Add_Click({ Select-Tab "DLLs" })
$tabPk.Add_Click({ Select-Tab "Packs" })
$tabHd.Add_Click({ Select-Tab "HD" })

# ---- the DLLs page
function Refresh-State {
  $g = $dirBox.Text.Trim()
  if (Test-GameDir $g) {
    if (Test-Path (Join-Path $g "dlls.txt")) {
      $dirState.Text = "OK - WoW.exe and dlls.txt found."
      $dirState.ForeColor = $green
    } else {
      $dirState.Text = "WoW.exe found, no dlls.txt yet (a fresh install) - the DLLs tab's Install / update makes it, and sets up VanillaFixes if needed."
      $dirState.ForeColor = $green
    }
    # (2.3.0) the PC report for UpsiUI, once per folder each time the window is open
    if ($script:pcFor -ne $g) { $script:pcFor = $g; try { [void](Write-PcReport $g) } catch { } }
    # (3.3.2, MarcoH: two game folders) a new folder is remembered at once, and the packs tab reads ITS status
    # (before, both waited for an install or update, so the window kept showing the old folder's packs)
    if ($script:stateFor -ne $g) {
      $first = -not $script:stateFor
      $script:stateFor = $g
      try { Set-Content -Path $memo -Value $g } catch { }
      if (-not $first -and $script:packMan) {
        if ($pkView.Items.Count) { $pkView.Items.Clear(); Show-Packs $false }
        if ($hdView.Items.Count) { $hdView.Items.Clear(); Show-HdPacks $false }
      }
    }
    try { if (-not $script:iconSet) { $form.Icon = [Drawing.Icon]::ExtractAssociatedIcon((Join-Path $g "WoW.exe")); $script:iconSet = $true } } catch { }
  } elseif ($g) {
    $dirState.Text = "No WoW.exe in this folder. Press Browse and pick the folder WoW.exe is in."
    $dirState.ForeColor = $red
  } else {
    $dirState.Text = "Press Browse and pick your OctoWoW folder (the one with WoW.exe in it)."
    $dirState.ForeColor = $gold
  }
  Show-OwnDlls
  foreach ($v in $views) {
    foreach ($it in $v.Items) {
      $have = Get-Have $it.Tag $g
      $it.SubItems[1].Text = $have
      $it.SubItems[1].ForeColor = $(if ($have -match "^(not installed|needs )") { $dim } elseif ($have -match "not in dlls|no addon|addon only") { $gold } else { $fg })
      # (a DLL that comes with one of our addons can't go in without that addon)
      if ($have -like "needs *") { $it.Checked = $false }
    }
  }
  Show-Addons
}

# (2.5.0) your own DLLs: first rows of the extras, read from the game folder (ticks kept through a refresh)
function Show-OwnDlls {
  $g = $dirBox.Text.Trim()
  $ticked = @{}
  $old = @($viewMore.Items | Where-Object { $_.Tag.Own })
  foreach ($it in $old) { $ticked[$it.Tag.File.ToLower()] = $it.Checked; $viewMore.Items.Remove($it) }
  $script:own = $(if (Test-GameDir $g) { try { Read-OwnDlls $g } catch { Say ("Couldn't read " + $OWNFILE + ": " + $_.Exception.Message) "bad"; New-Object System.Collections.ArrayList } } else { New-Object System.Collections.ArrayList })
  $i = 0
  foreach ($d in $script:own) {
    $it = New-DllItem $d $viewMore
    $k = $d.File.ToLower()
    if ($ticked.ContainsKey($k)) { $it.Checked = $ticked[$k] }
    $viewMore.Items.Insert($i, $it) | Out-Null
    $i++
  }
  if ($old.Count -ne $script:own.Count) { Fit-Window }
}
function Add-FromDllBox {
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Say "Pick your game folder first - the one with WoW.exe in it." "warn"; return }
  Set-Busy $true
  try {
    $rec = Add-OwnDll $g $dllBox.Text ${function:Say}
    $dllBox.Text = ""
    Refresh-State
    Say ("{0} is on your list (first in the extras, ticked). Press Install / update to put it in the game." -f $rec.Name) "good"
  } catch {
    Say ("Not added: " + $_.Exception.Message) "bad"
  } finally { Set-Busy $false }
}
$dllAdd.Add_Click({ Add-FromDllBox })
$dllBox.Add_KeyDown({ param($s, $e) if ($e.KeyCode -eq "Return") { $e.SuppressKeyPress = $true; Add-FromDllBox } })

$browse.Add_Click({
  $dlg = New-Object Windows.Forms.FolderBrowserDialog
  $dlg.Description = "Pick your OctoWoW folder - the one with WoW.exe in it."
  if ($dirBox.Text -and (Test-Path $dirBox.Text)) { $dlg.SelectedPath = $dirBox.Text }
  if ($dlg.ShowDialog($form) -eq "OK") { $dirBox.Text = $dlg.SelectedPath; Refresh-State }
})
$dirBox.Add_Leave({ Refresh-State })
$oursBtn.Add_Click({
  foreach ($it in $viewOurs.Items) { $it.Checked = (-not $it.Tag.Optional) -and -not ($it.SubItems[1].Text -like "needs *") }
  foreach ($it in $viewMore.Items) { $it.Checked = $false }
})
# what DMorph needs, on top of what is ticked already
$dmBtn.Add_Click({
  $names = @(); $noAddon = $false
  foreach ($v in $views) { foreach ($it in $v.Items) {
    if (-not $it.Tag.DMorph) { continue }
    if ($it.SubItems[1].Text -like "needs *") { $noAddon = $true; continue }
    $it.Checked = $true; $names += $it.Tag.Name
  } }
  Say ("Ticked for DMorph: {0}. Now press Install / update (game closed)." -f ($names -join ", ")) "info"
  if ($noAddon) { Say "DmorphHelper comes with DMorph itself: put DmorphOcto in on the Addons tab, or press Install on the DMorph packs tab." "warn" }
})
$none.Add_Click({ foreach ($v in $views) { foreach ($it in $v.Items) { $it.Checked = $false } } })

$busyList = @($install, $checkBtn, $browse, $dllAdd,$oursBtn, $none, $dmBtn, $avBtn, $winBtn, $addBtn, $addCheck, $addOpen, $addRemove, $addUpd, $addUpdAll, $tabAdd, $tabDll, $tabPk, $tabHd, $pkStd, $pkAll, $pkNone, $pkPurge, $pkInstall, $hdAll, $hdNone, $hdPurge, $hdInstall)
$form.Add_FormClosing({ if ($script:busyNow -and $_.CloseReason -eq [Windows.Forms.CloseReason]::UserClosing) { $_.Cancel = $true; if ($script:curTab -ne "HD") { Say "Still working - wait for it to finish, then close the window." "warn" } } })
function Set-Busy([bool]$on) {
  $script:busyNow = $on   # (3.1.3) the window stays alive mid-download: one job at a time (right-click menu, tray)
  foreach ($b in $busyList) { $b.Enabled = -not $on }
  $form.Cursor = $(if ($on) { [Windows.Forms.Cursors]::WaitCursor } else { [Windows.Forms.Cursors]::Default })
}
function Run([bool]$check) {
  if ($script:busyNow) { return }
  $picked = @(foreach ($v in $views) { foreach ($it in $v.Items) { if ($it.Checked) { $it.Tag } } })
  if ($picked.Count -eq 0) { Say "Tick at least one DLL first." "warn"; return }
  $log.Clear()
  Set-Busy $true
  try {
    $g = $dirBox.Text.Trim()
    Say ("Game folder: " + $g) "dim"
    $msg = Invoke-Install $g $picked $check ${function:Say}
    Say "" ""
    Say $msg $(if ($check) { "info" } else { "good" })
    Resolve-Launcher $g @($picked | Where-Object { $_.File } | ForEach-Object { $_.File.ToLower() }) ${function:Say} $(if ($check) { $null } else { ${function:Ask-Launcher} })
    try { Set-Content -Path $memo -Value $g } catch { }
  } catch {
    Say ("Not done: " + $_.Exception.Message) "bad"
  } finally {
    Set-Busy $false
    Refresh-State
  }
}
$install.Add_Click({ Run $false })
$checkBtn.Add_Click({ Run $true })

# ---- the Addons page
$script:addons = New-Object System.Collections.ArrayList
function Get-Ago([string]$iso) {
  $d = [DateTime]::MinValue
  if (-not $iso -or -not [DateTime]::TryParse($iso, [ref]$d)) { return "" }
  $m = ((Get-Date) - $d).TotalMinutes
  if ($m -lt 1) { return "just now" }
  if ($m -lt 60) { return ("{0} min ago" -f [int]$m) }
  if ($m -lt 48 * 60) { return ("{0} h ago" -f [int]($m / 60)) }
  return $d.ToString("d MMM")
}
function Test-Ready($r) { return ([bool]($r.Latest -and $r.Sha -and $r.Latest -ne $r.Sha)) }
function Test-Missing($r, [string]$g) {
  foreach ($f in @($r.Folders)) { if ($f -and -not (Test-Path (Join-Path $g ("Interface\AddOns\" + $f)))) { return $true } }
  return $false
}
function Show-Addons {
  $g = $dirBox.Text.Trim()
  $script:addons = $(if (Test-GameDir $g) { try { Read-AddonList $g } catch { Say ("Couldn't read " + $ADDONFILE + ": " + $_.Exception.Message) "bad"; New-Object System.Collections.ArrayList } } else { New-Object System.Collections.ArrayList })
  # ticks stay on through a refresh
  $was = @{}
  foreach ($i in $addView.Items) { if ($i.Checked -and $i.Tag) { $was[(Get-AddonKey $i.Tag)] = $true } }
  $addView.BeginUpdate()
  $addView.Items.Clear()
  $script:ready = 0
  $last = ""
  # ours first (followed or not), then the rest
  $rows = New-Object System.Collections.ArrayList
  $hidden = if (Test-GameDir $g) { Get-Hidden $g } else { @() }
  $script:hiddenCount = 0
  foreach ($o in $OURADDONS) {
    $src = ConvertTo-Source $o.Url
    $m = @($script:addons | Where-Object { $_.Host -eq $src.Host -and $_.Owner -ieq $src.Owner -and $_.Repo -ieq $src.Repo })
    if ($m.Count -gt 0) { [void]$rows.Add($m[0]) }
    elseif ($hidden -contains (Get-AddonKey $src)) { $script:hiddenCount++ }
    else { [void]$rows.Add(@{ Builtin = $true; Name = $o.Name; Folder = $o.Folder; Folders = @($(if ($o.Folders) { $o.Folders } else { $o.Folder })); Url = $o.Url; Page = $src.Page; About = $o.About; Std = $o.Tag; Host = $src.Host; Owner = $src.Owner; Repo = $src.Repo }) }
  }
  foreach ($r in $script:addons) { if (-not $rows.Contains($r)) { [void]$rows.Add($r) } }
  foreach ($r in $rows) {
    if ($r.Builtin) {
      $it = New-Object Windows.Forms.ListViewItem($r.Name + (Get-AddonBy $r))
      $it.UseItemStyleForSubItems = $false
      $it.Font = $bold
      # (2.5.2, downVote: "Cannot bind argument to parameter 'Path' because it is an empty string") no game folder
      # found yet = empty $g: Join-Path/Test-Path refuse "", so the window never opened. Rows show "Not installed".
      $there = [bool](Test-GameDir $g)
      $dst = $(if ($there) { Join-Path $g ("Interface\AddOns\" + $r.Folder) } else { "" })
      $there = [bool]($there -and (Test-Path $dst))
      $ver = if ($there) { Get-TocVersion (Join-Path $dst ($r.Folder + ".toc")) } else { "" }
      [void]$it.SubItems.Add($ver)
      [void]$it.SubItems.Add("")
      $st = $it.SubItems.Add("")
      if ($there -and (Test-Path (Join-Path $dst ".git"))) { $st.Text = "In OctoLauncher - tick it to take it over here"; $st.ForeColor = $dim }
      elseif ($there) { $st.Text = "Installed - tick it to update it from here"; $st.ForeColor = $fg }
      else { $st.Text = "Not installed - tick it to install"; $st.ForeColor = $accent }
      $s = $it.SubItems.Add($(if ($r.Std) { $r.Std + ": " } else { "ours: " }) + $r.About); $s.ForeColor = $green
      $it.ToolTipText = $r.Page + "`nTick it, then press Install / update ticked. Double-click: open its page."
      $it.Tag = $r
      $it.Checked = [bool]$was[(Get-AddonKey $r)]
      [void]$addView.Items.Add($it)
      continue
    }
    $it = New-Object Windows.Forms.ListViewItem($(if (@($r.Folders).Count -gt 1) { "{0}  (+{1} more)" -f ($r.Name + (Get-AddonBy $r)), (@($r.Folders).Count - 1) } else { $r.Name + (Get-AddonBy $r) }))
    $it.UseItemStyleForSubItems = $false
    $it.Font = $bold
    [void]$it.SubItems.Add([string]$r.Version)
    [void]$it.SubItems.Add((Get-ShortDate $r.Date))
    $st = $it.SubItems.Add("")
    $tip = $r.Page + "`nFolders: " + (@($r.Folders) -join ", ") + "`nBranch: " + $r.Branch
    if (Test-Missing $r $g) {
      $st.Text = "Folder missing - press Update to put it back"; $st.ForeColor = $red; $script:ready++
    } elseif (Test-Ready $r) {
      $st.Text = "Update ready (" + (Get-ShortDate $r.LatestDate) + ")"; $st.ForeColor = $gold; $st.Font = $bold; $script:ready++
      $msg = ([string]$r.LatestMessage -split "`n")[0]
      if ($msg) { $tip += "`nNewest change: " + $msg }
    } elseif ($r.Error) {
      $st.Text = "Couldn't check: " + $r.Error; $st.ForeColor = $gold
    } elseif ($r.Latest) {
      $st.Text = "Up to date"; $st.ForeColor = $green
    } else {
      $st.Text = "Not checked yet"; $st.ForeColor = $dim
    }
    $from = $r.Owner + "/" + $r.Repo
    if ($r.Host -ne "github.com") { $from = $r.Host + "/" + $r.Prefix + $from }
    if ($r.Branch -and $r.Branch -notmatch '^(main|master)$') { $from += " (" + $r.Branch + ")" }
    $s = $it.SubItems.Add($from); $s.ForeColor = $dim
    $it.ToolTipText = $tip + "`nDouble-click: open its page. Right-click: more."
    $it.Tag = $r
    $it.Checked = [bool]$was[(Get-AddonKey $r)]
    [void]$addView.Items.Add($it)
    if ($r.Checked -and $r.Checked -gt $last) { $last = $r.Checked }
  }
  $addView.EndUpdate()
  $listHead.Text = $(if ($script:addons.Count -gt 0) { "Your addons ({0})" -f $script:addons.Count } else { "Your addons" })
  $checkedLbl.Text = $(if ($last) { "Last looked for updates: " + (Get-Ago $last) } else { "" })
  $addUpdAll.Text = $(if ($script:ready -gt 0) { "Update all ({0})" -f $script:ready } else { "Update all" })
  $showOurs.Visible = ($script:hiddenCount -gt 0)
  $showOurs.Text = "Show ours again ({0})" -f $script:hiddenCount
  Show-TabLooks
}
# the ticked rows; none ticked = the clicked (selected) ones
function Get-Picked {
  $t = @($addView.CheckedItems | Where-Object { $_.Tag } | ForEach-Object { $_.Tag })
  if ($t.Count -gt 0) { return $t }
  return @($addView.SelectedItems | Where-Object { $_.Tag } | ForEach-Object { $_.Tag })
}
# run an addon job with the buttons off; $work gets the game folder
function Invoke-AddonJob([scriptblock]$work) {
  if ($script:busyNow) { return }
  $g = $dirBox.Text.Trim()
  if (-not (Test-GameDir $g)) { Say "Pick your game folder first (Browse) - the one with WoW.exe in it." "warn"; return }
  $log.Clear()
  Set-Busy $true
  try { & $work $g; try { Set-Content -Path $memo -Value $g } catch { } }
  catch { Say ("Not done: " + $_.Exception.Message) "bad" }
  finally { Set-Busy $false; Show-Addons }
}
function Add-FromBox {
  Invoke-AddonJob {
    param($g)
    $r = @(Add-GitAddon $g $urlBox.Text ${function:Say})[-1]
    Say "" ""
    Say ("Done! {0} is installed and will be checked for updates. In game: /reload (or log in) to load it." -f $r.Name) "good"
    $urlBox.Text = ""
  }
}
$addBtn.Add_Click({ Add-FromBox })
$urlBox.Add_KeyDown({ param($s, $e) if ($e.KeyCode -eq "Return") { $e.SuppressKeyPress = $true; Add-FromBox } })
# update these addons (entries from the list on disk, matched by where they come from)
function Update-These($picked) {
  # (2.1.0, user: "this does not require the launcher correct") ones OctoLauncher put in can be taken over
  $g0 = $dirBox.Text.Trim()
  $git = @($picked | Where-Object { $_.Builtin -and (Test-Path (Join-Path $g0 ("Interface\AddOns\" + $_.Folder + "\.git"))) })
  $script:takeOver = $false
  if ($git.Count -gt 0) {
    $names = ($git | ForEach-Object { $_.Name }) -join ", "
    $a = [Windows.Forms.MessageBox]::Show($form,
      ("{0}: OctoLauncher put {1} in and updates {1} now.`n`nTake {1} over here? The launcher's copy goes to DLL-backups\AddOns and this installer keeps {1} up to date from now on - no launcher needed.`n`nThen also remove {1} from OctoLauncher's Addons list, or the launcher may put its own copy back." -f $names, $(if ($git.Count -gt 1) { "them" } else { "it" })),
      "Take over from OctoLauncher", "OKCancel", "Question")
    if ($a -ne "OK") { return }
    $script:takeOver = $true
  }
  try { Invoke-AddonJob {
    param($g)
    $all = Read-AddonList $g
    $done, $bad = 0, 0
    foreach ($p in $picked) {
      if ($p.Builtin) {
        # one of ours, not followed yet: install it from its link
        try { [void](Add-GitAddon $g $p.Url ${function:Say}); $done++ } catch { Say ("{0}: {1}" -f $p.Name, $_.Exception.Message) "bad"; $bad++ }
        $all = Read-AddonList $g
        continue
      }
      $m = @($all | Where-Object { $_.Host -eq $p.Host -and $_.Owner -eq $p.Owner -and $_.Repo -eq $p.Repo })[0]
      if (-not $m) { continue }
      Say ("Updating {0}..." -f $m.Name) "dim"
      try { [void](Install-GitAddon $g $m $null $all ${function:Say}); $done++ }
      catch { Say $_.Exception.Message "bad"; $bad++ }
      Save-AddonList $g $all
    }
    Say "" ""
    if ($bad -gt 0) { Say ("{0} updated, {1} not (in red above)." -f $done, $bad) "warn" }
    elseif ($done -gt 0) { Say ("Done! {0} addon{1} installed / updated. In game: /reload (or log in) to load it." -f $done, $(if ($done -ne 1) { "s" } else { "" })) "good" }
    foreach ($i in $addView.Items) { $i.Checked = $false }
  } } finally { $script:takeOver = $false }
}
$addUpdAll.Add_Click({
  $g = $dirBox.Text.Trim()
  $todo = @($script:addons | Where-Object { (Test-Ready $_) -or (Test-Missing $_ $g) })
  if ($todo.Count -eq 0) { $log.Clear(); Say "Nothing to update - press Check for updates to look again." "ok"; return }
  Update-These $todo
})
$addUpd.Add_Click({
  $p = Get-Picked
  if ($p.Count -eq 0) { Say "Tick the addons you want first." "warn"; return }
  Update-These $p
})
$addCheck.Add_Click({
  Invoke-AddonJob {
    param($g)
    $all = Read-AddonList $g
    if ($all.Count -eq 0) { Say "No addons in the list yet - paste a link above first." "warn"; return }
    Say ("Looking for updates to {0} addon{1}..." -f $all.Count, $(if ($all.Count -ne 1) { "s" } else { "" })) "dim"
    $n = @(Update-AddonStatus $g $all 0 ${function:Say})[-1]
    if ($n -gt 0) { Say ("{0} update{1} ready - press Update all." -f $n, $(if ($n -ne 1) { "s" } else { "" })) "warn" }
    else { Say "Everything is up to date." "good" }
  }
})
function Open-AddonPage { foreach ($p in (Get-Picked)) { try { Start-Process $p.Page } catch { } } }
$addOpen.Add_Click({ if ((Get-Picked).Count -eq 0) { Say "Click an addon in the list first." "warn" } else { Open-AddonPage } })
$addView.Add_DoubleClick({ Open-AddonPage })
function Remove-Picked {
  # (2.1.0) any row: ours too (they leave the list until "Show ours again")
  $p = @(Get-Picked)
  if ($p.Count -eq 0) { Say "Tick (or click) the addons to remove first." "warn"; return }
  $names = ($p | ForEach-Object { $_.Name }) -join ", "
  $r = [Windows.Forms.MessageBox]::Show($form,
    ("Remove {0} from the list?`n`nYes = also delete the addon from Interface\AddOns (a copy goes to DLL-backups\AddOns, so you can get it back).`nNo = only take it off this list - its files stay as they are." -f $names),
    "Remove addon", "YesNoCancel", "Question")
  if ($r -eq "Cancel") { return }
  Invoke-AddonJob {
    param($g)
    $ourKeys = @($OURADDONS | ForEach-Object { Get-AddonKey (ConvertTo-Source $_.Url) })
    $hide = @(Get-Hidden $g)
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    foreach ($x in $p) {
      $k = Get-AddonKey $x
      if ($ourKeys -contains $k) { $hide += $k }
      if ($x.Builtin) {
        if ($r -eq "Yes") {
          foreach ($xf in @($x.Folders)) {
            if (-not (Test-Path (Join-Path $g ("Interface\AddOns\" + $xf)))) { continue }
            Backup-AddonFolder $g $xf $stamp
            Say ("{0}: removed (a copy is in DLL-backups\AddOns)." -f $xf) "good"
            if (Test-Path (Join-Path ($g + "\DLL-backups\AddOns\" + $xf + "." + $stamp) ".git")) { Say ("  OctoLauncher put it in: remove it in the launcher's Addons list too, or it comes back.") "warn" }
          }
        } else { Say ("{0}: taken off the list." -f $x.Name) "good" }
      } else { Remove-GitAddon $g $x ($r -eq "Yes") ${function:Say} }
    }
    Set-Hidden $g $hide
  }
}
$addRemove.Add_Click({ Remove-Picked })
$addView.Add_MouseUp({
  param($s, $e)
  if ($e.Button -ne [Windows.Forms.MouseButtons]::Right) { return }
  $hit = $s.HitTest($e.Location)
  if (-not $hit.Item -or -not $hit.Item.Tag) { return }
  if (-not $hit.Item.Selected) { $s.SelectedItems.Clear(); $hit.Item.Selected = $true }
  $addMenu.Show($s, $e.Location)
})
$amUpdate.Add_Click({ Update-These (Get-Picked) })
$amPage.Add_Click({ Open-AddonPage })
$amFolder.Add_Click({
  $g = $dirBox.Text.Trim()
  foreach ($p in (Get-Picked)) { $d = Join-Path $g ("Interface\AddOns\" + $(if ($p.Folder) { $p.Folder } else { @($p.Folders)[0] })); if (Test-Path $d) { Start-Process explorer.exe $d } }
})
$amRemove.Add_Click({ Remove-Picked })

# (2.9.2) automatic updates are ON unless the player switched them off (that choice is remembered in this file)
$script:noAuto = Join-Path $env:APPDATA "OctoInstaller-noauto.txt"
if (-not $Snapshot -and -not (Test-Path (Get-StartupLink)) -and -not (Test-Path $script:noAuto)) {
  $g0 = $(if ($GameDir) { $GameDir } else { Find-GameDir })
  if (Test-GameDir $g0) { try { Set-StartupCheck $true $g0 } catch { } }
}
$startupBox.Checked = Test-Path (Get-StartupLink)
$startupBox.Add_CheckedChanged({
  $g = $dirBox.Text.Trim()
  if ($startupBox.Checked -and -not (Test-GameDir $g)) { $startupBox.Checked = $false; Say "Pick your game folder first." "warn"; return }
  try {
    if ($startupBox.Checked) { Remove-Item $script:noAuto -ErrorAction SilentlyContinue } else { Set-Content $script:noAuto "off" }
    Set-StartupCheck $startupBox.Checked $g
    Say $(if ($startupBox.Checked) { "On: each time Windows starts, new DLL and addon versions go in by themselves." } else { "Off: no more looks when Windows starts." }) "good"
  } catch { Say ("Couldn't change that: " + $_.Exception.Message) "bad" }
})

$shortcut.Add_LinkClicked({
  try {
    $sh = New-Object -ComObject WScript.Shell
    $s = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "Octo Installer.lnk"))
    $s.TargetPath = $script:psexe
    $s.Arguments = ('-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}"' -f $script:me)
    $s.WindowStyle = 7
    $wow = Join-Path $dirBox.Text.Trim() "WoW.exe"
    if (Test-Path $wow) { $s.IconLocation = "$wow,0" }
    $s.Description = "Octo Installer: addons and DLLs for OctoWoW"
    $s.Save()
    Say "Desktop shortcut ""Octo Installer"" made." "good"
  } catch { Say ("Couldn't make the shortcut: " + $_.Exception.Message) "bad" }
})

# ---- start
$dirBox.Text = $(if ($GameDir) { $GameDir } else { Find-GameDir })
# (3.3.1) packs in Data without the HD skin switch crash at the character list: switched on here, no click needed
try { $hg = $dirBox.Text.Trim(); if ($hg -and (Test-Path -LiteralPath (Join-Path $hg "Data")) -and @(Get-ChildItem -LiteralPath (Join-Path $hg "Data") -Filter "patch-Z-octo-*.mpq" -ErrorAction SilentlyContinue).Count) { Sync-PackSwitches $hg $null $null } } catch { }
Refresh-State
# which tab first: -Tab; else the DLLs when one our addons need is missing; else the Addons
$first = $Tab
if ($first -notin @("Addons", "DLLs", "Packs", "HD")) {
  $first = "Addons"
  foreach ($it in $viewOurs.Items) { if (-not $it.Tag.Optional -and $it.SubItems[1].Text -match "^not installed") { $first = "DLLs" } }
}
Select-Tab $first
Say "Ready. Addons tab: paste a link to install an addon. DLLs tab: tick what you want and press Install / update." "dim"
# a look for addon updates once the window is up (not again within 20 minutes: GitHub allows 60 looks an hour)
$form.Add_Shown({
  $form.ActiveControl = $(if ($script:curTab -eq "Addons") { $urlBox } else { $install })
  if ($script:addons.Count -gt 0 -and -not $Snapshot) {
    $t = New-Object Windows.Forms.Timer
    $t.Interval = 300
    $t.Add_Tick({
      $this.Stop()
      $g = $dirBox.Text.Trim()
      $checkedLbl.Text = "Looking for updates..."
      [Windows.Forms.Application]::DoEvents()
      try {
        $all = Read-AddonList $g
        $n = @(Update-AddonStatus $g $all 20 $null)[-1]
        Show-Addons
        # (3.1.4, 16 Dec 2026: Lobo's 3.1.2 updated pfUI by itself as the window opened; user: "not with these no
        # will change it") opening the window only LOOKS: nothing is installed without a click. Automatic updates
        # stay with the Windows-start run (-Notify) when "Update automatically" is ticked.
        if ($n -gt 0) {
          Say ("{0} addon update{1} ready (in gold) - press Update all, or tick the ones you want and press Install / update ticked." -f $n, $(if ($n -ne 1) { "s" } else { "" })) "warn"
        }
      } catch { Show-Addons }
    })
    $t.Start()
  }
})
if ($Snapshot) {
  # (screenshots for the README: the window shown for a moment on top, with
  # -SnapshotCheck after a "Check for updates", and copied from the screen)
  $form.StartPosition = "Manual"
  $form.Location = $(if ($env:OCTO_DRAW -eq "1") { New-Object Drawing.Point(-8000, -8000) } else { New-Object Drawing.Point(40, 40) })   # (drawn, not copied: nothing pops up)
  $form.TopMost = $env:OCTO_DRAW -ne "1"
  $form.ShowInTaskbar = $false
  $form.Show()
  for ($i = 0; $i -lt 10; $i++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 50 }
  if ($SnapshotCheck) { Run $true }
  # (3.0.0) OCTO_DRAW=1: the window drawn into the picture (no copy of the screen)
  if ($env:OCTO_DRAW -eq "1") {
    if ($env:OCTO_COFFEE_BIG) {   # with the coffee panel, by PrintWindow: DrawToBitmap paints overlapping controls in the wrong order
      $script:coffeeBig.BringToFront(); $script:coffeeBig.Visible = $true; [System.Windows.Forms.Application]::DoEvents()
      Add-Type -Namespace Octo -Name Prt -MemberDefinition '[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);'
      $cb = New-Object Drawing.Bitmap($form.Width, $form.Height); $cg = [Drawing.Graphics]::FromImage($cb); $dc = $cg.GetHdc()
      [void][Octo.Prt]::PrintWindow($form.Handle, $dc, 2); $cg.ReleaseHdc($dc); $cg.Dispose()
      $cb.Save($Snapshot, [Drawing.Imaging.ImageFormat]::Png); $form.Close(); return
    }
    $bmp = New-Object Drawing.Bitmap($form.Width, $form.Height)
    $form.DrawToBitmap($bmp, (New-Object Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
    $bmp.Save($Snapshot, [Drawing.Imaging.ImageFormat]::Png)
    if ($env:OCTO_COFFEE) {   # a picture of the coffee window too (tests)
      Show-Coffee; [System.Windows.Forms.Application]::DoEvents()
      $cb = New-Object Drawing.Bitmap($script:coffeeWin.Width, $script:coffeeWin.Height)
      $script:coffeeWin.DrawToBitmap($cb, (New-Object Drawing.Rectangle(0, 0, $cb.Width, $cb.Height)))
      $cb.Save($env:OCTO_COFFEE, [Drawing.Imaging.ImageFormat]::Png)
    }
    $form.Close()
    return
  }
  for ($i = 0; $i -lt 10; $i++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 50 }
  # the screen is copied in real pixels: scaled displays (150% ...) make the
  # window that much bigger there
  Add-Type -Namespace Octo -Name Gdi -MemberDefinition @'
[DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr h);
[DllImport("gdi32.dll")] public static extern int GetDeviceCaps(IntPtr hdc, int i);
'@
  [double]$scale = [Octo.Gdi]::GetDeviceCaps([Octo.Gdi]::GetDC([IntPtr]::Zero), 118)
  $scale = $scale / [Windows.Forms.Screen]::PrimaryScreen.Bounds.Width
  if ($scale -lt 1) { $scale = 1.0 }
  # (Windows 11 puts an invisible 7 px border left, right and below: left out)
  [int]$edge = 7 * $scale
  [int]$w = $form.Width * $scale - 2 * $edge
  [int]$h = $form.Height * $scale - $edge
  [int]$x = $form.Left * $scale + $edge
  [int]$y = $form.Top * $scale
  $bmp = New-Object Drawing.Bitmap($w, $h)
  $gr = [Drawing.Graphics]::FromImage($bmp)
  $gr.CopyFromScreen((New-Object Drawing.Point($x, $y)), (New-Object Drawing.Point(0, 0)), (New-Object Drawing.Size($w, $h)))
  $gr.Dispose()
  $bmp.Save($Snapshot, [Drawing.Imaging.ImageFormat]::Png)
  $form.Close()
  return
}
[void]$form.ShowDialog()
