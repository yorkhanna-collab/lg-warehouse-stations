#!/bin/bash
# usage: [HOST=st4] ui.sh <stepsfile> [wait]  -> runs the steps ONCE on that station's desktop (default st5), pulls the screenshot to shot.png
S="$(cd "$(dirname "$0")" && pwd)"
cap() { "$@" & P=$!; ( sleep ${CAP:-80}; kill $P 2>/dev/null ) & W=$!; wait $P; R=$?; kill $W 2>/dev/null; wait $W 2>/dev/null; return $R; }
ok=0; for i in 1 2 3 4; do cap scp -q -F "$S/ssh.cfg" "$1" ${HOST:-st5}:C:/LG/steps.txt </dev/null && { ok=1; break; }; sleep 5; done
[ $ok = 1 ] || { echo "UPLOAD FAILED - steps not run"; exit 1; }
cap ssh -n -F "$S/ssh.cfg" ${HOST:-st5} "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\LG\\ui5.ps1 -Wait ${2:-45}" > "$S/ui.out" 2>&1
# if the session dropped mid-run the steps still ran on the laptop: fetch the log instead of re-running them
if ! grep -q "^END" "$S/ui.out"; then sleep 6; for i in 1 2 3; do cap ssh -n -F "$S/ssh.cfg" ${HOST:-st5} "Get-Content C:\\LG\\act.log" > "$S/ui.out" 2>&1 && break; sleep 5; done; fi
grep -v -E "win: (msedge|TextInputHost|RtlS5Wake|WindowsTerminal|powershell|ShipStation)" "$S/ui.out" | tr -d '\r'
rm -f "$S/shot.png"; for i in 1 2 3 4; do cap scp -q -F "$S/ssh.cfg" ${HOST:-st5}:C:/LG/shot.png "$S/shot.png" </dev/null && break; sleep 5; done
ls -la "$S/shot.png" 2>&1 | awk '{print $5, $6, $7, $8}'
