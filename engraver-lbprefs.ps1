# Lay the Ruida KT332N LightBurn profile (copied from the ThinkPad) into the console user's profile. Admin over SSH.
param([string]$User)
$ErrorActionPreference='Stop'
if (-not $User) { $User = ((Get-CimInstance Win32_ComputerSystem).UserName -split '\\')[-1] }
$prof = (Get-CimInstance Win32_UserProfile | Where-Object { $_.LocalPath -like "*\$User" } | Select-Object -First 1).LocalPath
if (-not $prof) { throw "no profile for $User" }
$dir = Join-Path $prof 'AppData\Local\LightBurn'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$dst = Join-Path $dir 'prefs.ini'
if (Test-Path $dst) { Copy-Item $dst "$dst.before-lg-$(Get-Date -Format yyyyMMdd-HHmmss)" }
$j = Get-Content C:\LG\lb-prefs.ini -Raw | ConvertFrom-Json
$desk = ($prof -replace '\\','/') + '/Desktop'
$j.AutoCheckForUpdates = $false
foreach ($k in 'LastProjectPath','LastImportPath','LastExportPath') { if ($j.PSObject.Properties[$k]) { $j.$k = 'C:/LG/engraving' } }
if ($j.PSObject.Properties['RecentFiles']) { $j.RecentFiles = @() }
foreach ($d in $j.DeviceList) { if ($d.Settings.PSObject.Properties['LastMachineFilePath']) { $d.Settings.LastMachineFilePath = $desk } }
$json = $j | ConvertTo-Json -Depth 30
[IO.File]::WriteAllText($dst, $json, (New-Object Text.UTF8Encoding($false)))
icacls $dir /grant "${User}:(OI)(CI)F" /T | Out-Null
"prefs -> $dst ({0} bytes), user $User" -f (Get-Item $dst).Length
"devices: " + (($j.DeviceList | ForEach-Object { "$($_.DisplayName) $($_.Width)x$($_.Height) type $($_.Type)" }) -join '; ')
