# installer\coffee.png (144 x 144): Buy Me a Coffee's own cup on their yellow, for the support button in the window header.
# The same picture as OctoBG's media\coffee.tga (OctoBG\tools\MakeCoffee.py), from the same unchanged bmc-logo.svg.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\MakeCoffee.ps1
$ErrorActionPreference = "Stop"
$svg = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "..\..\OctoBG\tools\bmc-logo.svg"))
$tmp = Join-Path $env:TEMP ("coffee-" + [Guid]::NewGuid().ToString("N")); New-Item -ItemType Directory $tmp | Out-Null
try {
  $page = Join-Path $tmp "p.html"; $shot = Join-Path $tmp "p.png"
  [IO.File]::WriteAllText($page, '<style>*{margin:0}body{width:1024px;height:1024px;overflow:hidden}div{position:absolute;inset:16px;border-radius:210px;background:#FFDD00}svg{position:absolute;height:800px;width:560px;left:232px;top:112px}</style><div></div>' + $svg)
  $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
  Start-Process $edge -Wait -ArgumentList @("--headless=new", "--user-data-dir=`"$tmp\u`"", "--default-background-color=00000000", "--hide-scrollbars", "--force-device-scale-factor=1", "--window-size=1024,1024", "--screenshot=`"$shot`"", ("`"file:///" + $page.Replace("\", "/") + "`""))
  Add-Type -AssemblyName System.Drawing
  $big = New-Object Drawing.Bitmap($shot); $out = New-Object Drawing.Bitmap(144, 144)
  $g = [Drawing.Graphics]::FromImage($out); $g.InterpolationMode = "HighQualityBicubic"; $g.PixelOffsetMode = "HighQuality"
  $g.DrawImage($big, (New-Object Drawing.Rectangle(0, 0, 144, 144)), 0, 0, 1024, 1024, "Pixel")
  $g.Dispose(); $big.Dispose()
  $out.Save((Join-Path $PSScriptRoot "..\installer\coffee.png"), [Drawing.Imaging.ImageFormat]::Png); $out.Dispose()
} finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
