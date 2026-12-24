# pfUI Octo is called UpsiUI everywhere a player reads it; the original pfUI keeps its name.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\rebrand.ps1
$env:OCTO_NOSELFUPDATE = "1"
$root = Join-Path $env:TEMP ("octoname-" + [Guid]::NewGuid().ToString("N"))
$game = Join-Path $root "My Game"; New-Item -ItemType Directory -Path $game | Out-Null; Set-Content (Join-Path $game "WoW.exe") "x"
. (Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1") -NoWindow -GameDir $game
$fails = 0
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++ } }

# a list written by an older Installer (it says pfUI), next to Shagu's own
$old = '[{"Host":"github.com","Owner":"bdot89","Repo":"pfUI","Name":"pfUI","Folders":["pfUI"],"Sha":"a","Page":"p"},' +
       '{"Host":"github.com","Owner":"shagu","Repo":"pfUI","Name":"pfUI","Folders":["pfUI"],"Sha":"b","Page":"q"},' +
       '{"Host":"github.com","Owner":"bdot89","Repo":"WhoDidIt","Name":"WhoDidIt","Folders":["WhoDidIt"],"Sha":"c","Page":"r"}]'
[IO.File]::WriteAllText((Join-Path $game $ADDONFILE), $old)
$l = Read-AddonList $game
Ok ($l.Count -eq 3) "the old list is read"
Ok ($l[0].Name -eq "UpsiUI") "ours shows as UpsiUI"
Ok ($l[0].Repo -eq "UpsiUI" -and $l[0].Page -eq "https://github.com/bdot89/UpsiUI" -and $l[0].Sha -eq "a" -and @($l[0].Folders)[0] -eq "pfUI") "it comes from bdot89/UpsiUI now; the folder it is in is still known (it goes out with the update)"
Ok ($l[1].Repo -eq "pfUI") "Shagu's stays where it is"
Ok ($l[1].Name -eq "pfUI") "Shagu's original keeps its name"
Ok ($l[2].Name -eq "WhoDidIt") "other addons keep theirs"
$o = @($OURADDONS | Where-Object { $_.Folder -eq "UpsiUI" })[0]
Ok ($o.Name -eq "UpsiUI" -and $o.Url -eq "https://github.com/bdot89/UpsiUI") "the ready-made row: new name, new link"

# the folder: pfUI -> UpsiUI with everything a player has
$log = New-Object Collections.ArrayList; $say = { param($m, $c) [void]$log.Add("$m") }
function Test-LauncherRunning { return $script:launcherOn }
$addons = Join-Path $game "Interface\AddOns"; $pf = Join-Path $addons "pfUI"; $up = Join-Path $addons "UpsiUI"
$acc = Join-Path $game "WTF\Account\ME\SavedVariables"; $char = Join-Path $game "WTF\Account\ME\Realm\Anna"
New-Item -ItemType Directory -Force "$pf\.git", $acc, "$char\SavedVariables" | Out-Null
Set-Content "$acc\pfUI.lua" "acc"; Set-Content "$char\SavedVariables\pfUI.lua" "anna"; Set-Content "$char\AddOns.txt" "pfUI: disabled`r`nBigWigs: enabled"
Set-Content "$pf\pfUI.toc" "## Version: 5.5.4"
[IO.File]::WriteAllText("$pf\.git\config", "[remote `"origin`"]`n`turl = https://github.com/bdot89/pfUI.git`n`tfetch = +refs/heads/octo:refs/remotes/origin/octo`n")
Ok (-not (Move-ToUpsiUI $game $say) -and (Test-Path $pf)) "an older version (no UpsiUI.toc) keeps its folder"
Set-Content "$pf\UpsiUI.toc" "## Version: 5.5.4"; Set-Content "$pf\folder.lua" "x"
$script:launcherOn = $true
Ok (-not (Move-ToUpsiUI $game $say) -and (Test-Path $pf) -and "$log" -match "Close the game") "OctoLauncher open: not touched, said why"
$script:launcherOn = $false
Ok ((Move-ToUpsiUI $game $say) -and (Test-Path "$up\UpsiUI.toc") -and -not (Test-Path $pf)) "2.0.0: the folder is UpsiUI"
$c = [IO.File]::ReadAllText("$up\.git\config")
Ok ($c -match "url = https://github\.com/bdot89/UpsiUI\.git\n\tfetch = \+refs/heads/octo") "OctoLauncher goes on updating it, from the new address"
Ok ((Get-Content "$acc\UpsiUI.lua") -eq "acc" -and (Get-Content "$char\SavedVariables\UpsiUI.lua") -eq "anna" -and (Test-Path "$acc\pfUI.lua")) "settings under the new name, the old files stay"
Ok ((Get-Content "$char\AddOns.txt") -contains "UpsiUI: disabled") "switched off stays off"
Set-Content "$acc\UpsiUI.lua" "newer"; [void](Copy-UpsiSettings $game $say)
Ok ((Get-Content "$acc\UpsiUI.lua") -eq "newer") "newer settings are never overwritten"
Ok (-not (Move-ToUpsiUI $game $say)) "again: nothing to do"
# the update from our list: the repository has a .toc for both names
$x = Join-Path $root "zip\UpsiUI-octo"; New-Item -ItemType Directory -Force $x | Out-Null
foreach ($n in "pfUI", "UpsiUI", "UpsiUI-main", "pfUI-Octo") { Set-Content "$x\$n.toc" "## Version: 5.5.4" }
Ok (@(Find-AddonFolders (Join-Path $root "zip") "UpsiUI").Count -eq 1 -and @(Find-AddonFolders (Join-Path $root "zip") "UpsiUI")[0].Name -eq "UpsiUI") "a download goes into a folder called UpsiUI"
Ok (@(Find-AddonFolders (Join-Path $root "zip") "pfUI")[0].Name -eq "pfUI") "the old address: into pfUI"

# the old name nowhere, apart from "was / formerly pfUI Octo"
foreach ($f in "installer\OctoInstaller.ps1", "install-linux.sh", "README.md", "README.txt", "docs\discord-post.md") {
  $bad = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot "..\$f")) | Where-Object { ($_ -replace '^\s*#.*$', '' -replace '(was|formerly) pfUI Octo', '') -match 'pfUI Octo' })
  Ok ($bad.Count -eq 0) "$f says UpsiUI$(if ($bad.Count) { ': ' + $bad[0] })"
}
Remove-Item $root -Recurse -Force
if ($fails) { Write-Host "$fails FAILED"; exit 1 } else { Write-Host "all ok" }
