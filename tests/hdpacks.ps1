# OctoInstaller.ps1's HD packs (2 Jan 2027): alone, next to DMorph's packs, and coming from HD Switch 1.2.7.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\hdpacks.ps1        (a pretend game folder, no internet)
#   ... -Part 1 or 2 does one half: 1 = what goes where, 2 = an install stopped at every single step
param([int]$Part = 0)
$ErrorActionPreference = "Stop"
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octohd-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; $data = Join-Path $game "Data"
New-Item -ItemType Directory -Path $data | Out-Null
$env:TEMP = $root   # (its downloads and log stay in the pretend folder)
Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$ErrorActionPreference = "Stop"
$fails = 0; $log = New-Object Collections.ArrayList
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++; $log | Select-Object -Last 12 | ForEach-Object { Write-Host "        $_" }; Write-Host ("        Data: " + (Names)) } }
$say = { param($m, $c) [void]$log.Add("[$c] $m") }
function Said($re) { return @($log | Where-Object { $_ -match $re }).Count -gt 0 }

# ---- a small world of its own: what "the internet" has, and a list of the same shape as the real one
$script:running = $false; $script:free = 500GB; $script:web = @{}; $script:got = @(); $script:hashed = @(); $script:step = 0; $script:stopAt = 0
function Test-GameRunning($g) { $script:running }
function Get-HdFree($g) { $script:free }
function Install-VanillaFixes { }
function Find-OldDmorphPatches { @() }
function Step { $script:step++; if ($script:step -eq $script:stopAt) { throw "stopped here" } }
function Get-PackFile([string]$url, [string]$dest, [long]$size, [string]$sha, $say, [string]$label) {
  if ($script:step + 1 -eq $script:stopAt) { [IO.File]::WriteAllBytes($dest + ".part", [byte[]](1, 2)) }   # (half a download stays as .part)
  Step
  if ($url -like "*.mpq" -and $url -notlike "http://ours/*") { throw "not from our own server: $url" }
  $b = $script:web[$url]; if (-not $b) { $b = [Text.Encoding]::ASCII.GetBytes("pack VanillaHelpers.dll") }
  if (Test-Path -LiteralPath ($dest + ".part")) { Remove-Item -LiteralPath ($dest + ".part") }
  [IO.File]::WriteAllBytes($dest, $b); $script:got += ($url -split "/")[-1]
}
foreach ($n in "Move-HdFile", "Remove-HdFile", "Move-ToHdKeep", "Save-HdRecord") {   # the real ones, but they can stop too
  $real = (Get-Item "function:$n").ScriptBlock
  Set-Item "function:script:$n" ([scriptblock]::Create("Step; & `$script:real_$($n -replace '-', '') @args"))
  Set-Variable -Scope Script -Name ("real_" + ($n -replace "-", "")) -Value $real
}
$realSha = ${function:Get-HdSha}
function Get-HdSha([string]$p, [bool]$count) { $script:hashed += (Split-Path $p -Leaf); & $realSha $p }
$sha = [Security.Cryptography.SHA256]::Create()
function Get-Bytes([string]$n) { [Text.Encoding]::ASCII.GetBytes("pack " + $n) }
function Get-Hash([byte[]]$b) { [BitConverter]::ToString($sha.ComputeHash($b)) -replace "-", "" }
# "A" = Reforged's own (was patch-A.mpq), "A2" = ours for everybody, "Az2" = with DMorph only, "H" = ours
function F([string]$x, [string]$v = "") {
  $l = $x.Substring(0, 1); $kind = $x.Substring(1)
  $name = $(if ($kind -eq "z2") { "patch-Z-zhd-${l}2.mpq" } else { "patch-hd-$l$kind.mpq" })
  $b = Get-Bytes ($name + $v)
  $f = [ordered]@{ name = $name; size = $b.Length; sha256 = (Get-Hash $b) }
  if ($kind -eq "z2") { $f.only = "dmorph" }
  if ($kind -eq "" -and $l -notin "H", "R") { $f.was = "patch-$l.mpq" }
  $f.key = "hd/$v/$name"; $script:web["http://ours/" + $f.key] = $b
  if ($kind -eq "" -and $l -in "A", "G", "T") { $f.withDmorph = "patch-Z-zhd-$l.mpq" }
  [pscustomobject]$f
}
function P($id, $files, $needs, [string]$v = "") { $f = @($files | ForEach-Object { F $_ $v }); [pscustomobject]@{ id = $id; group = "G"; name = "HD $id"; description = ""; needs = @($needs); standard = $true; size = ($f | Measure-Object size -Sum).Sum; files = $f } }
function X($n) { $b = Get-Bytes $n; $script:web["http://ours/k/" + $n] = $b; [pscustomobject]@{ name = $n; size = $b.Length; sha256 = (Get-Hash $b); key = "k/" + $n } }
function D($id, $names) { $f = @($names | ForEach-Object { X ("patch-Z-octo-" + $_ + ".mpq") }); [pscustomobject]@{ id = $id; name = $id; needs = @(); standard = $true; size = ($f | Measure-Object size -Sum).Sum; files = $f } }
# the addon as a real zip
$z = Join-Path $root "zip\HDSwitch"; New-Item -ItemType Directory $z | Out-Null; Set-Content (Join-Path $z "HDSwitch.toc") "## Version: 2.0.0"
Compress-Archive -Path $z -DestinationPath (Join-Path $root "a.zip"); $zip = [IO.File]::ReadAllBytes((Join-Path $root "a.zip")); $script:web["http://ours/hd/HDSwitch.zip"] = $zip
function New-Man([string]$v = "") {
  [pscustomobject]@{ baseUrl = "http://ours/"; extras = @([pscustomobject]@{ id = "helper"; file = (X "DmorphHelper.dll") })
    packs = @((D "core" @("core")), (D "shared" @("shared-1")), (D "items" @("items-1")), (D "race-orc" @("race-orc")))
    hdswitch = [pscustomobject]@{ release = "test"; credits = "c"; switchFile = "DmorphHelper_HDSwitch.txt"
      addon = [pscustomobject]@{ name = "HDSwitch.zip"; size = $zip.Length; sha256 = (Get-Hash $zip); key = "hd/HDSwitch.zip" }
      aside = @(@("Patch-H.mpq", "patch-Z.mpq") | ForEach-Object { $b = Get-Bytes ("1.2.7 " + $_); [pscustomobject]@{ name = $_; size = $b.Length; sha256 = (Get-Hash $b) } })
      packs = @((P "world" @("B", "H") @() $v), (P "extras" @("R") @("world") $v), (P "figures" @("A", "A2", "Az2", "G", "G2", "Gz2", "T", "T2", "Tz2") @() $v), (P "creatures" @("C", "C2", "Cz2") @() $v), (P "interface" @("I", "I2") @() $v)) } }
}
$man = New-Man
$every = @($man.hdswitch.packs | ForEach-Object { $_.id })

# ---- looking at the folder
function Names { return (@(Get-ChildItem -LiteralPath $data -File | ForEach-Object { $_.Name } | Sort-Object) -join " ") }
function Has([string]$n) { Test-Path -LiteralPath (Join-Path $data $n) }
function On { Test-Path (Join-Path $game "DmorphHelper_HDSwitch.txt") }
function DmOn { (Test-Path (Join-Path $game "DmorphHelper_Archives.txt")) -and (Test-Path (Join-Path $game "DmorphHelper_HD.txt")) }
function DmOff { -not (Test-Path (Join-Path $game "DmorphHelper_Archives.txt")) -and -not (Test-Path (Join-Path $game "DmorphHelper_HD.txt")) }
function DllsIn { foreach ($d in "VanillaHelpers.dll", "DmorphHelper.dll") { if (-not (Test-Path (Join-Path $game $d)) -or @((Dlls) -split "," | Where-Object { $_ -eq $d }).Count -ne 1) { return $false } }; return $true }
function Dlls { return (@(Get-Content (Join-Path $game "dlls.txt") | Where-Object { $_ }) -join ",") }
$octo = "patch-Z-octo-core.mpq patch-Z-octo-items-1.mpq patch-Z-octo-race-orc.mpq patch-Z-octo-shared-1.mpq"
$alone = "patch-hd-A.mpq patch-hd-A2.mpq patch-hd-B.mpq patch-hd-C.mpq patch-hd-C2.mpq patch-hd-G.mpq patch-hd-G2.mpq patch-hd-H.mpq patch-hd-I.mpq patch-hd-I2.mpq patch-hd-R.mpq patch-hd-T.mpq patch-hd-T2.mpq"
$beside = "patch-hd-A2.mpq patch-hd-B.mpq patch-hd-C.mpq patch-hd-C2.mpq patch-hd-G2.mpq patch-hd-H.mpq patch-hd-I.mpq patch-hd-I2.mpq patch-hd-R.mpq patch-hd-T2.mpq patch-Z-zhd-A.mpq patch-Z-zhd-A2.mpq patch-Z-zhd-C2.mpq patch-Z-zhd-G.mpq patch-Z-zhd-G2.mpq patch-Z-zhd-T.mpq patch-Z-zhd-T2.mpq"
function Sorted($s) { return (@($s -split " " | Sort-Object) -join " ") }
# Is every file the one its name says, and can the game run with what is there? "" = yes, else what is wrong.
function Wrong($man) {
  $dm = Test-HdDmorph $game
  foreach ($p in $man.hdswitch.packs) {
    foreach ($f in $p.files) {
      $at = @(@($f.name, $f.withDmorph) | Where-Object { $_ -and (Has $_) })
      if ($at.Count -gt 1) { return "$($f.name) is there under two names" }
      if (-not $at.Count -or -not $f.was) { continue }
      $late = $at[0] -like "patch-Z-*"
      if ($late -and -not $dm -and -not $script:midway) { return "$($at[0]) without DMorph" }
      foreach ($s in @($p.files | Where-Object { -not $_.was -and ($late -or $_.only -ne "dmorph") })) { if (-not (Has $s.name)) { return "$($at[0]) without $($s.name)" } }
    }
  }
  if ((On) -and -not @(Get-ChildItem $data -Filter "patch-*hd-*.mpq").Count) { return "switch file without packs" }
  return ""
}
function Right($man) {   # ... and everything is the list's own version
  foreach ($p in $man.hdswitch.packs) { foreach ($f in $p.files) { foreach ($n in $f.name, $f.withDmorph) { if ($n -and (Has $n) -and (Get-Hash ([IO.File]::ReadAllBytes((Join-Path $data $n)))) -ne $f.sha256) { return $false } } } }
  return $true
}
function New-Game { Get-ChildItem -LiteralPath $game | Where-Object { $_.Name -notin "WoW.exe", "Data" } | Remove-Item -Recurse -Force; Get-ChildItem -LiteralPath $data | Remove-Item -Recurse -Force; $script:got = @(); $script:hashed = @(); $log.Clear(); $script:running = $false; $script:free = 500GB }
function Put([string]$name, [byte[]]$bytes) { [IO.File]::WriteAllBytes((Join-Path $data $name), $bytes) }
function Put-127([string[]]$letters) {   # a player with HD Switch 1.2.7
  foreach ($l in $letters) { Put "patch-$l.mpq" (Get-Bytes "patch-hd-$l.mpq") }
  Put "Patch-H.mpq" (Get-Bytes "1.2.7 Patch-H.mpq"); Put "patch-Z.mpq" (Get-Bytes "1.2.7 patch-Z.mpq")
  [IO.File]::WriteAllText((Join-Path $game "dlls.txt"), "a.dll`r`n`r`nVanillaHelpers.dll`r`nmods/HDToggle.dll`r`n`r`nb.dll`r`n")
  $d = Join-Path $game "Interface\AddOns\HDSwitch"; New-Item -ItemType Directory $d | Out-Null; Set-Content (Join-Path $d "HDSwitch.toc") "## Version: 1.2.7"
}
function Put-Dmorph { [void](Install-Packs $game $man @("race-orc") $false $say) }

try {
if ($Part -ne 2) {
  # ---- HD alone
  $msg = Install-HdPacks $game $man $every $say
  Ok ((Names) -eq (Sorted $alone) -and (Right $man) -and $msg -match "done") "HD alone: every pack, the names without DMorph"
  Ok ((On) -and (DmOff)) "HD alone: its own switch file, DMorph's two stay away"
  Ok ((Dlls) -eq "VanillaHelpers.dll,DmorphHelper.dll" -and (Test-Path (Join-Path $game "VanillaHelpers.dll")) -and (Test-Path (Join-Path $game "DmorphHelper.dll"))) "HD alone: VanillaHelpers and DmorphHelper are in and listed"
  Ok (Test-Path (Join-Path $game "Interface\AddOns\HDSwitch\HDSwitch.toc")) "HD alone: the HDSwitch addon is in"
  Ok (-not (Test-Path (Join-Path $game "DMorph-packs.json"))) "HD alone: nothing in DMorph's own record"
  Ok ([array]::IndexOf($script:got, "patch-hd-A2.mpq") -lt [array]::IndexOf($script:got, "patch-hd-A.mpq") -and [array]::IndexOf($script:got, "DmorphHelper.dll") -lt [array]::IndexOf($script:got, "patch-hd-H.mpq")) "the helper first, and a pack's small files before its big ones"
  Ok (@(Get-HdDue $game $man).Count -eq 0 -and @($every | Where-Object { $i = $_; (Get-HdHave $game @($man.hdswitch.packs | Where-Object { $_.id -eq $i })[0] (Read-HdRecord $game)) -ne "in" }).Count -eq 0) "all shown as in, nothing due"
  $script:got = @(); $script:hashed = @(); [void](Install-HdPacks $game $man $every $say)
  Ok (-not $script:got.Count -and -not $script:hashed.Count) "a second Install downloads and checks nothing"
  # a file is cut off, one is gone
  Set-Content (Join-Path $data "patch-hd-B.mpq") "cut"; Remove-Item (Join-Path $data "patch-hd-I2.mpq")
  Ok ((@(Get-HdDue $game $man | ForEach-Object { $_.id }) -join ",") -eq "world,interface") "a cut-off and a missing file: those two packs are due"
  [void](Install-HdPacks $game $man @("world", "interface") $say)
  Ok (($script:got -join ",") -eq "patch-hd-B.mpq,patch-hd-I2.mpq" -and (Right $man) -and (Names) -eq (Sorted $alone)) "only those two files download"
  # one pack out, and one that another needs
  Remove-HdPacks $game $man @("world", "creatures") $say
  Ok ((Has "patch-hd-B.mpq") -and -not (Has "patch-hd-C.mpq") -and -not (Has "patch-hd-C2.mpq") -and (Said "HD world: stays") -and (On)) "one pack out; the one another pack needs stays, and says so"
  $script:got = @(); [void](Install-HdPacks $game $man @("extras") $say)
  Ok (-not $script:got.Count -and -not (Has "patch-hd-C.mpq")) "an Install of other packs doesn't bring it back"
  Remove-HdPacks $game $man $every $say
  Ok ((Names) -eq "" -and -not (On)) "every pack unticked: no file left, the switch file goes"
  [void](Install-HdPacks $game $man @("extras") $say)
  Ok ((Names) -eq "patch-hd-B.mpq patch-hd-H.mpq patch-hd-R.mpq") "a pack brings what it needs"

  # ---- HD + DMorph
  New-Game; Put-Dmorph
  Ok ((DmOn) -and -not (On)) "DMorph alone: no HD switch file"
  [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Right $man) -and (On) -and (DmOn)) "HD after DMorph: the names and files that go with it, all three switch files"
  $script:got = @(); Put-Dmorph
  Ok (-not $script:got.Count -and (Names) -eq (Sorted "$beside $octo")) "DMorph's Install again: nothing changes"
  # purge: DMorph out, HD stays
  $script:got = @(); $script:hashed = @(); $was = Dlls
  Ok ((DllsIn) -and (@("A", "G", "T") | Where-Object { Has "patch-Z-zhd-$_.mpq" }).Count -eq 3) "both: A, G and T have their name next to DMorph, both DLLs are in and listed"
  Clear-AllPacks $game $say $man
  foreach ($l in "A", "G", "T") { Ok ((Has "patch-hd-$l.mpq") -and -not (Has "patch-Z-zhd-$l.mpq") -and -not (Has "patch-Z-zhd-${l}2.mpq") -and (Has "patch-hd-${l}2.mpq")) "DMorph out: patch-Z-zhd-$l is patch-hd-$l again, patch-Z-zhd-${l}2 is gone" }
  Ok (-not (Has "patch-Z-zhd-C2.mpq") -and -not (Has "patch-Z-octo-core.mpq")) "DMorph out: none of its files are left"
  Ok (-not (Test-Path (Join-Path $game "DmorphHelper_Archives.txt")) -and -not (Test-Path (Join-Path $game "DmorphHelper_HD.txt")) -and (Test-Path (Join-Path $game "DmorphHelper_HDSwitch.txt"))) "DMorph out: its switch files go, DmorphHelper_HDSwitch.txt stays"
  Ok ((DllsIn) -and (Dlls) -eq $was) "DMorph out: both DLLs and their lines in dlls.txt stay ($was)"
  Ok (-not $script:got.Count) "DMorph out: nothing downloads"
  Ok ((Names) -eq (Sorted $alone) -and (Right $man) -and (On) -and (DmOff)) "DMorph out: HD stays, under the names it has alone"
  Ok (@(Get-HdDue $game $man).Count -eq 0) "... and nothing is due"
  # DMorph after HD
  $script:got = @(); Put-Dmorph
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Right $man) -and @($script:got | Where-Object { $_ -match "zhd" }).Count -eq 4 -and -not @($script:got | Where-Object { $_ -match "^patch-hd-" }).Count) "DMorph back: only its four small HD files download, the big ones are renamed"
  Ok ((On) -and (DmOn) -and (DllsIn) -and (Dlls) -eq $was) "DMorph back: all three switch files, both DLLs, each once in dlls.txt"
  # purge without internet: from our record, and without that by the names
  Clear-AllPacks $game $say
  Ok ((Names) -eq (Sorted $alone) -and (On)) "DMorph out without the list: the same"
  Put-Dmorph; Remove-Item (Join-Path $game "HD-packs.json")
  Clear-AllPacks $game $say
  Ok ((Names) -eq (Sorted $alone) -and (Right $man)) "DMorph out without list and record: the same, by the names"
  # HD out, DMorph stays
  New-Game; Put-Dmorph; [void](Install-HdPacks $game $man $every $say)
  Put "patch-hd-B.mpq.00000000.ready.part" (Get-Bytes "x")
  Clear-AllHdPacks $game $man $say
  Ok ((Names) -eq (Sorted $octo) -and -not (On) -and (DmOn) -and -not (Test-Path (Join-Path $game "HD-packs.json"))) "all HD out: DMorph's packs and switches stay, no leftovers"
  # DMorph copied in by hand, and taken out by hand
  [void](Install-HdPacks $game $man $every $say)
  Get-ChildItem $data -Filter "patch-Z-octo-*" | Remove-Item; Sync-PackSwitches $game $null $null
  Ok ((@(Get-HdDue $game $man | ForEach-Object { $_.id }) -join ",") -eq "figures,creatures") "DMorph deleted by hand: the HD packs that had its files are due"
  $script:got = @(); $r = Update-HdPacks $game $man $say
  Ok ((Names) -eq (Sorted $alone) -and -not $script:got.Count -and ($r.done -join ",") -eq "HD figures,HD creatures" -and -not $r.left.Count) "the start-up run puts that right, without a download"
  foreach ($p in $man.packs) { foreach ($f in $p.files) { Put $f.name (Get-Bytes $f.name) } }; Sync-PackSwitches $game $man $null
  $r = Update-HdPacks $game $man $say
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Right $man)) "DMorph copied in by hand: the start-up run adds the files and names"
  # a DMorph that stopped halfway is off: HD keeps working as if it weren't there
  New-Game; [void](Install-HdPacks $game $man $every $say)
  Put "patch-Z-octo-core.mpq" (Get-Bytes "patch-Z-octo-core.mpq")
  [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted "$alone patch-Z-octo-core.mpq") -and (DmOff) -and (On)) "half a DMorph install (switched off): HD keeps the names it has alone"
  # the extra files can't download: DMorph is in, HD stays as it was, later it works
  New-Game; [void](Install-HdPacks $game $man $every $say)
  $f = @($man.hdswitch.packs[2].files | Where-Object { $_.only })[0]; $b = $script:web["http://ours/" + $f.key]
  $realGet = ${function:Get-PackFile}
  function Get-PackFile([string]$url, [string]$dest, [long]$size, [string]$sha, $say, [string]$label) { if ($url -match "zhd") { throw "no internet" }; & $realGet $url $dest $size $sha $say $label }
  Put-Dmorph
  Ok ((Names) -eq (Sorted "$alone $octo") -and (Said "HD packs: not finished - no internet") -and (Wrong $man) -eq "") "DMorph after HD with the internet gone: DMorph is in, HD as it was"
  Set-Item function:script:Get-PackFile $realGet; Set-Item function:Get-PackFile $realGet
  [void](Update-HdPacks $game $man $say)
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Right $man)) "... and the next start-up run finishes it"

  # ---- from HD Switch 1.2.7
  New-Game; Put-127 @("A", "B", "C", "G", "I")
  Ok ((Get-HdHave $game $man.hdswitch.packs[0] @{}) -eq "was" -and -not @(Get-HdToGet $game @($man.hdswitch.packs[0]) @{} | Where-Object { $_.was }).Count) "1.2.7: shown as such, its big files not counted as downloads"
  [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted $alone) -and (Right $man) -and -not @($script:got | Where-Object { $_ -match "^patch-[A-Z]\.mpq$" }).Count) "1.2.7: the big files are renamed, none downloads"
  $keep = Join-Path $game "HD-backups"
  Ok ((Test-Path (Join-Path $keep "Patch-H.mpq")) -and (Test-Path (Join-Path $keep "patch-Z.mpq"))) "1.2.7: its own small packs are in HD-backups"
  Ok ([IO.File]::ReadAllText((Join-Path $game "dlls.txt")) -eq "a.dll`r`n`r`nVanillaHelpers.dll`r`nDmorphHelper.dll`r`n`r`nb.dll`r`n" -and @(Get-ChildItem $keep -Filter "dlls.txt.*").Count -eq 1) "1.2.7: HDToggle's line is out, the rest and the blank lines stay, the old list is kept"
  Ok (@(Get-ChildItem (Join-Path $game "DLL-backups\AddOns") -Filter "HDSwitch.*").Count -eq 1 -and (Get-Content (Join-Path $game "Interface\AddOns\HDSwitch\HDSwitch.toc")) -match "2.0.0") "1.2.7: its addon is replaced, the old one kept"
  foreach ($c in @(@("HDToggle.dll", ""), @("x.dll`nmods\HDToggle.dll", "x.dll`n"), @("x.dll`r`n  .\mods/hdtoggle.DLL  `r`ny.dll", "x.dll`r`ny.dll"), @("# HDToggle.dll`r`nHDToggle.dll.bak`r`n", "# HDToggle.dll`r`nHDToggle.dll.bak`r`n"))) {
    [IO.File]::WriteAllText((Join-Path $game "dlls.txt"), $c[0]); Remove-HdToggle $game $say
    Ok ([IO.File]::ReadAllText((Join-Path $game "dlls.txt")) -ceq $c[1]) ("dlls.txt: " + ($c[0] -replace "\s+", " "))
  }
  New-Game; Put-Dmorph; Put-127 @("A", "B", "G"); $script:got = @(); [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Right $man) -and (@($script:got | Where-Object { $_ -match "^patch-hd-[A-Z]\.mpq$" -and $_ -notmatch "[HR]\.mpq$" }) -join ",") -eq "patch-hd-T.mpq,patch-hd-C.mpq,patch-hd-I.mpq") "1.2.7 next to DMorph: straight to the names that go with it, only what is missing downloads"
  # another file under such a name: the same size, another size, and OctoWoW's own small one
  New-Game; $same = Get-Bytes "patch-hd-B.mpq"; $same[0] = 33; Put "patch-B.mpq" $same
  $big = New-Object byte[] (2MB); Put "patch-G.mpq" $big; Put "Patch-c.mpq" (Get-Bytes "login screens"); Put "patch-W.mpq" (Get-Bytes "lava")
  [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted "$alone patch-B.mpq patch-G.mpq Patch-c.mpq patch-W.mpq") -and (Right $man) -and [IO.File]::ReadAllBytes((Join-Path $data "patch-B.mpq"))[0] -eq 33) "other files with such names are left alone, ours download"
  Ok ((Said "\[bad\] patch-G.mpq .* take it out") -and (Said "\[dim\] Patch-c.mpq: a small file") -and -not (Said "patch-W")) "a big one is named as covering ours, OctoWoW's own small one is not"
  # one pack left unticked, then ticked; the same file there twice
  New-Game; Put-127 @("B", "C"); [void](Install-HdPacks $game $man @("world") $say)
  Ok ((Has "patch-C.mpq") -and (Said "patch-C.mpq from before is still in Data") -and -not (Has "patch-hd-C.mpq")) "a 1.2.7 pack that isn't ticked stays, and is named"
  Put "patch-B.mpq" (Get-Bytes "patch-hd-B.mpq"); $script:got = @(); [void](Install-HdPacks $game $man @("world", "creatures") $say)
  Ok (-not (Has "patch-B.mpq") -and -not (Has "patch-C.mpq") -and (Right $man) -and ($script:got -join ",") -eq "patch-hd-C2.mpq") "ticked later: taken over; the very same file twice: one goes"

  # ---- copied in by hand
  New-Game; foreach ($p in $man.hdswitch.packs) { foreach ($f in $p.files) { if (-not $f.only) { Put $f.name (Get-Bytes $f.name) } } }
  Ok ((Get-HdHave $game $man.hdswitch.packs[2] @{}) -eq "check" -and -not @(Get-HdToGet $game $man.hdswitch.packs @{}).Count) "copied in by hand: nothing to download"
  $r = Update-HdPacks $game $man $say
  Ok (-not $script:hashed.Count -and -not $r.done.Count -and -not (Test-Path (Join-Path $game "HD-packs.json"))) "the start-up run doesn't follow packs nobody installed here"
  [void](Install-HdPacks $game $man $every $say)
  Ok ($script:hashed.Count -eq 13 -and -not @($script:got | Where-Object { $_ -match "patch" }).Count -and (Said "Checking 13 HD file") -and (On)) "Install looks into each file once and downloads none"
  $script:hashed = @(); [void](Install-HdPacks $game $man $every $say)
  Ok (-not $script:hashed.Count) "... only once"
  New-Game; foreach ($p in $man.packs) { foreach ($f in $p.files) { Put $f.name (Get-Bytes $f.name) } }; foreach ($p in $man.hdswitch.packs) { foreach ($f in $p.files) { Put $(if ($f.withDmorph) { $f.withDmorph } else { $f.name }) (Get-Bytes $f.name) } }
  [void](Install-HdPacks $game $man $every $say)
  Ok ((Names) -eq (Sorted "$beside $octo") -and -not @($script:got | Where-Object { $_ -match "patch" }).Count -and (DmOn)) "the maker's own PC (both by hand): nothing downloads, nothing moves"
  New-Game; Put "patch-hd-B.mpq" $same; Put "patch-hd-H.mpq" (Get-Bytes "old"); [void](Install-HdPacks $game $man @("world") $say)
  Ok ((Right $man) -and (Said "patch-hd-B.mpq is another version") -and ($script:got -contains "patch-hd-B.mpq")) "copied in by hand but another version: replaced"

  # ---- a newer list
  New-Game; Put-Dmorph; [void](Install-HdPacks $game $man $every $say); $script:got = @()
  $new = New-Man; $new.hdswitch.packs[2].files[2] = F "Az2" "-new"
  Ok ((@(Get-HdDue $game $new | ForEach-Object { $_.id }) -join ",") -eq "figures" -and @(Get-HdDue $game $new)[0].size -eq $new.hdswitch.packs[2].files[2].size) "one changed file: that pack is due, with the size of that file"
  $script:running = $true; $r = Update-HdPacks $game $new $say
  Ok (-not $script:got.Count -and ($r.left -join ",") -eq "HD figures") "the start-up run with the game open: named, not touched"
  $script:running = $false; $r = Update-HdPacks $game $new $say
  Ok (($script:got -join ",") -eq "patch-Z-zhd-A2.mpq" -and ($r.done -join ",") -eq "HD figures" -and (Right $new)) "with the game closed: only that file comes in, by itself"
  $less = New-Man; $less.hdswitch.packs[0] = P "world" @("B") @(); $less.hdswitch.packs[2].files[2] = F "Az2" "-new"; [void](Install-HdPacks $game $less @("world") $say)
  Ok (-not (Has "patch-hd-H.mpq") -and (Has "patch-hd-B.mpq")) "a file the list no longer names goes"
  # the HDToggle line put back by an old installer, a newer addon
  [IO.File]::WriteAllText((Join-Path $game "dlls.txt"), "VanillaHelpers.dll`r`nDmorphHelper.dll`r`nHDToggle.dll`r`n"); [void](Update-HdPacks $game $less $say)
  Ok ((Dlls) -eq "VanillaHelpers.dll,DmorphHelper.dll") "the start-up run keeps HDToggle out"

  # ---- when it must not do anything
  New-Game; $script:running = $true; $why = ""; try { [void](Install-HdPacks $game $man $every $say) } catch { $why = $_.Exception.Message }
  $w2 = ""; try { Clear-AllHdPacks $game $man $say } catch { $w2 = $_.Exception.Message }; $w3 = ""; try { Remove-HdPacks $game $man $every $say } catch { $w3 = $_.Exception.Message }
  Ok ("$why|$w2|$w3" -eq "Close the game first.|Close the game first.|Close the game first." -and (Names) -eq "" -and -not $script:got.Count) "the game is open: nothing in, nothing out"
  $script:running = $false; $script:free = 1GB; $why = ""; try { [void](Install-HdPacks $game $man $every $say) } catch { $why = $_.Exception.Message }
  Ok ($why -match "^Not enough room" -and (Names) -eq "" -and -not $script:got.Count -and -not (Test-Path (Join-Path $game "dlls.txt"))) "disk full: said before anything changes"
  $script:free = 500GB; [void](Install-HdPacks $game $man $every $say); $script:free = 0; [void](Install-HdPacks $game $man $every $say)
  Ok (Said "HD interface: in") "disk full with nothing to download: no complaint"
  New-Game; Set-Content (Join-Path $game "DMorph-hold.txt") @("A test build.", $man.extras[0].file.sha256)
  $why = ""; try { [void](Install-HdPacks $game $man $every $say) } catch { $why = $_.Exception.Message }
  Ok ($why -match "test build" -and (Names) -eq "" -and -not $script:got.Count) "a test build in the folder: no HD install"
  Put "patch-hd-B.mpq" (Get-Bytes "x"); [IO.File]::WriteAllText((Join-Path $game "HD-packs.json"), '{"patch-hd-B.mpq":{"sha256":"0","size":6,"pack":"world"}}')
  $r = Update-HdPacks $game $man $say
  Ok (-not $script:got.Count -and -not ($r.done.Count + $r.left.Count)) "... and no update"
  New-Game; $none = New-Man; $none.PSObject.Properties.Remove("hdswitch")
  $why = ""; try { [void](Install-HdPacks $game $none $every $say) } catch { $why = $_.Exception.Message }
  [void](Install-Packs $game $none @("race-orc") $false $say)
  Ok ($why -eq "HD packs aren't out yet." -and (Names) -eq (Sorted $octo) -and -not (On) -and -not (Update-HdPacks $game $none $say).done.Count) "a list without HD packs: says so, DMorph's packs work as before"
  Clear-AllPacks $game $say $none
  Ok ((Names) -eq "") "... and go as before"

  # ---- the older HD idea (3.2.0): those files still get their own names back
  New-Game; foreach ($l in "A", "G", "U") { Put "patch-Z-zhd-$l.mpq" (Get-Bytes "old $l") }; Put "patch-Z-zzhd.mpq" (Get-Bytes "t"); Put "patch-Z-octo-core.mpq" (Get-Bytes "c")
  Clear-AllPacks $game $say $man
  Ok ((Names) -eq "patch-A.mpq patch-G.mpq patch-U.mpq") "HD patches renamed by 3.2.0: patch-A, G and U again"
  New-Game; Put-Dmorph; [void](Install-HdPacks $game $man $every $say); Put "patch-Z-zhd-U.mpq" (Get-Bytes "old U"); Clear-AllPacks $game $say $man
  Ok ((Names) -eq (Sorted "$alone patch-U.mpq")) "both kinds in one folder: each gets its own name"

  # ---- as big as the real ones, one file above 2 GB and 12 GB in all: every sum (sparse files, they take no room)
  # (PowerShell 5.1: [Math]::Max(0, 3GB) throws "too large for an Int32", and the small files above can't show that)
  $big = New-Man; $gb = @{ "patch-hd-B.mpq" = 3.1; "patch-hd-A.mpq" = 2.6; "patch-hd-C.mpq" = 2.2; "patch-hd-G.mpq" = 1.9; "patch-hd-T.mpq" = 1.2 }; $shaOf = @{}
  foreach ($p in $big.hdswitch.packs) {
    foreach ($f in $p.files) { $f.size = [long]($(if ($gb[$f.name]) { $gb[$f.name] } else { 0.1 }) * 1GB); foreach ($n in $f.name, $f.was, $f.withDmorph) { if ($n) { $shaOf[$n] = $f.sha256 } } }
    $p.size = [long]($p.files | Where-Object { -not $_.only } | Measure-Object size -Sum).Sum
  }
  $big = $big | ConvertTo-Json -Depth 9 | ConvertFrom-Json   # (numbers as they come out of packs.json: some int, some long)
  $total = [long]($big.hdswitch.packs | Measure-Object size -Sum).Sum; $said = "{0:0.0}" -f ($total / 1GB)
  function Put-Big([string]$path, [long]$size) { [IO.File]::WriteAllBytes($path, [byte[]]@()); fsutil sparse setflag $path | Out-Null; $s = [IO.File]::Open($path, "Open", "Write"); $s.SetLength($size); $s.Close() }
  $realGet = ${function:Get-PackFile}; $realHash = ${function:Get-HdSha}; $realWork = ${function:Set-HdWork}
  function Get-PackFile([string]$url, [string]$dest, [long]$size, [string]$sha, $say, [string]$label) { if ($url -like "*.mpq" -and $url -like "*hd*") { Put-Big $dest $size; $script:got += ($url -split "/")[-1] } else { & $realGet $url $dest $size $sha $say $label } }
  function Get-HdSha([string]$p, [bool]$count) { $script:hashed += (Split-Path $p -Leaf); return $shaOf[(Split-Path $p -Leaf)] }
  function Set-HdWork([string]$text, [long]$done, [long]$of) { $script:work += [pscustomobject]@{ text = $text; done = $done; of = $of }; & $realWork $text $done $of }
  function Steps($re) { $w = @($script:work | Where-Object { $_.text -match $re }); return ($w.Count -and -not @($w | Where-Object { $_.done -gt $_.of -or $_.done -lt 0 }).Count -and (@($w | ForEach-Object { $_.done }) -join ",") -eq (@($w | ForEach-Object { $_.done } | Sort-Object) -join ",")) }
  New-Game; $script:work = @(); $why = ""
  try { $msg = Install-HdPacks $game $big $every $say } catch { $why = $_.Exception.Message }
  Ok ($total -gt 11GB -and -not $why -and (Names) -eq (Sorted $alone) -and (Said ([regex]::Escape(("{0:0.00} GB to download" -f ($total / 1GB)))))) "$said GB from nothing: in, and the log says how much $why"
  Ok ((Steps "^Downloading") -and @($script:work | Where-Object { $_.text -match "^Downloading" -and $_.of -ne $total }).Count -eq 0) "$said GB: the bar goes up from file to file and ends at the whole"
  Ok (-not @(Get-HdDue $game $big).Count -and (Read-HdRecord $game)["patch-hd-B.mpq"].size -eq [long](3.1GB)) "$said GB: nothing due, the sizes are in the record"
  $f = $big.hdswitch.packs[0].files[0]; $f.sha256 = ("AB" * 32); $f.size = [long](3.3GB); $shaOf[$f.name] = ("AB" * 32)
  $due = @(Get-HdDue $game $big); Ok ($due.Count -eq 1 -and $due[0].size -eq [long](3.3GB)) "one file of 3.3 GB changed: that much is due"
  $script:got = @(); $r = Update-HdPacks $game $big $say; Ok (($script:got -join ",") -eq "patch-hd-B.mpq" -and ($r.done -join ",") -eq "HD world") "... and the start-up run puts it in"
  $total = [long]0; foreach ($p in $big.hdswitch.packs) { foreach ($x in Get-HdFiles $p $false) { $total += $x.size } }
  foreach ($x in @(@(3, $true), @((($total / 1GB) + 0.5), $true), @((($total / 1GB) + 1.5), $false))) {
    New-Game; $script:free = [long]($x[0] * 1GB); $why = ""; try { [void](Install-HdPacks $game $big $every $say) } catch { $why = $_.Exception.Message }
    Ok ([bool]$why -eq $x[1] -and (-not $why -or ($why -eq ("Not enough room: {0:0.0} GB needed, {1:0.0} GB free on that drive." -f ($total / 1GB + 1), $x[0]) -and -not (Names)))) ("{0:0.0} GB free: {1}" -f $x[0], $(if ($why) { $why } else { "goes in" }))
  }
  $script:free = 500GB; New-Game; $script:work = @(); $script:got = @()
  foreach ($p in $big.hdswitch.packs) { foreach ($x in $p.files) { if ($x.was) { Put-Big (Join-Path $data $x.was) $x.size; if ($x.name -eq $f.name) { $shaOf[$x.was] = ("AB" * 32) } } } }
  [void](Install-HdPacks $game $big $every $say)
  Ok ((Names) -eq (Sorted $alone) -and -not @($script:got | Where-Object { $_ -match "^patch-hd-[ABCGIT]\.mpq" }).Count -and (Steps "^Checking") -and (Steps "^Downloading")) "the big ones there from HD Switch 1.2.7: looked into, renamed, only the small ones download"
  $script:work = @(); Put-Dmorph; [void](Sync-HdNames $game $big $say $true)
  Ok ((Names) -eq (Sorted "$beside $octo") -and (Steps "^Downloading")) "DMorph on top: the other names, its small files too"
  Clear-AllPacks $game $say $big; Ok ((Names) -eq (Sorted $alone)) "DMorph out again"
  Clear-AllHdPacks $game $big $say; Ok (-not (Names)) "all out"
  foreach ($n in "Get-PackFile", "Get-HdSha", "Set-HdWork") { Set-Item "function:$n" $(switch ($n) { "Get-PackFile" { $realGet } "Get-HdSha" { $realHash } default { $realWork } }) }
}
if ($Part -ne 1) {
  # ---- stopped at every single step (download, rename, delete, note), then run again
  $small = New-Man; $small.hdswitch.packs = @($small.hdswitch.packs | Where-Object { $_.id -in "world", "figures" }); $ids = @("world", "figures")
  $next = New-Man "-v2"; $next.hdswitch.packs = @($next.hdswitch.packs | Where-Object { $_.id -in $ids })
  foreach ($m in $small, $next) { $m.hdswitch.packs[1].files = @($m.hdswitch.packs[1].files | Where-Object { $_.name -notmatch "T2?\.mpq$" }) }   # (A and G are enough here)
  $s1 = "patch-hd-A.mpq patch-hd-A2.mpq patch-hd-B.mpq patch-hd-G.mpq patch-hd-G2.mpq patch-hd-H.mpq"
  $s2 = "patch-hd-A2.mpq patch-hd-B.mpq patch-hd-G2.mpq patch-hd-H.mpq patch-Z-zhd-A.mpq patch-Z-zhd-A2.mpq patch-Z-zhd-G.mpq patch-Z-zhd-G2.mpq"
  $in = { param($m) [void](Install-HdPacks $game $m $ids $say) }
  $cases = @(
    @{ t = "a first install, HD alone"; before = { New-Game }; run = { & $in $small }; list = $small; end = $s1 },
    @{ t = "a first install next to DMorph"; before = { New-Game; Put-Dmorph }; run = { & $in $small }; list = $small; end = "$s2 $octo" },
    @{ t = "an update of every file, HD alone"; before = { New-Game; & $in $small }; run = { & $in $next }; list = $next; end = $s1 },
    @{ t = "an update of every file next to DMorph"; before = { New-Game; Put-Dmorph; & $in $small }; run = { & $in $next }; list = $next; end = "$s2 $octo" },
    @{ t = "the move from HD Switch 1.2.7"; before = { New-Game; Put-127 @("A", "B", "G") }; run = { & $in $small }; list = $small; end = $s1 },
    @{ t = "DMorph coming after HD"; before = { New-Game; & $in $small; foreach ($p in $man.packs) { foreach ($f in $p.files) { Put $f.name (Get-Bytes $f.name) } }; Sync-PackSwitches $game $man $null }; run = { Sync-HdNames $game $small $say $true }; list = $small; end = "$s2 $octo" },
    @{ t = "DMorph going, HD staying"; before = { New-Game; Put-Dmorph; & $in $small }; run = { if (Has "patch-Z-octo-core.mpq") { Clear-AllPacks $game $say $small } else { Sync-HdNames $game $small $say $true } }; list = $small; end = $s1 },
    @{ t = "all HD packs out"; before = { New-Game; & $in $small }; run = { Clear-AllHdPacks $game $small $say }; list = $small; end = "" }
  )
  $base = Join-Path $root "base"
  foreach ($c in $cases) {
    $script:stopAt = 0; & $c.before
    if (Test-Path $base) { Remove-Item $base -Recurse -Force }; Copy-Item -LiteralPath $game $base -Recurse
    $steps = 0; $bad = @(); $again = 0
    for ($n = 1; $n -lt 200; $n++) {
      New-Game; Copy-Item -Path (Join-Path $base "*") $game -Recurse -Force
      $script:step = 0; $script:stopAt = $n; $threw = $false; $script:got = @()
      try { & $c.run } catch { $threw = $true; if ($_.Exception.Message -notmatch "stopped here") { $bad += "step ${n}: $($_.Exception.Message) @ $($_.InvocationInfo.ScriptLineNumber)" } }
      $script:stopAt = 0
      if (-not $threw) { break }
      $steps++
      # (while DMorph goes, its tables stay until the big files have their other name: that one moment is fine)
      $script:midway = $c.t -match "^DMorph going"
      $w = Wrong $c.list; if ($w) { $bad += "stopped at step ${n}: $w" }
      $script:midway = $false
      try { & $c.run } catch { $bad += "second run after step ${n}: $($_.Exception.Message) @ $($_.InvocationInfo.ScriptLineNumber)" }
      $w = Wrong $c.list; if ($w) { $bad += "second run after step ${n}: $w" }
      if ((Names) -ne (Sorted $c.end)) { $bad += "second run after step ${n}: " + (Names) }
      if (-not (Right $c.list)) { $bad += "second run after step ${n}: an old file" }
      if ((On) -ne [bool]$c.end) { $bad += "second run after step ${n}: switch file" }
      if ($c.end -and @(Get-HdDue $game $c.list).Count) { $bad += "second run after step ${n}: still due" }
      if (@($script:got | Where-Object { $_ -like "patch-*" } | Group-Object | Where-Object { $_.Count -gt 1 }).Count) { $again++ }
    }
    Ok ($steps -gt 5 -and -not $bad.Count -and -not $again) ("{0}: stopped at each of {1} steps, the game can run, a second run finishes it, nothing downloads twice" -f $c.t, $steps)
    $bad | Select-Object -First 6 | ForEach-Object { Write-Host "        $_" }; if ($again) { Write-Host "        downloaded twice: $again times" }
  }
}
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
if ($fails) { Write-Host "$fails failed"; exit 1 } else { Write-Host "all ok" }
