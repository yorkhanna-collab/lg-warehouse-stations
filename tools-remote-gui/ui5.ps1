# Over SSH: run C:\LG\act.ps1 in the console user's desktop session (non-elevated, like the person at the keyboard), wait for END, print the log.
param([int]$Wait=60,[string]$User=((Get-CimInstance Win32_ComputerSystem).UserName -split '\\')[-1])
$log='C:\LG\act.log'; Remove-Item $log,C:\LG\shot.png -ErrorAction SilentlyContinue
$a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\LG\act.ps1'
$p = New-ScheduledTaskPrincipal -UserId $User -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName 'LG-UI5' -Action $a -Principal $p -Force | Out-Null
Start-ScheduledTask -TaskName 'LG-UI5'
$t=0; while ($t -lt $Wait) { Start-Sleep 1; $t++; if ((Test-Path $log) -and (Select-String -Path $log -Pattern '^END' -Quiet)) { break } }
Unregister-ScheduledTask -TaskName 'LG-UI5' -Confirm:$false
if (Test-Path $log) { Get-Content $log } else { "NO LOG after $Wait s (LastTaskResult / nobody signed in?)" }
