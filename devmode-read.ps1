param([string]$Printer)
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public class PaperRead {
  [StructLayout(LayoutKind.Sequential)] public struct PRINTER_DEFAULTS { public IntPtr pDatatype; public IntPtr pDevMode; public int DesiredAccess; }
  [DllImport("winspool.drv", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool OpenPrinterW(string n, out IntPtr h, ref PRINTER_DEFAULTS d);
  [DllImport("winspool.drv", SetLastError=true)] static extern bool ClosePrinter(IntPtr h);
  [DllImport("winspool.drv", CharSet=CharSet.Unicode, SetLastError=true)] static extern int DocumentPropertiesW(IntPtr hwnd, IntPtr h, string n, IntPtr outDm, IntPtr inDm, int mode);
  public static string Get(string name) {
    var pd = new PRINTER_DEFAULTS(); pd.DesiredAccess = 0x00000008; // PRINTER_ACCESS_USE
    IntPtr h; if (!OpenPrinterW(name, out h, ref pd)) return "OPENFAIL " + Marshal.GetLastWin32Error();
    int sz = DocumentPropertiesW(IntPtr.Zero, h, name, IntPtr.Zero, IntPtr.Zero, 0);
    IntPtr cur = Marshal.AllocHGlobal(sz); DocumentPropertiesW(IntPtr.Zero, h, name, cur, IntPtr.Zero, 2);
    short size = Marshal.ReadInt16(cur, 78); short len = Marshal.ReadInt16(cur, 80); short wid = Marshal.ReadInt16(cur, 82); short orient = Marshal.ReadInt16(cur, 76); short scale = Marshal.ReadInt16(cur, 84);
    Marshal.FreeHGlobal(cur); ClosePrinter(h);
    return string.Format("{0}: paperSize={1} width={2}/10mm ({3:F2}in) length={4}/10mm ({5:F2}in) orient={6} scale={7}", name, size, wid, wid/254.0, len, len/254.0, orient, scale);
  }
}
"@
[PaperRead]::Get($Printer)
# From an SSH logon DocumentProperties returns the GLOBAL default. What the packer's desktop apps (Chrome) use is the per-user one below;
# if the two differ, the per-user value wins for every real print. Fix it with set-label-size.ps1 run through run-interactive.ps1.
$v = (Get-ItemProperty 'HKCU:\Printers\DevModePerUser' -ErrorAction SilentlyContinue).$Printer
if ($v) { "{0}: PER-USER (HKCU DevModePerUser) width={1}/10mm ({2:F2}in) length={3}/10mm ({4:F2}in)" -f $Printer, [BitConverter]::ToInt16($v,82), ([BitConverter]::ToInt16($v,82)/254.0), [BitConverter]::ToInt16($v,80), ([BitConverter]::ToInt16($v,80)/254.0) } else { "${Printer}: no per-user DEVMODE (global default applies)" }
