# OctoInstaller.ps1's DMorph packs tab puts the DmorphOcto addon in too (3.5.4).
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\addon.ps1 [-Real]     (-Real: the real download from GitHub)
param([switch]$Real)
$ErrorActionPreference = "Stop"
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octoaddon-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; New-Item -ItemType Directory -Path (Join-Path $game "Data") | Out-Null
Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$ErrorActionPreference = "Stop"
$fails = 0; $log = New-Object Collections.ArrayList
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++; $log | ForEach-Object { Write-Host "        $_" } }; $log.Clear() }
$say = { param($m, $c) [void]$log.Add("[$c] $m") }
$dst = Join-Path $game "Interface\AddOns\DmorphOcto"; $toc = Join-Path $dst "DmorphOcto.toc"; $bak = Join-Path $game "DLL-backups\AddOns"
$list = Join-Path $game "OctoInstaller-addons.json"
function Go { return @(Install-DmorphAddon $game $say)[-1] }
function Ver { return (Get-TocVersion $toc) }
function Fresh { Remove-Item $dst, $list, $bak -Recurse -Force -ErrorAction SilentlyContinue }
function Put($v) { New-Item -ItemType Directory $dst -Force | Out-Null; Set-Content $toc "## Version: $v" }
try {
  if ($Real) {
    Ok ((Go) -eq "in" -and (Ver) -match '^\d+\.\d+' -and (Test-Path "$dst\helper\DmorphHelper.dll")) ("real download: DmorphOcto " + (Ver))
    $t = (Get-Item $toc).CreationTimeUtc
    Ok ((Go) -eq "in" -and (Get-Item $toc).CreationTimeUtc -eq $t) "again: nothing downloaded"
    function Get-Latest { throw "limit" }; Fresh
    Ok ((Go) -eq "in" -and (Ver) -match '^\d') ("GitHub's hourly limit used up: still goes in, " + (Ver))
  } else {
    $script:sha = "a" * 40; $script:v = "4.7.1"; $script:api = $true; $script:net = $true; $script:n = 0
    function Get-Latest { if (-not $script:api) { throw "limit" }; return @{ Sha = $script:sha; Date = "2026-12-23"; Message = "m"; Branch = "main" } }
    function Save-Url([string]$url, [string]$path) {
      if (-not $script:net) { throw "no internet" }
      $script:n++; $w = Join-Path $root ("w" + $script:n + "\DmorphOcto-main"); New-Item -ItemType Directory $w -Force | Out-Null
      Set-Content (Join-Path $w "DmorphOcto.toc") ("## Version: " + $script:v)
      Add-Type -AssemblyName System.IO.Compression.FileSystem; [IO.Compression.ZipFile]::CreateFromDirectory((Split-Path $w), $path)
    }
    Ok ((Go) -eq "in" -and (Ver) -eq "4.7.1" -and (Read-AddonList $game).Count -eq 1) "missing: put in and followed for updates"
    Ok ((Go) -eq "in" -and $script:n -eq 1) "newest already: nothing downloaded"
    $script:sha = "b" * 40; $script:v = "4.8.0"
    Ok ((Go) -eq "in" -and (Ver) -eq "4.8.0" -and @(Get-ChildItem $bak).Count -eq 1 -and (Read-AddonList $game).Count -eq 1) "older: updated, old copy in the backups, once in the list"
    Remove-Item $dst -Recurse -Force
    Ok ((Go) -eq "in" -and (Ver) -eq "4.8.0") "deleted by hand but still in the list: back in"
    Fresh; Put "4.0.0"
    Ok ((Go) -eq "in" -and (Ver) -eq "4.8.0" -and @(Get-ChildItem $bak).Count -eq 1) "copied in by hand: updated, old copy kept"
    Fresh; Put "4.0.0"; New-Item -ItemType Directory "$dst\.git" | Out-Null; $n0 = $script:n
    Ok ((Go) -eq "launcher" -and (Ver) -eq "4.0.0" -and $script:n -eq $n0) "OctoLauncher's own copy: left alone"
    Fresh; Put "4.0.0"; $script:net = $false
    Ok ((Go) -eq "old" -and (Ver) -eq "4.0.0") "no internet, old one there: it stays"
    Fresh
    Ok ((Go) -eq "no" -and -not (Test-Path $toc)) "no internet, none there: says it is missing"
    $script:net = $true; $script:api = $false
    Ok ((Go) -eq "in" -and (Ver) -eq "4.8.0") "GitHub's check limit used up, none there: still goes in"
    $script:api = $true
    # the whole Install: the addon only when asked for, and the last line tells the truth
    function Test-GameRunning($g) { $false }
    function Install-VanillaFixes { }; function Install-PackAddon { }; function Install-PackHelper { }; function Sync-HdPatches { }; function Find-OldDmorphPatches { @() }
    $man = [pscustomobject]@{ baseUrl = ""; extras = @(); packs = @() }
    Fresh; $m = Install-Packs $game $man @() $false $say
    Ok (-not (Test-Path $toc) -and $m -like "DMorph packs: done*") "the start-up check doesn't add it by itself"
    $m = Install-Packs $game $man @() $false $say $true
    Ok ((Ver) -eq "4.8.0" -and $m -is [string] -and $m -like "DMorph addon and packs: done*") "Install puts it in"
    Fresh; $script:net = $false; $m = Install-Packs $game $man @() $false $say $true
    Ok ($m -like "*still MISSING*") "Install says so when the addon couldn't go in"
  }
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
if ($fails) { Write-Host "$fails failed"; exit 1 } else { Write-Host "all ok" }
