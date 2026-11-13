# Realtek Wi-Fi: stop Windows powering the adapter down (the SSH/RDP stall cause on station 3 too).
$a = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' -and ($_.Name -eq 'Wi-Fi' -or $_.InterfaceDescription -match '802\.11|Wireless') } | Select-Object -First 1
if (-not $a) { 'NO WIFI ADAPTER FOUND'; exit 1 }
"adapter $($a.Name) / $($a.InterfaceDescription) / $($a.PnPDeviceID)"
$cls = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'
Get-ChildItem $cls -ErrorAction SilentlyContinue | ForEach-Object {
  $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
  if ($p.NetCfgInstanceId -eq $a.InterfaceGuid) {
    "class key $($_.PSChildName): PnPCapabilities was $($p.PnPCapabilities)"
    Set-ItemProperty $_.PSPath PnPCapabilities 24 -Type DWord
    foreach ($k in $p.PSObject.Properties.Name | Where-Object { $_ -match 'PowerSav|PSMode|EnablePS|LeisurePS|InactivePS|ASPM|RegROAMSensitiveLevel' }) { "  $k = $($p.$k)" }
  }
}
Get-NetAdapterAdvancedProperty -Name $a.Name | Select-Object DisplayName,DisplayValue,RegistryKeyword,RegistryValue | Format-Table -AutoSize | Out-String -Width 200
"restarting adapter"; Restart-NetAdapter -Name $a.Name -Confirm:$false; Start-Sleep 12
(Get-NetAdapter -Name $a.Name | Select-Object Name,Status,LinkSpeed | Format-List | Out-String).Trim()
"wifi back: " + ((netsh wlan show interfaces | Select-String "^\s+SSID|Signal") -join " | ")
