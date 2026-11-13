# Runs INSIDE the console user's desktop session. Reads C:\LG\steps.txt (one step per line), then screenshots.
# steps: launch|exe|args   activate|title-or-procname   click|x|y   dbl|x|y   rclick|x|y   keys|sendkeys   paste|file   wait|sec
param([string]$Out='C:\LG\act.log')
try {
Add-Type @"
using System; using System.Runtime.InteropServices;
public class U5 { [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
 [DllImport("user32.dll")] public static extern void mouse_event(int f,int dx,int dy,int d,int e);
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }
"@
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
[U5]::SetProcessDPIAware() | Out-Null
$ws = New-Object -ComObject WScript.Shell
function Log($m){ Add-Content $Out ("{0:HH:mm:ss} {1}" -f (Get-Date),$m) }
foreach ($line in (Get-Content C:\LG\steps.txt)) {
  if (-not $line.Trim()) { continue }
  $f = $line.Split('|'); $op=$f[0]
  switch ($op) {
    'launch'   { if ($f.Count -gt 2 -and $f[2]) { Start-Process -FilePath $f[1] -ArgumentList $f[2] } else { Start-Process -FilePath $f[1] }; Log "launch $($f[1])" }
    'activate' { $ok=$ws.AppActivate($f[1]); if (-not $ok) { $p=Get-Process $f[1] -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1; if ($p) { [U5]::ShowWindow($p.MainWindowHandle,9) | Out-Null; $ok=[U5]::SetForegroundWindow($p.MainWindowHandle) } }; Log "activate $($f[1]) = $ok"; Start-Sleep -Milliseconds 500 }
    'click'    { [U5]::SetCursorPos([int]$f[1],[int]$f[2]) | Out-Null; Start-Sleep -Milliseconds 200; [U5]::mouse_event(2,0,0,0,0); [U5]::mouse_event(4,0,0,0,0); Log "click $($f[1]),$($f[2])" }
    'dbl'      { [U5]::SetCursorPos([int]$f[1],[int]$f[2]) | Out-Null; Start-Sleep -Milliseconds 200; [U5]::mouse_event(2,0,0,0,0); [U5]::mouse_event(4,0,0,0,0); Start-Sleep -Milliseconds 110; [U5]::mouse_event(2,0,0,0,0); [U5]::mouse_event(4,0,0,0,0); Log "dbl $($f[1]),$($f[2])" }
    'rclick'   { [U5]::SetCursorPos([int]$f[1],[int]$f[2]) | Out-Null; Start-Sleep -Milliseconds 200; [U5]::mouse_event(8,0,0,0,0); [U5]::mouse_event(16,0,0,0,0); Log "rclick $($f[1]),$($f[2])" }
    'keys'     { [System.Windows.Forms.SendKeys]::SendWait($f[1]); Log "keys $($f[1])" }
    'paste'    { $t=(Get-Content $f[1] -Raw).Trim(); [System.Windows.Forms.Clipboard]::SetText($t); Start-Sleep -Milliseconds 200; [System.Windows.Forms.SendKeys]::SendWait('^v'); Start-Sleep -Milliseconds 300; [System.Windows.Forms.Clipboard]::Clear(); Log "paste from $($f[1]) ($($t.Length) chars)" }
    'wait'     { Start-Sleep -Seconds ([double]$f[1]) }
  }
  Start-Sleep -Milliseconds 350
}
Start-Sleep -Milliseconds 700
$b=[System.Windows.Forms.SystemInformation]::VirtualScreen
$bmp=New-Object System.Drawing.Bitmap $b.Width,$b.Height
$g=[System.Drawing.Graphics]::FromImage($bmp); $g.CopyFromScreen($b.Left,$b.Top,0,0,$bmp.Size); $g.Dispose()
$bmp.Save('C:\LG\shot.png',[System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
Log ("shot {0}x{1}" -f $b.Width,$b.Height)
Get-Process | Where-Object { $_.MainWindowTitle } | ForEach-Object { Add-Content $Out ("  win: {0} [{1}] {2}" -f $_.Name,$_.Id,$_.MainWindowTitle) }
} catch { Add-Content $Out ("ERR " + $_.Exception.Message) }
Add-Content $Out 'END'
