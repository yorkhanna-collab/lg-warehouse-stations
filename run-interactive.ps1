# Run a script INSIDE the logged-on user's desktop session from an SSH logon, wait for it, print its log.
# Why: an SSH logon cannot touch the per-user printer default (SetPrinter level 9 = error 50), the credential vault (cmdkey),
# or a UNC printer port's stored credential. Anything a packer's Chrome would see has to be read or changed from the desktop.
# The target script must take -Out <logfile>, write its lines there and finish with a line "END".
# Works only while that user is signed in at the console (check quser). The task is removed afterwards.
# -ScriptArgs = extra arguments for the target script, e.g. -ScriptArgs '-Printer "ZDesigner ZD420-300dpi ZPL" -W 1016 -L 1524' (quote names with spaces).
param([string]$Script, [string]$Log, [string]$Task = 'LG-ONESHOT', [int]$Wait = 40, [string]$ScriptArgs = '')
Remove-Item $Log -ErrorAction SilentlyContinue
$a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Script`" -Out `"$Log`" $ScriptArgs"
$p = New-ScheduledTaskPrincipal -UserId (whoami) -LogonType Interactive -RunLevel Highest
Register-ScheduledTask -TaskName $Task -Action $a -Principal $p -Force | Out-Null
Start-ScheduledTask -TaskName $Task
$t = 0; while ($t -lt $Wait) { Start-Sleep 1; $t++; if ((Test-Path $Log) -and (Select-String -Path $Log -Pattern '^END' -Quiet)) { break } }
Unregister-ScheduledTask -TaskName $Task -Confirm:$false
if (Test-Path $Log) { Get-Content $Log } else { "NO LOG after $Wait s (nobody signed in at the console? check quser)" }
