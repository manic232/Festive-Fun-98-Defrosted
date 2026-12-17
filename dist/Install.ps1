# Installs Festive Fun 98 Defrosted for the current user and makes it the screensaver.
# Copies this folder to %LOCALAPPDATA%\Programs\Festive Fun 98, then uses
# Windows' own "Install" action for screensavers, which selects it and opens
# Screen Saver Settings (set the wait time there, and try Preview/Settings).
$ErrorActionPreference = 'Stop'
$src  = $PSScriptRoot
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Festive Fun 98'
New-Item -ItemType Directory -Force $dest | Out-Null
foreach ($item in 'Festive Fun 98.scr', 'FF98DD.DLL', 'ddraw.ini', 'Shaders', 'FF98DD (cnc-ddraw) LICENSE.txt') {
    Copy-Item -LiteralPath (Join-Path $src $item) -Destination $dest -Recurse -Force
}
$scr = Join-Path $dest 'Festive Fun 98.scr'
Write-Host "Installed to $dest"
# Same as Windows' own right-click > Install: the path goes in unquoted
# (quotes would be saved as part of the file name)
Start-Process rundll32.exe -ArgumentList "desk.cpl,InstallScreenSaver $scr"
