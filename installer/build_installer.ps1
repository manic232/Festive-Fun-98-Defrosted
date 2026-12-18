# Builds "release\Festive Fun 98 Defrosted v<version> Setup.exe" with the C# compiler that
# comes with Windows. Run tools\build.pl first if the patches have changed.
# The version comes from the VERSION file in the project folder.
# Edit welcome.txt to change the welcome screen text, then run this again.
# -TestOut <file> builds a test copy instead: it installs to %TEMP%\FF98SetupTest
# under a separate Apps-list entry, so testing never touches a real install.
param([string]$TestOut)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$root = Split-Path $here -Parent
$csc  = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
$version = [IO.File]::ReadAllText("$root\VERSION").Trim()
if ($version -notmatch '^\d+\.\d+(\.\d+)?$') { throw "VERSION must look like 1.6 or 1.6.4, not '$version'" }
$fileVersion = if ($version.Split('.').Count -eq 2) { "$version.0.0" } else { "$version.0" }
$out  = Join-Path $root "release\Festive Fun 98 Defrosted v$version Setup.exe"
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

# The screensaver's Info page must show the same version ("Version x.y.z" with
# its length in front, as the form stores it).
$scr = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($payload['Festive Fun 98.scr']))
$label = "Version $version"
if ($scr.IndexOf([string][char]$label.Length + $label, [StringComparison]::Ordinal) -lt 0) {
    throw "build\Festive Fun 98.scr is not version $version. Run: perl tools\build.pl"
}

# Version details for Setup.cs and the manifest
$gen = Join-Path ([IO.Path]::GetTempPath()) ('ff98setup-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $gen | Out-Null
[IO.File]::WriteAllText("$gen\BuildInfo.cs", "static class BuildInfo { public const string Version = `"$version`"; public const string FileVersion = `"$fileVersion`"; }")
[IO.File]::WriteAllText("$gen\app.manifest", [IO.File]::ReadAllText("$here\app.manifest").Replace('version="0.0.0.0"', "version=`"$fileVersion`""))

$cscArgs = @('/nologo', '/target:winexe', '/platform:anycpu', '/optimize+',
             "/out:$out", "/win32icon:$here\festive.ico", "/win32manifest:$gen\app.manifest",
             '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll',
             "/resource:$here\welcome.txt,welcome.txt", "/resource:$here\logo.bmp,logo.bmp")
foreach ($name in $payload.Keys) {
    if (-not (Test-Path -LiteralPath $payload[$name])) { throw "Missing $($payload[$name])" }
    $cscArgs += "/resource:$($payload[$name]),file:$name"
}
if ($TestOut) { $cscArgs += '/define:TESTBUILD' }
$cscArgs += "$here\Setup.cs", "$gen\BuildInfo.cs"

try {
    & $csc @cscArgs
    if ($LASTEXITCODE -ne 0) { throw "csc failed ($LASTEXITCODE)" }
} finally { Remove-Item -LiteralPath $gen -Recurse -Force -ErrorAction SilentlyContinue }
Get-Item -LiteralPath $out | Select-Object Name, Length
