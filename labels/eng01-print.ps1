# Print the ENG-01 sublocation sign (4x6, raw ZPL) on station 4's shipping Zebra. Runs ON the station.
$zpl = Get-Content -Raw -Path 'C:\LG\eng01-label.zpl'
$r = & 'C:\LG\send-zpl.ps1' -Printer 'ZD420 STATION 4' -Zpl $zpl
$line = "{0} eng01-label {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $r
Add-Content -Path C:\LG\print-eng01.log -Value $line
$line
