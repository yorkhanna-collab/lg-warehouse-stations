# Send one Finale Product ID label (raw ZPL file) to the UPC Zebra, N copies, one RAW job per copy.
# Runs ON the station (C:\LG). Called with -File so no quoting passes through ssh/cmd.
param([string]$f = 'C:\LG\finale-label.zpl', [int]$n = 1, [string]$Printer = 'ZD420 LEFT')
$zpl = Get-Content -Raw -Path $f
for ($i = 1; $i -le $n; $i++) {
  $r = & 'C:\LG\send-zpl.ps1' -Printer $Printer -Zpl $zpl
  $line = "{0} {1} copy {2}/{3} {4}" -f (Get-Date -Format HH:mm:ss), $f, $i, $n, $r
  Add-Content -Path C:\LG\print-finale-label.log -Value $line
  $line
}
