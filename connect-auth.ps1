# Is ShipStation Connect on this PC still signed in? Prints one line: "CONNECT signedin|signedout|notrunning|unknown <detail>".
# Why: on 2026-11-23 station 4's Connect had been signed out for days ("Workstation auth lost", reason noRefreshToken). The app keeps
# running and the tray icon looks normal, but ShipStation shows the workstation with "No Printers connected" and every label sent to it
# goes nowhere. ~/bin/fleet-scan runs this over SSH on each label station. Fix when signedout: tools-remote-gui (STATUS 2026-11-23).
$dir = Join-Path $env:APPDATA 'ShipStation Connect\logs'
if (-not (Get-Process 'ShipStation Connect' -ErrorAction SilentlyContinue)) { 'CONNECT notrunning'; return }
$last = $null
foreach ($f in (Get-ChildItem $dir -Filter 'client_2*.log' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 6)) {
  $hits = @(Select-String -Path $f.FullName -Pattern 'Workstation auth lost|subscription_succeeded|Broadcasting devices|The document printed successfully' -ErrorAction SilentlyContinue)
  if ($hits.Count) { $last = $hits[-1]; $file = $f.Name; break }
}
if (-not $last) { 'CONNECT unknown no auth marker in the 6 newest logs'; return }
if ($last.Line -match 'Workstation auth lost') { "CONNECT signedout $file" } else { "CONNECT signedin $file" }
