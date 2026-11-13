# Run a script as SYSTEM, detached from the SSH session, output to a log. Usage: run-detached.ps1 -Name X -File C:\LG\x.ps1
param([string]$Name,[string]$File,[string]$ScriptArgs='')
$log = "C:\LG\$Name.log"; Remove-Item $log -ErrorAction SilentlyContinue
$cmd = "-NoProfile -ExecutionPolicy Bypass -Command `"& '$File' $ScriptArgs *> '$log'; Add-Content '$log' 'END-OF-RUN'`""
$act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $cmd
$pri = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 1)
Register-ScheduledTask -TaskName "LG-$Name" -Action $act -Principal $pri -Settings $set -Force | Out-Null
Start-ScheduledTask -TaskName "LG-$Name"
"started LG-$Name -> $log"
