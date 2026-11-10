param([string]$f)
$zpl = Get-Content -Raw -Path $f
$r = & 'C:\LG\send-zpl.ps1' -Printer 'ZDesigner ZD420-300dpi ZPL' -Zpl $zpl
$line = "{0} {1} {2}" -f (Get-Date -Format HH:mm:ss), $f, $r
Add-Content -Path C:\LG\print-one.log -Value $line
$line
