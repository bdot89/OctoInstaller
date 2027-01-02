# The HD packs tab: ticks, buttons, what it says, and that nothing is cut off or crooked, on a big and on a small screen.
#   powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\hdtab.ps1        (a pretend game folder, no internet)
#   ... -Pictures <folder> draws every state into that folder; -List <packs.json> with the real list instead of the small one
# It runs a copy of the script with this file in the place of -SnapshotCheck; the window stays off the screen.
param([string]$Pictures = "", [string]$List = "")
if (-not $env:OCTO_HDTAB) {
  $ErrorActionPreference = "Stop"
  $root = Join-Path $env:TEMP ("octohdtab-" + [Guid]::NewGuid().ToString("N")); New-Item -ItemType Directory "$root\installer", "$root\appdata" | Out-Null
  $src = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1"))
  foreach ($c in @(@('  if ($SnapshotCheck) { Run $true }', '  . $env:OCTO_HDTAB'), @('[Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Height', '$(if ($script:tall) { $script:tall } else { 1019 })'))) {
    if ($src.IndexOf($c[0]) -lt 0) { Write-Host "FAIL  the script has changed: $($c[0])"; exit 1 }
    $src = $src.Replace($c[0], $c[1])
  }
  [IO.File]::WriteAllText("$root\installer\OctoInstaller.ps1", $src, (New-Object Text.UTF8Encoding($true)))
  Copy-Item (Join-Path $PSScriptRoot "..\installer\coffee.png") "$root\installer\"
  if ($List) { Copy-Item -LiteralPath $List "$root\list.json" } else {
    $mb = 1MB
    function F($n, $s, $was, $only) { $f = [ordered]@{ name = $n; size = [long]($s * $mb); sha256 = ("{0:X64}" -f [Math]::Abs($n.GetHashCode())); key = "hd/x/$n" }; if ($was) { $f.was = $was }; if ($only) { $f.only = "dmorph" }; $f }
    function P($id, $g, $n, $needs, $f) { @{ id = $id; group = $g; name = $n; description = "About $n."; needs = @($needs | Where-Object { $_ }); standard = $true; size = [long](($f | ForEach-Object { $_.size } | Measure-Object -Sum).Sum); files = @($f) } }
    @{ format = 1; baseUrl = "http://127.0.0.1:1/"; switchFile = "DmorphHelper_Archives.txt"; extras = @(); packs = @(1..12 | ForEach-Object { @{ id = "p$_"; group = "Races"; name = "Race $_"; description = ""; needs = @(); standard = $true; size = 5MB; files = @(@{ name = "patch-Z-octo-p$_.mpq"; size = 5MB; sha256 = "00"; key = "p" }) } })
      hdswitch = @{ release = "x"; credits = "Project Reforged by Stormhand81 and contributors. HD Switch by fmustafayaman. Repairs, hair, trolls and world extras by Upsilon."
        switchFile = "DmorphHelper_HDSwitch.txt"; aside = @(); packs = @(
          (P "world" "World" "Ground, buildings and objects" "" @((F "patch-hd-B.mpq" 1534 "patch-B.mpq"), (F "patch-hd-H.mpq" 1))), (P "extras" "World" "Ships, zeppelins and city objects" "world" @(, (F "patch-hd-R.mpq" 49)))
          (P "maps" "World" "Maps and loading screens" "" @(, (F "patch-hd-M.mpq" 418 "patch-M.mpq"))), (P "figures" "Characters" "Characters, gear and weapons" "" @((F "patch-hd-A.mpq" 1667 "patch-A.mpq"), (F "patch-hd-A2.mpq" 281), (F "patch-Z-zhd-A2.mpq" 243 "" 1)))
          (P "creatures" "Characters" "Creatures" "" @((F "patch-hd-C.mpq" 1986 "patch-C.mpq"), (F "patch-hd-C2.mpq" 167))), (P "spells" "Characters" "Spell effects" "" @(, (F "patch-hd-P.mpq" 7 "patch-P.mpq")))
          (P "sound" "Rest" "Sound and music" "" @(, (F "patch-hd-S.mpq" 250 "patch-S.mpq"))), (P "interface" "Rest" "Interface" "" @(, (F "patch-hd-I.mpq" 155 "patch-I.mpq")))) } } | ConvertTo-Json -Depth 9 | Set-Content "$root\list.json" -Encoding UTF8
  }
  $m = Get-Content "$root\list.json" -Raw | ConvertFrom-Json
  # four pretend game folders, their files as big as the real ones (sparse: they take no room)
  foreach ($w in "none", "some", "update", "all", "before") {
    $g = "$root\$w"; New-Item -ItemType Directory "$g\Data" | Out-Null; Copy-Item "$env:SystemRoot\System32\notepad.exe" "$g\WoW.exe"; Set-Content "$g\dlls.txt" "VanillaHelpers.dll"
    $st = @{}
    foreach ($p in $m.hdswitch.packs) { foreach ($f in @($p.files | Where-Object { -not $_.only })) {
      if ($w -eq "none" -or ($w -eq "some" -and $p.id -notin "world", "maps", "sound") -or ($w -eq "before" -and -not $f.was)) { continue }
      $to = "$g\Data\" + $(if ($w -eq "before") { $f.was } else { $f.name })
      [IO.File]::WriteAllBytes($to, [byte[]]@()); fsutil sparse setflag $to | Out-Null; $s = [IO.File]::Open($to, "Open", "Write"); $s.SetLength($f.size); $s.Close()
      $st[$f.name] = @{ sha256 = $(if ($w -eq "update" -and $f.name -in "patch-hd-C2.mpq", "patch-hd-P.mpq") { "00" } else { $f.sha256 }); size = $f.size; pack = $p.id }
    } }
    if ($st.Count -and $w -ne "before") { $st | ConvertTo-Json -Depth 4 | Set-Content "$g\HD-packs.json" -Encoding UTF8 }
  }
  $m.PSObject.Properties.Remove("hdswitch"); $m | ConvertTo-Json -Depth 9 | Set-Content "$root\old.json" -Encoding UTF8
  if ($Pictures) { New-Item -ItemType Directory $Pictures -Force | Out-Null; $env:OCTO_HDPICS = (Resolve-Path $Pictures).Path } else { $env:OCTO_HDPICS = "" }
  $env:OCTO_HDTAB = $PSCommandPath; $env:OCTO_HDROOT = $root; $env:APPDATA = "$root\appdata"; $env:TEMP = $root; $env:OCTO_DRAW = "1"; $env:OCTO_NOSELFUPDATE = "1"
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -STA -File "$root\installer\OctoInstaller.ps1" -GameDir "$root\update" -PackManifest "$root\list.json" -Tab HD -Snapshot "$root\last.png"
  $out | ForEach-Object { Write-Host $_ }
  Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
  $bad = @($out | Where-Object { $_ -like "FAIL*" }).Count; if ($out -notcontains "end") { $bad++; Write-Host "FAIL  it did not run to the end" }
  Write-Host $(if ($bad) { "$bad failed" } else { "all ok" }); exit $bad
}

# ---------------------------------------------------------------- from here inside the window's own script
$root = $env:OCTO_HDROOT
function T($c, $t) { Write-Host ($(if ($c) { "ok    " } else { "FAIL  " }) + $t) }
function Ticks { (@(Get-HdItems | Where-Object { $_.Checked } | ForEach-Object { $_.Tag.id }) -join ",") }
function Item($id) { @(Get-HdItems | Where-Object { $_.Tag.id -eq $id })[0] }
function Head($n) { @($hdView.Items | Where-Object { $_.Tag.header -eq $n })[0] }
function Go($w) { $dirBox.Text = "$root\$w"; Refresh-State; [Windows.Forms.Application]::DoEvents() }
function Each($c) { foreach ($x in $c.Controls) { if ($x.Visible) { $x; Each $x } } }
function Cut {   # every text of this tab that does not fit its place
  foreach ($x in @(@(Each $pageHd) + @(Each $hdBox) + @($tabAdd, $tabDll, $tabPk, $tabHd) | Where-Object { $_.Text -and ($_ -is [Windows.Forms.Label] -or $_ -is [Windows.Forms.Button]) })) {
    $s = [Windows.Forms.TextRenderer]::MeasureText($x.Text, $x.Font, (New-Object Drawing.Size($x.Width, 0)), "WordBreak")
    if ($s.Width -gt $x.Width -or $s.Height -gt $x.Height + 1) { "'{0}' {1}x{2} in {3}x{4}" -f $x.Text, $s.Width, $s.Height, $x.Width, $x.Height }
  }
  foreach ($i in $hdView.Items) { for ($c = 0; $c -lt $i.SubItems.Count; $c++) {
    $w = [Windows.Forms.TextRenderer]::MeasureText($i.SubItems[$c].Text, $i.SubItems[$c].Font).Width + $(if ($c) { 8 } else { 24 }) + 16 * $i.IndentCount
    if ($w -gt $hdView.Columns[$c].Width) { "list: '{0}'" -f $i.SubItems[$c].Text }
  } }
}
$script:odd = @(); $wideNow = $form.Width
function Look($name) {   # measured, and drawn when pictures are wanted, big and small
  foreach ($s in @(@("normal", 1019), @("middle", 816), @("small", 672))) {   # a 1920x1080 screen at 100, 125 and 150%
    $script:tall = $s[1]; Fit-Window; [Windows.Forms.Application]::DoEvents()
    foreach ($c in Cut) { $script:odd += "$name, $($s[0]): $c" }
    $last = $hdView.Items.Count - 1
    if ($last -ge 0 -and $s[0] -eq "normal" -and $hdView.Items[$last].Bounds.Bottom -gt $hdView.ClientSize.Height) { $script:odd += "$name, $($s[0]): the list needs scrolling" }
    foreach ($b in @($hdBox, $hdView, $hdTop, $hdSum, $hdCredits)) { if ($b.Left -ne 22 -or $b.Right -ne 22 + $W) { $script:odd += "$name, $($s[0]): an edge at $($b.Left)..$($b.Right)" } }
    if ($shortcut.Bottom -gt $hdBox.Top) { $script:odd += "$name, $($s[0]): the shortcut link reaches into the box" }
    if ($s[0] -ne "normal" -and $hdView.Visible -and $form.ClientSize.Height -lt $avBtn.Bottom) { $script:odd += "$name, $($s[0]): the buttons are out of sight" }
    if ($form.Width -ne $wideNow) { $script:odd += "$name, $($s[0]): the window is $($form.Width) wide, not $wideNow" }
    if ($hdSum.Top -lt $hdView.Bottom -or $hdCredits.Top -lt $hdSum.Bottom -or $hdAll.Top -lt $hdCredits.Bottom -or $hdBar.Bottom -gt $hdBox.Height) { $script:odd += "$name, $($s[0]): rows on top of each other" }
    if ($env:OCTO_HDPICS -and $s[0] -ne "middle") {
      $form.ActiveControl = $null
      $bmp = New-Object Drawing.Bitmap($form.Width, $form.Height); $form.DrawToBitmap($bmp, (New-Object Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
      $bmp.Save((Join-Path $env:OCTO_HDPICS "$name-$($s[0]).png")); $bmp.Dispose()
    }
  }
  $script:tall = 1019; Fit-Window
}
try {
  $all = "world,extras,maps,figures,creatures,spells,sound,interface"
  T ($hdLine.Text -eq "2 packs have an update. Press Install.") ("an update waiting: " + $hdLine.Text)
  T ((Ticks) -eq $all) "what is in is ticked"; Look "3-update"
  Go "some"; T ((Ticks) -eq "world,maps,sound" -and -not $hdLine.Text) ("another game folder, its own ticks, nothing said: " + (Ticks)); Look "2-some"
  Go "none"; T ((Ticks) -eq $all) "nothing in yet: everything ticked"; Look "1-nothing"
  Go "all"; T ($hdSum.Text -like "Nothing to download*") $hdSum.Text; Look "4-all"
  Go "before"; T (@(Get-HdItems | Where-Object { $_.SubItems[2].Text -eq "yes, from before" }).Count -eq 7) "HD Switch 1.2.7's files are shown as there"; Look "5-from-before"
  Go "none"
  $hdNone.PerformClick(); T ((Ticks) -eq "" -and $hdSum.Text -eq "Nothing ticked.") "Nothing"
  $hdInstall.PerformClick(); T ($hdLine.Text -eq "Tick at least one pack first.") $hdLine.Text
  $hdAll.PerformClick(); T ((Ticks) -eq $all -and (Head "World").Checked) "Everything, the group rows too"
  (Item "world").Checked = $false; T ((Ticks) -eq "maps,figures,creatures,spells,sound,interface" -and -not (Head "World").Checked) "a pack off takes what needs it along"
  (Item "extras").Checked = $true; T ((Ticks) -like "world,extras,maps*") "a pack on brings what it needs"
  (Head "Characters").Checked = $false; T ((Ticks) -eq "world,extras,maps,sound,interface") "a group row off"
  (Head "Characters").Checked = $true; T ((Ticks) -eq $all) "a group row on"
  Select-Tab "Packs"; T ($pkView.Items.Count -gt 10 -and $pagePk.Visible -and $log.Visible -and -not $pageHd.Visible -and -not $hdBox.Visible) "the DMorph tab: its list and its messages"
  foreach ($x in @(@($pkView, $hdView), @($pkSum, $hdSum), @($pkInstall, $hdInstall), @($pkPurge, $hdPurge), @($pkStd, $hdAll))) { $p, $h = $x; if ($p.Left -ne $h.Left -or $p.Top -ne $h.Top -or $p.Font.Size -ne $h.Font.Size -or $p.ForeColor -ne $h.ForeColor -or ($p -is [Windows.Forms.Button] -and $p.Width -ne $h.Width)) { $script:odd += "not like the DMorph tab: " + $h.Text + " " + $h.Bounds + " / " + $p.Bounds } }
  $script:tall = 672; Fit-Window; $a = $form.Size; Select-Tab "DLLs"; $b = $form.Size; $c = $form.AutoScroll; Select-Tab "Packs"
  T ($a -eq $b -and $c -and $form.Size -eq $a -and -not $form.AutoScroll -and $form.ClientSize.Height -ge $avBtn.Bottom) "a low screen: the window keeps its size from tab to tab, only the DLLs tab scrolls ($a)"
  if ($env:OCTO_HDPICS) { $bmp = New-Object Drawing.Bitmap($form.Width, $form.Height); $form.DrawToBitmap($bmp, (New-Object Drawing.Rectangle(0, 0, $form.Width, $form.Height))); $bmp.Save((Join-Path $env:OCTO_HDPICS "dmorph-tab-small.png")) }
  $script:tall = 1019; Fit-Window
  Select-Tab "HD"; T ($pageHd.Visible -and $hdBox.Visible -and -not $log.Visible -and (Ticks) -eq $all) "back: the ticks are still there"
  # ---- pressing Install, without installing
  function Resolve-Launcher { }
  function Install-HdPacks($g, $m, $ids, $say) {
    $script:asked = $ids -join ","; Set-HdWork "Downloading Creatures" 5.3GB 9.8GB; $script:packDone = [long](0.4GB); Show-HdWork
    & $say "HD creatures (1 of 2): patch-hd-C.mpq" "info"
    $script:asked += "|" + $hdInstall.Enabled + "|" + $hdLine.Text + "|" + [Math]::Round(100 * $hdFill.Width / $hdBar.Width); Look "6-working"
    return "Done: 8 HD packs are in. Start the game as usual."
  }
  $before = $log.Text; $hdInstall.PerformClick()
  T ($script:asked -eq "$all|False|Downloading Creatures: $((5.7).ToString('0.0')) of $((9.8).ToString('0.0')) GB|58") ("while it works: " + $script:asked)
  T ($hdLine.Text -eq "Done: 8 HD packs are in. Start the game as usual." -and $hdInstall.Enabled -and -not $hdBar.Visible -and $hdMore.Visible -and $log.Text -eq $before) $hdLine.Text; Look "7-done"
  T ((Get-Content $HDLOGFILE -Raw) -match "patch-hd-C.mpq") "the details are in the log file"
  foreach ($x in @(@("Close the game first.", "The game is running. Close it, then try again."), @("Not enough room: 10.8 GB needed, 3.0 GB free on that drive.", "Not enough room: 10.8 GB needed, 3.0 GB free on that drive. Make some room, then press Install again."),
      @("HD world (1 of 2): couldn't download it (5 tries).", "The download stopped. Press Install again, it goes on where it was."), @($PACKHOLDTEXT, "A test build of DMorph is in this game folder, so nothing was changed."), @("Access to the path 'x' is denied.", "It stopped before the end. Press Install again to go on from there."))) {
    $script:why = $x[0]; function Install-HdPacks { throw $script:why }
    $hdInstall.PerformClick(); T ($hdLine.Text -eq $x[1] -and $hdInstall.Enabled -and -not $hdBar.Visible) $hdLine.Text; foreach ($c in Cut) { $script:odd += $c }
    if ($x[0] -like "Not enough*") { Look "8-no-room" }
  }
  foreach ($x in @(@("OctoLauncher has these mods switched off: VanillaHelpers.", "OctoLauncher has VanillaHelpers switched off"), @("patch-G.mpq (9 MB) is not one of our files. But the game loads it by itself", "another graphics file covers them"), @("VanillaFixes: not done - x", "one more step is needed"))) {
    $script:why = $x[0]; function Install-HdPacks($g, $m, $ids, $say) { & $say $script:why "bad"; return "Done" }
    $hdInstall.PerformClick(); T ($hdLine.Text -like "The HD packs are in, but $($x[1])*") $hdLine.Text; foreach ($c in Cut) { $script:odd += $c }
  }
  function Install-HdPacks($g, $m, $ids, $say) { & $say "VanillaFixes: installed. In OctoLauncher ..." "good"; if ($script:cut) { throw "HD world: couldn't download it (5 tries)." }; return "Done" }
  $script:cut = $true; $hdInstall.PerformClick(); function Install-HdPacks { return "Done: 8 HD packs are in. Start the game as usual." }
  $hdInstall.PerformClick(); T ($hdLine.Text -like "The HD packs are in. From now on start the game with VanillaFixes*") $hdLine.Text; foreach ($c in Cut) { $script:odd += $c }
  $hdInstall.PerformClick(); T ($hdLine.Text -like "Done: 8 HD packs*") "... said once"
  # the bar and its numbers, small and far above 2 GB (a download's own count may be an int, a long or a double)
  $bad = @()
  foreach ($x in @(@(20MB, 74MB, 167MB, "94 of 167 MB", 56), @(0, 2.5GB, 3GB, "2.5 of 3.0 GB", 83), @(2.1GB, 2.1GB, 12GB, "4.2 of 12.0 GB", 35), @(9.9GB, ([double]2GB), 11.9GB, "11.9 of 11.9 GB", 100), @(11GB, 5GB, 12GB, "12.0 of 12.0 GB", 100), @(0, 0, 10.9GB, "0.0 of 10.9 GB", 0))) {
    Set-HdWork "Downloading Creatures" $x[0] $x[2]; $script:packDone = $x[1]; Show-HdWork
    $want = "Downloading Creatures: " + [regex]::Replace($x[3], "\d+\.\d", { param($m) ([double]::Parse($m.Value, [Globalization.CultureInfo]::InvariantCulture)).ToString("0.0") })
    if ($hdLine.Text -ne $want -or [Math]::Round(100 * $hdFill.Width / $hdBar.Width) -ne $x[4]) { $bad += "$($hdLine.Text) $($hdFill.Width)" }
  }
  T (-not $bad.Count) ("the line and the bar from 167 MB to 12 GB " + ($bad -join " | ")); $script:hdWork = $null
  $PackManifest = "$root\old.json"; $script:packMan = $null; Go "none"; Show-HdPacks $true
  T ($hdTop.Text -eq "HD packs aren't out yet." -and -not ($hdAll.Visible -or $hdInstall.Visible -or $hdPurge.Visible) -and -not $hdView.Items.Count -and -not $hdMore.Visible) ("a list without them: " + $hdTop.Text); Look "9-not-out"
  T (-not $script:odd.Count) ("no text cut off, edges in line, like the DMorph tab" + $(if ($script:odd.Count) { ": " + ($script:odd -join " | ") }))
} catch { Write-Host ("FAIL  {0} @ line {1}" -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
Write-Host "end"
