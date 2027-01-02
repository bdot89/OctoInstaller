# OctoInstaller.ps1's DMorph packs (3.5.2): the HD skin is on only while core, shared and items are all in.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\packs.ps1
$ErrorActionPreference = "Stop"
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octopacks-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; $data = Join-Path $game "Data"
New-Item -ItemType Directory -Path $data | Out-Null
Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$ErrorActionPreference = "Stop"
$fails = 0
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++ } }
# no downloads, no other parts of the install: only the packs
function Test-GameRunning($g) { $false }
function Install-VanillaFixes { }
function Install-PackAddon { }
function Sync-HdPatches { }
function Restore-HdPatches { }
function Find-OldDmorphPatches { @() }
function Get-Bytes($n) { [Text.Encoding]::ASCII.GetBytes("pack " + $n) }
$sha = [Security.Cryptography.SHA256]::Create()
function F($n) { $b = Get-Bytes $n; [pscustomobject]@{ name = $n; size = $b.Length; sha256 = ([BitConverter]::ToString($sha.ComputeHash($b)) -replace "-", ""); key = "k/" + $n } }
function P($id, $names, $needs) { $f = @($names | ForEach-Object { F ("patch-Z-octo-" + $_ + ".mpq") }); [pscustomobject]@{ id = $id; name = $id; needs = @($needs); standard = $true; size = ($f | Measure-Object size -Sum).Sum; files = $f } }
$man = [pscustomobject]@{ baseUrl = "http://none/"; extras = @([pscustomobject]@{ id = "helper"; file = (F "DmorphHelper.dll") })
  packs = @((P "core" @("core", "zskin") @()), (P "shared" @("shared-1") @()), (P "race-orc" @("race-orc") @()), (P "items" @("items-1", "items-2") @()), (P "armour-1" @("armour-1") @("items"))) }
$script:stopAt = ""; $script:order = @()
function Get-PackFile([string]$url, [string]$dest, [long]$size, [string]$sha, $say, [string]$label) {
  $n = ($url -split "/")[-1]
  if ($n -eq $script:stopAt) { throw "the internet broke off" }
  $script:order += $n; [IO.File]::WriteAllBytes($dest, (Get-Bytes $n))
}
$say = { param($m, $c) }
$sw = Join-Path $game "DmorphHelper_Archives.txt"; $hd = Join-Path $game "DmorphHelper_HD.txt"
function On { (Test-Path $sw) -and (Test-Path $hd) }
function Off { -not (Test-Path $sw) -and -not (Test-Path $hd) }
function In($n) { Test-Path (Join-Path $data ("patch-Z-octo-" + $n + ".mpq")) }
try {
  $script:stopAt = "patch-Z-octo-items-2.mpq"; $threw = $false
  try { [void](Install-Packs $game $man @("race-orc") $false $say) } catch { $threw = $true }
  Ok ($threw -and (In "items-1") -and -not (In "items-2") -and -not (In "race-orc") -and (Off)) "a download that stops before items is in: HD and packs off"
  $script:stopAt = ""
  [void](Install-Packs $game $man @("race-orc") $false $say)
  Ok ((In "items-2") -and (In "race-orc") -and (In "zskin") -and -not (In "armour-1") -and (On)) "one race brings the game's own HD clothes, HD on"
  Ok ([array]::IndexOf($script:order, "patch-Z-octo-items-2.mpq") -lt [array]::IndexOf($script:order, "patch-Z-octo-race-orc.mpq")) "items comes before the races"
  Remove-Packs $game $man @("race-orc", "items") $say
  Ok (-not (In "race-orc") -and (In "items-1") -and (In "items-2") -and (On)) "taking packs out leaves items in"
  Ok ((Get-PackDue $game $man).Count -eq 0) "nothing due"
  # the line under the list and Install count only what is missing (29 Dec 2026)
  $need = { @(Get-PackMissing $game (Resolve-Packs $man @()) (Read-PackState $game) | ForEach-Object { $_.name }) -join "," }
  Ok ((& $need) -eq "") "all in: nothing to download"
  $one = Join-Path $data "patch-Z-octo-items-2.mpq"; $was = [IO.File]::ReadAllBytes($one)
  Set-Content $one "cut off"
  Ok ((& $need) -eq "patch-Z-octo-items-2.mpq") "a cut-off file: only that one to download"
  Remove-Item $one
  Ok ((& $need) -eq "patch-Z-octo-items-2.mpq") "a missing file: only that one to download"
  [IO.File]::WriteAllBytes($one, $was)
  Remove-Item (Join-Path $data "patch-Z-octo-zskin.mpq")
  Sync-PackSwitches $game $man $null
  Ok ((On) -and ((Get-PackDue $game $man) | ForEach-Object { $_.id }) -eq "core") "a new file in core is an update, HD stays on meanwhile"
  Get-ChildItem $data -Filter "patch-Z-octo-items*" | Remove-Item
  $due = @((Get-PackDue $game $man) | ForEach-Object { $_.id })
  Ok ($due -contains "items") "items missing beside other packs is due (the start-up run fetches it)"
  Sync-PackSwitches $game $null $null
  Ok (Off) "an old install without items: switched off, without internet too"
  [void](Install-Packs $game $man $due $false $say)
  Ok ((On) -and (In "items-2")) "and on again once it is whole"
  # a test build of DMorph in the folder (2 Jan 2027): nothing goes in until the list names another helper
  $hold = Join-Path $game "DMorph-hold.txt"
  Set-Content -LiteralPath $hold -Value @("A test build.", (F "DmorphHelper.dll").sha256)
  $script:order = @(); $threw = ""
  try { [void](Install-Packs $game $man @("armour-1") $false $say) } catch { $threw = $_.Exception.Message }
  Ok ($threw -match "test build" -and -not $script:order.Count -and -not (In "armour-1") -and (Test-Path $hold)) "a test build is left alone"
  $newer = [pscustomobject]@{ baseUrl = $man.baseUrl; packs = $man.packs; extras = @([pscustomobject]@{ id = "helper"; file = (F "NewHelper.dll") }) }
  Ok (-not (Test-PackHold $game $newer) -and -not (Test-Path $hold)) "a newer helper in the list ends the hold"
  Ok (-not (Test-PackHold $game $man)) "no file: no hold"
  # dlls.txt: both DLLs, whatever it held (22 Dec 2026: DmorphHelper alone = no paint guard)
  $dl = Join-Path $game "dlls.txt"
  Ok ((@(Get-Content $dl) -join ",") -eq "VanillaHelpers.dll,DmorphHelper.dll" -and (Test-Path (Join-Path $game "VanillaHelpers.dll"))) "no dlls.txt: made with VanillaHelpers and DmorphHelper"
  foreach ($c in @(@("DmorphHelper.dll", "VanillaHelpers.dll,DmorphHelper.dll"), @("a.dll,DmorphHelper.dll,b.dll", "a.dll,VanillaHelpers.dll,DmorphHelper.dll,b.dll"), @("a.dll,VanillaHelpers.dll,b.dll", "a.dll,VanillaHelpers.dll,DmorphHelper.dll,b.dll"), @("a.dll", "a.dll,VanillaHelpers.dll,DmorphHelper.dll"))) {
    Set-Content $dl ($c[0] -split ","); Install-PackHelper $game $man "x" $say
    Ok ((@(Get-Content $dl) -join ",") -eq $c[1]) ("dlls.txt " + $c[0])
  }
  $t = (Get-Item $dl).LastWriteTimeUtc; Start-Sleep -Milliseconds 50; Install-PackHelper $game $man "x" $say
  Ok ((Get-Item $dl).LastWriteTimeUtc -eq $t) "a right dlls.txt is left alone"
  Clear-AllPacks $game $say
  Ok ((Off) -and -not (In "core")) "remove all turns the HD skin off too"
  Ok ((Get-PackDue $game $man).Count -eq 0) "no packs: nothing due"
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
if ($fails) { Write-Host "$fails failed"; exit 1 } else { Write-Host "all ok" }
