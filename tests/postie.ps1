# Postie on the Addons tab (3.7.0): one tested official release zip, by its SHA-256.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\postie.ps1        (downloads the real zip from GitLab)
$ErrorActionPreference = "Stop"
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octopostie-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; New-Item -ItemType Directory -Path (Join-Path $game "Data") | Out-Null
Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$ErrorActionPreference = "Stop"
$fails = 0; $log = New-Object Collections.ArrayList
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++; $log | ForEach-Object { Write-Host "        $_" } }; $log.Clear() }
$say = { param($m, $c) [void]$log.Add("[$c] $m") }
$add = Join-Path $game "Interface\AddOns"; $bak = Join-Path $game "DLL-backups\AddOns"
$o = @($OURADDONS | Where-Object { $_.Name -eq "Postie" })[0]
function Have { return (@(Get-ChildItem $add -Directory | ForEach-Object { $_.Name } | Sort-Object) -join ",") }
$three = "Postie,Postie_Diagnostics,Postie_Mailbox"
try {
  Ok ($o.Tag -eq "optional" -and $o.Pin.Sha256 -match '^[0-9A-F]{64}$') "listed as optional, with its SHA-256"
  Ok ((@($OURADDONS | ForEach-Object { $_.Name }) -join ",") -match ",Postie,BigWigs$" -and (Get-AddonBy (ConvertTo-Source $o.Url)) -eq " by Apollyx" -and (Get-AddonBy (ConvertTo-Source $OURADDONS[0].Url)) -eq "") "above BigWigs, with who made it"
  # copied in by hand before
  New-Item -ItemType Directory (Join-Path $add "Postie") -Force | Out-Null; Set-Content (Join-Path $add "Postie\Postie.toc") "## Version: 0.6.0"
  $r = @(Add-GitAddon $game $o.Url $say)[-1]
  Ok ((Have) -eq $three -and $r.Name -eq "Postie" -and $r.Version -eq $o.Pin.Version -and @(Get-ChildItem $bak).Count -eq 1) "real download: all three folders, the old copy kept"
  $all = Read-AddonList $game
  Ok (@(Update-AddonStatus $game $all 0 $say)[-1] -eq 0) "then up to date"
  $o.Pin.Version = "0.6.3"
  Ok (@(Update-AddonStatus $game $all 0 $say)[-1] -eq 1) "a newer tested release: update ready"
  $o.Pin.Sha256 = "0" * 64; $why = ""
  try { [void](Install-GitAddon $game $all[0] $null $all $say) } catch { $why = $_.Exception.Message }
  Ok ($why -match "REFUSED" -and (Have) -eq $three -and (Get-TocVersion (Join-Path $add "Postie\Postie.toc")) -eq "0.6.2" -and @(Get-ChildItem $bak).Count -eq 1) "another file than the tested one: refused, nothing changed"
  Remove-GitAddon $game $all[0] $true $say
  Ok ((Have) -eq "" -and (Read-AddonList $game).Count -eq 0) "removed: all three folders go, copies kept"
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
if ($fails) { Write-Host "$fails failed"; exit 1 } else { Write-Host "all ok" }
