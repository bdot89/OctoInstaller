# The chat translator in the Windows installer (3.8.0): our own DLL from beside the installer, replaces the old v1.5.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\translator.ps1        (pretend game folder, nothing downloaded)
$ErrorActionPreference = "Stop"
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octotranslator-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; $temp = Join-Path $root "temp"
New-Item -ItemType Directory -Path (Join-Path $game "Data"), $temp | Out-Null
Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$ErrorActionPreference = "Stop"
$fails = 0; $log = New-Object Collections.ArrayList
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++; $log | ForEach-Object { Write-Host "        $_" } }; $log.Clear() }
$say = { param($m, $c) [void]$log.Add("[$c] $m") }
try {
  $d = @($DLLS | Where-Object { $_.Name -eq "Chat translator" })[0]
  Ok ($d -and -not $d.Ours -and -not $d.Addon -and -not $d.Extras) "in the list, unticked, no addon and no extra files"
  $ship = Join-Path $PSScriptRoot "..\installer\WoWTranslate.dll"
  Ok ((Get-FileHash $ship).Hash -eq $d.Sha256) "the shipped file is the pinned one"
  Copy-Item (Join-Path $PSScriptRoot "old-WoWTranslate-head.bin") (Join-Path $game "WoWTranslate.dll")
  $lines = New-Object Collections.ArrayList
  $r = @(Install-One $d $game $lines $temp "test" $false $say)[-1]
  Ok ($r -eq "changed" -and (Get-FileHash (Join-Path $game "WoWTranslate.dll")).Hash -eq $d.Sha256 -and (Test-Path (Join-Path $game "DLL-backups\WoWTranslate.dll.test.bak"))) "an old v1.5 is replaced and kept as a backup"
  Ok (@($lines) -contains "WoWTranslate.dll" -and -not (Test-Path (Join-Path $game "cacert.pem"))) "its line for dlls.txt, no cacert.pem"
  $r = @(Install-One $d $game $lines $temp "test2" $false $say)[-1]
  Ok ($r -eq "same") "a second time: nothing to do"
} finally { Remove-Item $root -Recurse -Force -ErrorAction SilentlyContinue }
if ($fails) { exit 1 } else { "all good" }
