#!/bin/zsh
# Print one or more 4x6 label PDFs on lg-station-3's ZD420 (raw ZPL, rotated 180). Usage: tools-print-labels-station3.sh a.pdf [b.pdf ...]
# ONE JOB PER LABEL (11/09): a 9-label PDF sent as one 4.8 MB RAW job printed only labels 1-2, and the ssh never returned its "sent" line.
# Each page is its own .zpl + its own capped ssh; the station logs every send to C:\LG\print-one.log, and the spooler counter
# (qcount.ps1) is read before and after, so the proof is "totalJobs went up by N" + N log lines, not the ssh output.
# NO Get-Printer / Get-PrintJob anywhere: both hang for minutes over ssh. The Windows ssh shell is PowerShell: no '&' chaining.
# STATION=4 (or tools-print-labels-station4.sh) prints on station 4's own Zebra instead (York 11/30: "next time print on station 4").
# Station 4's Windows user has a space in it, so it is reached through the ssh config alias st4, never user@host.
STATION=${STATION:-3}; D=$(mktemp -d); HERE=${0:a:h}; TAG=$(date +%m%d%H%M%S)
QNAME=ZD420  # station 4 also has a 'ZD420 LEFT' queue, so its counter is read by full queue name
if [[ $STATION == 4 ]]; then QNAME='ZD420 STATION 4'; HOST=st4; SSHO=(-n -F $HERE/tools-remote-gui/ssh.cfg); SCPO=(-q -F $HERE/tools-remote-gui/ssh.cfg)
else HOST=lynci@100.114.213.100; KEY=~/.ssh/id_ed25519_mini; SSHO=(-n -o ConnectTimeout=10 -i $KEY); SCPO=(-q -o ConnectTimeout=10 -i $KEY); fi
FILT='post-quantum|decrypt later|openssh.com/pq|^\*\*\s*$'
cap() { perl -e 'alarm shift; exec @ARGV' "$@"; }
qcount() { cap 40 ssh $SSHO $HOST "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\LG\\qcount.ps1" 2>&1 | grep -v -i -E "$FILT" | grep -F "$QNAME" | grep -o 'totalJobs=[0-9]*' | head -1 | cut -d= -f2; }
n=0
for pdf in "$@"; do
  pages=$(pdfinfo "$pdf" | awk '/^Pages:/{print $2}')
  for p in $(seq 1 $pages); do n=$((n+1)); python3 "$HERE/tools-pdf2zpl.py" "$pdf" "$D/l$TAG-$(printf %03d $n).zpl" --first $p --last $p >/dev/null; done
done
cap 90 scp $SCPO "$D"/l$TAG-*.zpl "$HERE/print-one.ps1" "$HERE/qcount.ps1" "$HERE/send-zpl.ps1" $HOST:C:/LG/ || cap 90 scp $SCPO "$D"/l$TAG-*.zpl "$HERE/print-one.ps1" "$HERE/qcount.ps1" "$HERE/send-zpl.ps1" $HOST:C:/LG/ || { echo "scp to station $STATION FAILED"; exit 1; }
before=$(qcount)
for f in "$D"/l$TAG-*.zpl; do
  cap 45 ssh $SSHO $HOST "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\LG\\print-one.ps1 C:\\LG\\${f:t} $STATION" 2>&1 | grep -v -i -E "$FILT"
  sleep 5
done
after=$(qcount)
logged=$(cap 40 ssh $SSHO $HOST "powershell -NoProfile -Command Get-Content C:\\LG\\print-one.log" 2>&1 | grep -c "l$TAG-.*: sent")
echo "labels=$n logged_sent=$logged spooler_jobs ${before:-?} -> ${after:-?}"
[[ "$logged" == "$n" ]] && echo "OK all $n sent" || { echo "MISMATCH: $logged of $n logged as sent"; exit 2; }
