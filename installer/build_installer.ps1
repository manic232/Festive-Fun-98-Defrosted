# Builds "release\Festive Fun 98 Defrosted v1.6.2 Setup.exe" with the C# compiler that
# comes with Windows. Run tools\build.pl first if the patches have changed.
# Edit welcome.txt to change the welcome screen text, then run this again.
# -TestOut <file> builds a test copy instead: it installs to %TEMP%\FF98SetupTest
# under a separate Apps-list entry, so testing never touches a real install.
param([string]$TestOut)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$root = Split-Path $here -Parent
$csc  = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
$out  = Join-Path $root 'release\Festive Fun 98 Defrosted v1.6.2 Setup.exe'
if ($TestOut) { $out = $TestOut }
New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null

# Files to install: resource name "file:<path in the install folder>"
$payload = [ordered]@{
    'Festive Fun 98.scr'                              = "$root\build\Festive Fun 98.scr"
    'FF98DD.DLL'                                      = "$root\dist\FF98DD.DLL"
    'ddraw.ini'                                       = "$root\dist\ddraw.ini"
    'FF98DD (cnc-ddraw) LICENSE.txt'                  = "$root\dist\FF98DD (cnc-ddraw) LICENSE.txt"
    'Shaders\interpolation\catmull-rom-bilinear.glsl' = "$root\dist\Shaders\interpolation\catmull-rom-bilinear.glsl"
    'Shaders\nearest-neighbor.glsl'                   = "$root\dist\Shaders\nearest-neighbor.glsl"
}

$cscArgs = @('/nologo', '/target:winexe', '/platform:anycpu', '/optimize+',
             "/out:$out", "/win32icon:$here\festive.ico", "/win32manifest:$here\app.manifest",
             '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll',
             "/resource:$here\welcome.txt,welcome.txt", "/resource:$here\logo.bmp,logo.bmp")
foreach ($name in $payload.Keys) {
    if (-not (Test-Path -LiteralPath $payload[$name])) { throw "Missing $($payload[$name])" }
    $cscArgs += "/resource:$($payload[$name]),file:$name"
}
if ($TestOut) { $cscArgs += '/define:TESTBUILD' }
$cscArgs += "$here\Setup.cs"

& $csc @cscArgs
if ($LASTEXITCODE -ne 0) { throw "csc failed ($LASTEXITCODE)" }
Get-Item -LiteralPath $out | Select-Object Name, Length
