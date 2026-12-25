# The coffee button's window: what it says, and that its two buttons do only what they say.
#   powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\coffee.ps1
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$file = Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1"
$err = $null; $ast = [Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$err)
$fails = 0
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++ } }
Ok ($err.Count -eq 0) "the script parses"
foreach ($n in "Label", "Button", "Show-Coffee", "New-CoffeePanel", "Get-CoffeeActive", "Update-CoffeeHours") {
  $d = $ast.Find({ param($a) $a -is [Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -eq $n }, $true); . ([scriptblock]::Create($d.Extent.Text))
}
foreach ($a in $ast.FindAll({ param($a) $a -is [Management.Automation.Language.AssignmentStatementAst] -and $a.Left.Extent.Text -in '$COFFEEURL', '$COFFEETEXT', '$COFFEEWORK', '$COFFEEFROM', '$COFFEETO', '$bg', '$panel', '$line', '$fg', '$dim', '$accent', '$gold', '$font', '$bold', '$big' }, $false)) { . ([scriptblock]::Create($a.Extent.Text)) }
$script:did = @()
function Open-CoffeePage { $script:did += "open" }
function Copy-CoffeeLink { $script:did += "copy" }
$form = New-Object Windows.Forms.Form; $form.ShowInTaskbar = $false; $form.StartPosition = "Manual"; $form.Location = New-Object Drawing.Point(-3000, -3000)
$script:into = $form; $form.Show()
try {
  Show-Coffee; $w = $script:coffeeWin
  Ok ($script:did.Count -eq 0) "opening it opens and copies nothing"
  Ok (-not $w.Modal -and $form.Enabled) "it does not hold the installer up"
  Ok ($script:into -eq $form) "later controls still go into the main window"
  $t = @($w.Controls | ForEach-Object { $_.Text })
  Ok ($t -contains "Enjoying Octo Installer?" -and $t -contains $COFFEETEXT) "title and text"
  Ok ($t -contains "https://buymeacoffee.com/bdot89") "the link"
  Show-Coffee; Ok ($script:coffeeWin -eq $w) "a second click does not open a second window"
  ($w.Controls | Where-Object { $_.Text -eq "Open page" }).PerformClick()
  ($w.Controls | Where-Object { $_.Text -eq "Copy link" }).PerformClick()
  Ok (($script:did -join ",") -eq "open,copy") "each button does its own thing"
  $w.Close(); Show-Coffee; Ok ($script:coffeeWin -ne $w) "opens again after closing"
  $p = New-CoffeePanel 520 50; $t = ($p.Controls | Where-Object { $_ -is [Windows.Forms.Label] } | ForEach-Object { if ($_ -eq $script:coffeeHours) { "HOURS" } else { $_.Text } }) -join "|"
  Ok ($t -ceq "Support our projects!|Support your future!|Highly active!|Fast response to requests!|Even faster bug fixing!|About 530 hours of work on all my add-ons|HOURS|Look at our page for future projects!|Octo Installer is free and stays free.|Click if you would like to support it.") "the hover panel says its ten lines, in order"
  Ok (-not $p.Visible -and $p.Parent -eq $form) "it starts hidden, inside the window"
  $script:coffeeHours.Text = "Usually active and replying right now: 20:00 - 00:00"   # the longest it gets
  $cut = @($p.Controls | Where-Object { $_ -is [Windows.Forms.Label] -and ($_.PreferredWidth -gt $_.Width -or $_.PreferredHeight -gt $_.Height) } | ForEach-Object { "{0}: {1}x{2} in {3}x{4}" -f $_.Text, $_.PreferredWidth, $_.PreferredHeight, $_.Width, $_.Height })
  Ok (-not $cut.Count) ("no line is cut off " + ($cut -join "; "))
  function At($utc, $off) { $a = Get-CoffeeActive ([datetime]$utc) $off; return ("{0} {1}" -f $a.On, $a.Text) }
  $m = "False Active and replying most: "; $r = "True Usually active and replying right now: "
  Ok ((At "2026-12-25 19:59" 0) -eq ($m + "20:00 - 00:00") -and (At "2026-12-25 20:00" 0) -eq ($r + "20:00 - 00:00") -and (At "2026-12-25 23:59" 0) -eq ($r + "20:00 - 00:00") -and (At "2026-12-26 00:00" 0) -eq ($m + "20:00 - 00:00")) "winter, UK clock: on from 20:00 until midnight"
  Ok ((At "2026-07-10 19:00" 60) -eq ($r + "20:00 - 00:00") -and (At "2026-07-10 23:00" 60) -eq ($m + "20:00 - 00:00")) "summer, UK clock: still 20:00 - 00:00"
  Ok ((At "2026-12-25 21:00" 60) -eq ($r + "21:00 - 01:00") -and (At "2026-12-25 21:00" -300) -eq ($r + "15:00 - 19:00") -and (At "2026-12-25 21:00" 330) -eq ($r + "01:30 - 05:30")) "Paris, New York and India see their own clock"
  $w = $script:coffeeWin; $u = $w.Controls | Where-Object { $_ -is [Windows.Forms.TextBox] }
  Ok ([Windows.Forms.TextRenderer]::MeasureText($u.Text, $u.Font).Width -lt $u.ClientSize.Width) "the whole link is visible"
  $b = $w.Controls | Where-Object { $_.Text -eq $COFFEETEXT }
  Ok ($b.Font.Size -ge 12 -and $b.GetPreferredSize((New-Object Drawing.Size($b.Width, 0))).Height -le $b.Height) "the text is big and fits"
  Ok ((Get-Item (Join-Path $PSScriptRoot "..\installer\coffee.png")).Length -gt 500) "the icon is there"
} finally { $form.Close() }
Write-Host $(if ($fails) { "$fails FAILED" } else { "all ok" }); exit $fails
