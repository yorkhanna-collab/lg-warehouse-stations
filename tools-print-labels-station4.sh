#!/bin/zsh
# Print 4x6 label PDFs on station 4's Zebra (queue "ZD420 STATION 4"). DEFAULT for session-bought labels since York 11/30.
# Same one-job-per-label script as station 3, pointed at station 4.
STATION=4 exec ${0:a:h}/tools-print-labels-station3.sh "$@"
