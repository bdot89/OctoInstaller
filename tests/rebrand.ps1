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
Ok (@($l[0].Folders)[0] -eq "pfUI" -and $l[0].Repo -eq "pfUI" -and $l[0].Sha -eq "a") "its folder, repository and version stay"
Ok ($l[1].Name -eq "pfUI") "Shagu's original keeps its name"
Ok ($l[2].Name -eq "WhoDidIt") "other addons keep theirs"
$o = @($OURADDONS | Where-Object { $_.Folder -eq "pfUI" })[0]
Ok ($o.Name -eq "UpsiUI" -and $o.Url -eq "https://github.com/bdot89/pfUI") "the ready-made row: new name, same link"

# the old name nowhere, apart from "was / formerly pfUI Octo"
foreach ($f in "installer\OctoInstaller.ps1", "install-linux.sh", "README.md", "README.txt", "docs\discord-post.md") {
  $bad = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot "..\$f")) | Where-Object { ($_ -replace '^\s*#.*$', '' -replace '(was|formerly) pfUI Octo', '') -match 'pfUI Octo' })
  Ok ($bad.Count -eq 0) "$f says UpsiUI$(if ($bad.Count) { ': ' + $bad[0] })"
}
Remove-Item $root -Recurse -Force
if ($fails) { Write-Host "$fails FAILED"; exit 1 } else { Write-Host "all ok" }
