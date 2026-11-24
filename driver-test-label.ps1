# Print ONE test label through the ZDesigner DRIVER (GDI), the same path Chrome uses, from the desktop session:
#   powershell -File C:\LG\run-interactive.ps1 -Script C:\LG\driver-test-label.ps1 -Log C:\LG\driver-test.log
# A raw-ZPL test (send-zpl.ps1) proves the cable and the share only. It skips the two things that broke station 4 on 11/12:
# the per-user page size and the driver's per-job ^MTT. After it runs, read the printer (zebra-status.ps1): errors 0, direct thermal.
param([string]$Out, [string]$Printer = 'ZD420 LEFT', [string]$Line = 'UPC printer test')
$o = New-Object System.Collections.ArrayList
function W($s){ [void]$o.Add([string]$s); $o | Set-Content -Encoding UTF8 $Out }
try {
  W ("start " + (Get-Date -Format s) + " session=" + [Diagnostics.Process]::GetCurrentProcess().SessionId)
  W ("read: " + (& C:\LG\devmode-read.ps1 -Printer $Printer | Out-String).Trim())
  $v=(Get-ItemProperty 'HKCU:\Printers\DevModePerUser' -ErrorAction SilentlyContinue).$Printer; if ($v) { W ("HKCU DevModePerUser len=" + [BitConverter]::ToInt16($v,80) + " wid=" + [BitConverter]::ToInt16($v,82)) } else { W 'HKCU DevModePerUser: none (global default applies)' }
  Add-Type -AssemblyName System.Drawing
  $pd = New-Object System.Drawing.Printing.PrintDocument
  $pd.PrinterSettings.PrinterName = $Printer
  $pd.DocumentName = 'LG driver test label'
  $ps = $pd.DefaultPageSettings
  W ("driver default paper: " + $ps.PaperSize.PaperName + " " + $ps.PaperSize.Width + "x" + $ps.PaperSize.Height + " (1/100 in) landscape=" + $ps.Landscape + " valid=" + $pd.PrinterSettings.IsValid)
  $pd.PrintController = New-Object System.Drawing.Printing.StandardPrintController
  $stamp = Get-Date -Format 'MM/dd HH:mm'
  $pd.add_PrintPage({ param($s,$e)
    $g=$e.Graphics; $b=$e.PageBounds
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::Black),2
    $g.DrawRectangle($pen, 6, 6, $b.Width-12, $b.Height-12)
    $f1 = New-Object System.Drawing.Font 'Arial',14,([System.Drawing.FontStyle]::Bold)
    $f2 = New-Object System.Drawing.Font 'Arial',9
    $g.DrawString(($env:COMPUTERNAME + ' OK'), $f1, [System.Drawing.Brushes]::Black, 14, 14)
    $g.DrawString("$Line  $stamp", $f2, [System.Drawing.Brushes]::Black, 14, 46)
    $g.DrawString('one label, box fits the edge', $f2, [System.Drawing.Brushes]::Black, 14, 64)
    $e.HasMorePages = $false })
  $pd.Print()
  W "printed: sent to spooler"
} catch { W ("ERROR: " + $_.Exception.Message) }
W "END"
