param([string]$f, [string]$Station = '3')
# Station 4's shipping Zebra has its own queue name (renamed 11/25); station 3 keeps the driver default.
$q = if ($Station -eq '4') { 'ZD420 STATION 4' } else { 'ZDesigner ZD420-300dpi ZPL' }
$zpl = Get-Content -Raw -Path $f
$r = & 'C:\LG\send-zpl.ps1' -Printer $q -Zpl $zpl
$line = "{0} {1} {2}" -f (Get-Date -Format HH:mm:ss), $f, $r
Add-Content -Path C:\LG\print-one.log -Value $line
$line
