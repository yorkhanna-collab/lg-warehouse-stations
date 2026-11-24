# set-label-size.ps1 for run-interactive.ps1: sets the GLOBAL and the PER-USER page default from the desktop session and logs both.
#   powershell -File C:\LG\run-interactive.ps1 -Script C:\LG\set-label-size-interactive.ps1 -Log C:\LG\size.log -ScriptArgs '-Printer ""<queue>"" -W 1016 -L 1524'
# 4x6 = 1016 x 1524, 2x1 = 508 x 254 (tenths of a mm). Also drops a stale HKCU DevModes2 entry, which silently wins for Connect.
param([string]$Out, [string]$Printer, [int]$W = 1016, [int]$L = 1524)
$o = New-Object System.Collections.ArrayList
function Wr($s){ [void]$o.Add([string]$s); $o | Set-Content -Encoding UTF8 $Out }
try {
  Wr ("start " + (Get-Date -Format s) + " session=" + [Diagnostics.Process]::GetCurrentProcess().SessionId + " printer=" + $Printer)
  Wr ("set: " + (& C:\LG\set-label-size.ps1 -Printer $Printer -WidthTenthMm $W -LengthTenthMm $L | Out-String).Trim())
  if ((Get-ItemProperty 'HKCU:\Printers\DevModes2' -ErrorAction SilentlyContinue).$Printer) { Remove-ItemProperty 'HKCU:\Printers\DevModes2' -Name $Printer; Wr 'removed stale HKCU DevModes2 entry' }
  Wr ("read: " + (& C:\LG\devmode-read.ps1 -Printer $Printer | Out-String).Trim())
} catch { Wr ("ERROR: " + $_.Exception.Message) }
Wr "END"
