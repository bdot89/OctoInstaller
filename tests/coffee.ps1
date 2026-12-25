# The coffee button's window: what it says, and that its two buttons do only what they say.
#   powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests\coffee.ps1
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$file = Join-Path $PSScriptRoot "..\installer\OctoInstaller.ps1"
$err = $null; $ast = [Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$err)
$fails = 0
function Ok($c, $t) { if ($c) { Write-Host "ok    $t" } else { Write-Host "FAIL  $t"; $script:fails++ } }
Ok ($err.Count -eq 0) "the script parses"
foreach ($n in "Label", "Button", "Show-Coffee", "New-CoffeePanel") {
  $d = $ast.Find({ param($a) $a -is [Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -eq $n }, $true); . ([scriptblock]::Create($d.Extent.Text))
}
foreach ($a in $ast.FindAll({ param($a) $a -is [Management.Automation.Language.AssignmentStatementAst] -and $a.Left.Extent.Text -in '$COFFEEURL', '$COFFEETEXT', '$bg', '$panel', '$line', '$fg', '$dim', '$accent', '$gold', '$font', '$bold', '$big' }, $false)) { . ([scriptblock]::Create($a.Extent.Text)) }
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
  $p = New-CoffeePanel 520 50; $t = ($p.Controls | Where-Object { $_ -is [Windows.Forms.Label] } | ForEach-Object { $_.Text }) -join "|"
  Ok ($t -ceq "Support our projects!|Support your future!|Highly active!|Fast response to requests!|Even faster bug fixing!|Look at our page for future projects!|Octo Installer is free and stays free.|Click if you would like to support it.") "the hover panel says its eight lines, in order"
  Ok (-not $p.Visible -and $p.Parent -eq $form) "it starts hidden, inside the window"
  $cut = @($p.Controls | Where-Object { $_ -is [Windows.Forms.Label] -and ($_.PreferredWidth -gt $_.Width -or $_.PreferredHeight -gt $_.Height) } | ForEach-Object { "{0}: {1}x{2} in {3}x{4}" -f $_.Text, $_.PreferredWidth, $_.PreferredHeight, $_.Width, $_.Height })
  Ok (-not $cut.Count) ("no line is cut off " + ($cut -join "; "))
  Ok ((Get-Item (Join-Path $PSScriptRoot "..\installer\coffee.png")).Length -gt 500) "the icon is there"
} finally { $form.Close() }
Write-Host $(if ($fails) { "$fails FAILED" } else { "all ok" }); exit $fails
