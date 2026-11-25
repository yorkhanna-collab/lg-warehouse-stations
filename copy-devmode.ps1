# Copy one queue's full DEVMODE (page size AND the driver's private settings: speed, darkness, media) onto another queue of the SAME driver.
# Sets the global default (level 8) and the per-user default (level 9), so it has to run in the desktop session:
#   powershell -File C:\LG\run-interactive.ps1 -Script C:\LG\copy-devmode.ps1 -Log C:\LG\copydm.log -ScriptArgs '-From ""<old queue>"" -To ""<new queue>""'
# Why: a queue added with Add-Printer starts on the driver defaults (3x2 page, its own speed/darkness), not on what the station prints with.
param([string]$Out, [string]$From, [string]$To)
$o = New-Object System.Collections.ArrayList
function Wr($s){ [void]$o.Add([string]$s); $o | Set-Content -Encoding UTF8 $Out }
try {
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public class DmCopy {
  [StructLayout(LayoutKind.Sequential)] public struct PRINTER_DEFAULTS { public IntPtr pDatatype; public IntPtr pDevMode; public int DesiredAccess; }
  [DllImport("winspool.drv", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool OpenPrinterW(string n, out IntPtr h, ref PRINTER_DEFAULTS d);
  [DllImport("winspool.drv", SetLastError=true)] static extern bool ClosePrinter(IntPtr h);
  [DllImport("winspool.drv", CharSet=CharSet.Unicode, SetLastError=true)] static extern int DocumentPropertiesW(IntPtr hwnd, IntPtr h, string n, IntPtr outDm, IntPtr inDm, int mode);
  [DllImport("winspool.drv", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool SetPrinterW(IntPtr h, int level, IntPtr info, int cmd);
  public static string Copy(string from, string to) {
    var pu = new PRINTER_DEFAULTS(); pu.DesiredAccess = 0x00000008;
    IntPtr hs; if (!OpenPrinterW(from, out hs, ref pu)) return "OPENFAIL source " + Marshal.GetLastWin32Error();
    int ss = DocumentPropertiesW(IntPtr.Zero, hs, from, IntPtr.Zero, IntPtr.Zero, 0);
    IntPtr src = Marshal.AllocHGlobal(ss); DocumentPropertiesW(IntPtr.Zero, hs, from, src, IntPtr.Zero, 2); ClosePrinter(hs);
    var pa = new PRINTER_DEFAULTS(); pa.DesiredAccess = 0x000F000C;
    IntPtr hd; if (!OpenPrinterW(to, out hd, ref pa)) return "OPENFAIL target " + Marshal.GetLastWin32Error();
    int ds = DocumentPropertiesW(IntPtr.Zero, hd, to, IntPtr.Zero, IntPtr.Zero, 0);
    if (ds != ss) { ClosePrinter(hd); return "SIZE MISMATCH source " + ss + " target " + ds + " (different driver build?) - nothing changed"; }
    // dmDeviceName = first 32 WCHARs: write the target's own name there
    for (int i = 0; i < 64; i++) Marshal.WriteByte(src, i, 0);
    char[] nm = to.ToCharArray(); for (int i = 0; i < nm.Length && i < 31; i++) Marshal.WriteInt16(src, i * 2, (short)nm[i]);
    IntPtr nxt = Marshal.AllocHGlobal(ds);
    int r = DocumentPropertiesW(IntPtr.Zero, hd, to, nxt, src, 2 | 8);
    IntPtr info = Marshal.AllocHGlobal(IntPtr.Size); Marshal.WriteIntPtr(info, nxt);
    bool g = SetPrinterW(hd, 8, info, 0); int ge = Marshal.GetLastWin32Error();
    bool u = SetPrinterW(hd, 9, info, 0); int ue = Marshal.GetLastWin32Error();
    string res = "bytes=" + ds + " driver rc=" + r + " page=" + Marshal.ReadInt16(nxt, 82) + "x" + Marshal.ReadInt16(nxt, 80) + " global=" + g + (g ? "" : "(" + ge + ")") + " user=" + u + (u ? "" : "(" + ue + ")");
    Marshal.FreeHGlobal(info); Marshal.FreeHGlobal(src); Marshal.FreeHGlobal(nxt); ClosePrinter(hd);
    return res;
  }
}
"@
  Wr ("start " + (Get-Date -Format s) + " session=" + [Diagnostics.Process]::GetCurrentProcess().SessionId + " from=" + $From + " to=" + $To)
  Wr ("copy: " + [DmCopy]::Copy($From, $To))
  if ((Get-ItemProperty 'HKCU:\Printers\DevModes2' -ErrorAction SilentlyContinue).$To) { Remove-ItemProperty 'HKCU:\Printers\DevModes2' -Name $To; Wr 'removed stale HKCU DevModes2 entry' }
  $a = (Get-ItemProperty 'HKCU:\Printers\DevModePerUser').$From; $b = (Get-ItemProperty 'HKCU:\Printers\DevModePerUser').$To
  if ($a -and $b) { $d = 0; for ($i = 64; $i -lt [Math]::Min($a.Length,$b.Length); $i++) { if ($a[$i] -ne $b[$i]) { $d++ } }; Wr ("per-user compare past the name field: source {0} bytes, target {1} bytes, {2} differing" -f $a.Length, $b.Length, $d) } else { Wr "per-user compare: one side missing (source=$([bool]$a) target=$([bool]$b))" }
  Wr ("read: " + (& C:\LG\devmode-read.ps1 -Printer $To | Out-String).Trim())
} catch { Wr ("ERROR: " + $_.Exception.Message) }
Wr "END"
