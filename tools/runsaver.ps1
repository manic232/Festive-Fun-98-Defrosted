param([string]$Exe, [string]$OutPrefix, [int]$Seconds = 8, [int]$Every = 3, [string]$Arg = "/s", [double]$Scale = 0.5)
# Runs a screensaver for a while, saving scaled-down full-screen captures, then kills it.
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
$psi = New-Object System.Diagnostics.ProcessStartInfo; $psi.FileName = $Exe; $psi.Arguments = $Arg; $psi.UseShellExecute = $false; $psi.WorkingDirectory = Split-Path $Exe
$p = [System.Diagnostics.Process]::Start($psi); "pid $($p.Id)"
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
for ($i = 1; $i -le $Seconds; $i++) {
  Start-Sleep 1
  $p.Refresh(); if ($p.HasExited) { "exited after ${i}s code=$($p.ExitCode)"; break }
  if ($i % $Every -eq 0) {
    $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height; $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.X, $b.Y, 0, 0, $bmp.Size)
    $w=[int]($b.Width*$Scale); $h=[int]($b.Height*$Scale); $sm = New-Object System.Drawing.Bitmap $w,$h; $g2=[System.Drawing.Graphics]::FromImage($sm); $g2.DrawImage($bmp,0,0,$w,$h)
    $sm.Save(("{0}-{1:D3}.png" -f $OutPrefix,$i)); $g.Dispose(); $g2.Dispose(); $bmp.Dispose(); $sm.Dispose()
  }
}
if (-not $p.HasExited) { $p.Kill(); "killed" }
