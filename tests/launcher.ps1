# OctoLauncher's own mods switched off (it takes them out of dlls.txt): found, asked about, switched on (3.5.3).
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\launcher.ps1
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octolaunch-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; New-Item -ItemType Directory -Path $game | Out-Null; Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$fails = 0
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++ } }
$set = Join-Path $root "settings.json"; $LAUNCHERSETTINGS = @((Join-Path $root "none.json"), $set)
$script:open = @(); function Test-LauncherRunning { if ($script:open.Count) { $r = $script:open[0]; $script:open = @($script:open | Select-Object -Skip 1); return $r }; return $false }
$script:said = @(); $say = { param($m, $c) $script:said += "$c|$m" }
$script:asked = 0; $yes = { param($q) $script:asked++; $true }; $no = { param($q) $script:asked++; $false }
$name = [string][char]0xE9
function Make([string]$dir, [string]$vh, [string]$np) {
  $d = $dir.Replace("\", "\\")
  $t = "{`n  `"customMods`": { `"nampower`": { `"enabled`": false } },`n  `"note`": `"$name`",`n  `"mods`": {`n    `"nampower`": {`n      `"enabled`": $np,`n      `"installedFiles`": [`n        `"nampower.dll`"`n      ]`n    },`n    `"dxvk`": { `"enabled`": false, `"installedFiles`": [] },`n    `"vanillaFixes`": { `"enabled`": true },`n    `"vanillaHelpers`": {`n      `"installedFiles`": [],`n      `"enabled`": $vh`n    }`n  },`n  `"clientDir`": `"$d`"`n}"
  [IO.File]::WriteAllText($set, $t, (New-Object Text.UTF8Encoding($false))); $script:said = @(); $script:asked = 0; $t
}
$all = @("vanillahelpers.dll", "nampower.dll", "classicapi.dll")
try {
  $t = Make $game "false" "false"
  Resolve-Launcher $game $all $say $yes
  $n = [IO.File]::ReadAllText($set); $j = $n | ConvertFrom-Json
  Ok ($j.mods.vanillaHelpers.enabled -and $j.mods.nampower.enabled -and $script:asked -eq 1) "both off: asked once, both on"
  Ok (-not $j.mods.dxvk.enabled -and -not $j.customMods.nampower.enabled -and $j.note -eq $name) "nothing else changed"
  Ok ($n.Length -eq $t.Length - 2 -and [IO.File]::ReadAllBytes($set)[0] -eq 0x7B) "same text otherwise, no BOM"
  Ok ([IO.File]::ReadAllText("$set.octoinstaller-backup") -ceq $t) "the old settings are kept"
  $script:said = @(); $script:asked = 0; Resolve-Launcher $game $all $say $yes
  Ok ($script:asked -eq 0 -and $script:said.Count -eq 0) "all on: says nothing"
  $t = Make $game "false" "true"; Resolve-Launcher $game $all $say $no
  Ok ([IO.File]::ReadAllText($set) -ceq $t -and $script:said[0] -like "bad|*vanillaHelpers*Apply.") "answered No: untouched, says how"
  $t = Make $game "false" "true"; Resolve-Launcher $game $all $say $null
  Ok ([IO.File]::ReadAllText($set) -ceq $t -and $script:said.Count -eq 1) "no window: only says it"
  $t = Make $game "false" "true"; $script:open = @($true, $true); Resolve-Launcher $game $all $say $yes
  Ok ([IO.File]::ReadAllText($set) -ceq $t -and $script:said[0] -like "bad|*still open*") "launcher left open: untouched"
  $t = Make $game "false" "true"; $script:open = @($true, $false); Resolve-Launcher $game $all $say $yes
  Ok (([IO.File]::ReadAllText($set) | ConvertFrom-Json).mods.vanillaHelpers.enabled) "launcher closed when asked: switched on"
  $t = Make $game "true" "false"; Resolve-Launcher $game @("vanillahelpers.dll") $say $yes
  Ok ($script:asked -eq 0) "a mod you didn't pick is left alone"
  $t = Make "D:\Other Game" "false" "false"; Resolve-Launcher $game $all $say $yes
  Ok ($script:asked -eq 0 -and [IO.File]::ReadAllText($set) -ceq $t) "a launcher for another game folder is left alone"
  $t = Make ($game.ToUpper() + "\") "false" "true"; Resolve-Launcher $game $all $say $yes
  Ok ($script:asked -eq 1) "the same folder, written differently"
  [IO.File]::WriteAllText($set, "{ broken"); Resolve-Launcher $game $all $say $yes
  Ok ([IO.File]::ReadAllText($set) -eq "{ broken") "unreadable settings: left alone"
} finally { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue }
if ($fails) { Write-Host "$fails FAILED"; exit 1 } else { Write-Host "all ok" }
