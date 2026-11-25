# For run-interactive.ps1: seconds since the last keyboard/mouse input at the console, and the window in front.
param([string]$Out)
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public class IdleRd { [StructLayout(LayoutKind.Sequential)] public struct LII { public uint cb; public uint t; }
 [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LII l);
 [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
 public static int Sec() { LII l = new LII(); l.cb = 8; GetLastInputInfo(ref l); return (int)(((uint)Environment.TickCount - l.t) / 1000); }
 public static string Front() { var s = new StringBuilder(300); GetWindowText(GetForegroundWindow(), s, 300); return s.ToString(); } }
"@
$l = @("idle_seconds=" + [IdleRd]::Sec(), "front=" + [IdleRd]::Front())
Get-Process | Where-Object { $_.MainWindowTitle } | ForEach-Object { $l += ('win: {0} [{1}] {2}' -f $_.Name,$_.Id,$_.MainWindowTitle) }
$l += 'END'; $l | Set-Content -Encoding UTF8 $Out
