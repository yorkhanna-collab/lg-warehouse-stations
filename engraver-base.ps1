# Station 5 (engraver laptop) base build. Run as admin over SSH. Safe to re-run.
$ErrorActionPreference='Continue'; $ProgressPreference='SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol=3072
New-Item -ItemType Directory -Force -Path C:\LG\installers,C:\LG\engraving,C:\LG\drivers | Out-Null
function Sec($t){ Write-Output ""; Write-Output "=== $t" }

Sec 'machine'
$cs=Get-CimInstance Win32_ComputerSystem; $os=Get-CimInstance Win32_OperatingSystem
"{0} | {1} {2} | {3} {4} | RAM {5:N0} GB | user {6}" -f $env:COMPUTERNAME,$cs.Manufacturer,$cs.Model,$os.Caption,$os.Version,($cs.TotalPhysicalMemory/1GB),$cs.UserName
quser 2>&1

Sec 'power: never sleep, lid/power button = nothing (AC + battery), no surprise restarts'
$s = ((powercfg /getactivescheme) -split ' ')[3]
foreach($p in 'STANDBYIDLE','HIBERNATEIDLE','HYBRIDSLEEP','UNATTENDSLEEP'){ powercfg /setacvalueindex $s SUB_SLEEP $p 0; powercfg /setdcvalueindex $s SUB_SLEEP $p 0 }
powercfg /setacvalueindex $s SUB_VIDEO VIDEOIDLE 0; powercfg /setdcvalueindex $s SUB_VIDEO VIDEOIDLE 1800
powercfg /setacvalueindex $s SUB_DISK DISKIDLE 0;  powercfg /setdcvalueindex $s SUB_DISK DISKIDLE 0
powercfg /attributes SUB_BUTTONS LIDACTION -ATTRIB_HIDE
foreach($b in 'LIDACTION','PBUTTONACTION','SBUTTONACTION'){ powercfg /setacvalueindex $s SUB_BUTTONS $b 0; powercfg /setdcvalueindex $s SUB_BUTTONS $b 0 }
powercfg /setacvalueindex $s 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setdcvalueindex $s 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setactive $s; powercfg /hibernate off
New-Item -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Force | Out-Null
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' NoAutoRebootWithLoggedOnUsers 1 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' NoAutoUpdate 0 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' AUOptions 3 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' SetActiveHours 1 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' ActiveHoursStart 6 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' ActiveHoursEnd 23 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' DisableAutomaticRestartSignOn 1 -Type DWord -ErrorAction SilentlyContinue
tzutil /s 'Pacific Standard Time'
(powercfg /q $s SUB_BUTTONS LIDACTION | Select-String 'Current') -join ' ; '
(powercfg /q $s SUB_SLEEP STANDBYIDLE | Select-String 'Current') -join ' ; '

Sec 'FTDI driver (Ruida USB)'
if (Test-Path C:\LG\ftdi.tar) {
  tar -xf C:\LG\ftdi.tar -C C:\LG\drivers
  Get-ChildItem C:\LG\drivers -Recurse -Filter *.inf | ForEach-Object { pnputil /add-driver $_.FullName /install | Select-String 'Published|Driver package|already|Failed|oem' }
}
pnputil /enum-drivers | Select-String -Context 0,4 'ftdi' | ForEach-Object { ($_.Line + ' ' + ($_.Context.PostContext -join ' ')) -replace '\s+',' ' }

Sec 'Chrome'
$chrome='C:\Program Files\Google\Chrome\Application\chrome.exe'
if (-not (Test-Path $chrome)) {
  $msi='C:\LG\installers\chrome64.msi'
  Invoke-WebRequest -Uri 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi' -OutFile $msi -UseBasicParsing
  $p = Start-Process msiexec.exe -ArgumentList '/i',$msi,'/qn','/norestart' -Wait -PassThru; "msiexec exit $($p.ExitCode)"
}
if (Test-Path $chrome) { "CHROME " + (Get-Item $chrome).VersionInfo.ProductVersion } else { 'CHROME missing' }

Sec 'LightBurn 2.0.05 (last version inside the license window; do not update)'
$exe='C:\Program Files\LightBurn\LightBurn.exe'
if (-not (Test-Path $exe)) {
  $dst='C:\LG\installers\LightBurn-v2.0.05.exe'
  if (-not (Test-Path $dst) -or (Get-Item $dst).Length -ne 97537520) { Invoke-WebRequest -Uri 'https://release.lightburnsoftware.com/LightBurn/Release/LightBurn-v2.0.05/LightBurn-v2.0.05.exe' -OutFile $dst -UseBasicParsing }
  "installer bytes " + (Get-Item $dst).Length
  $sig = Get-AuthenticodeSignature $dst; "signature " + $sig.Status + ' / ' + $sig.SignerCertificate.Subject
  if ($sig.Status -eq 'Valid' -and $sig.SignerCertificate.Subject -match 'LightBurn Software') {
    $p = Start-Process -FilePath $dst -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/SP-' -Wait -PassThru; "installer exit $($p.ExitCode)"
  } else { 'SIGNATURE NOT VALID: not installing' }
}
if (Test-Path $exe) { "LIGHTBURN " + (Get-Item $exe).VersionInfo.ProductVersion } else { 'LIGHTBURN missing' }

Sec 'done'
Get-Date
