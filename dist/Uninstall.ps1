# Removes Festive Fun 98 Defrosted installed by Install.ps1. If it is the current
# screensaver, the screensaver is set back to (None). Your Festive Fun 98
# settings in the registry are left alone unless you pass -RemoveSettings.
param([switch]$RemoveSettings)
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Festive Fun 98'
$desk = 'HKCU:\Control Panel\Desktop'
$cur  = (Get-ItemProperty $desk -ErrorAction SilentlyContinue).'SCRNSAVE.EXE'
if ($cur) {
    $short = try { (New-Object -ComObject Scripting.FileSystemObject).GetFolder($dest).ShortPath } catch { $dest }
    if ($cur -like "$dest\*" -or $cur -like "$short\*") { Remove-ItemProperty $desk -Name 'SCRNSAVE.EXE'; Write-Host 'Screensaver set to (None).' }
}
if (Test-Path $dest) { Remove-Item -LiteralPath $dest -Recurse -Force; Write-Host "Removed $dest" }
if ($RemoveSettings) { Remove-Item 'HKCU:\Software\Zoo Software Solutions' -Recurse -ErrorAction SilentlyContinue; Write-Host 'Settings removed.' }
