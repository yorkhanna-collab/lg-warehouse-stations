#!/bin/bash
# push.sh <remote-dir> <file>...  : copy files to station 5 one at a time, retrying each (its Wi-Fi drops long transfers)
S="$(cd "$(dirname "$0")" && pwd)"
cap() { "$@" & P=$!; ( sleep ${CAP:-60}; kill $P 2>/dev/null ) & W=$!; wait $P; R=$?; kill $W 2>/dev/null; wait $W 2>/dev/null; return $R; }
dest="$1"; shift; fail=0
for f in "$@"; do
  ok=0
  for i in 1 2 3 4 5 6; do
    if cap scp -q -F "$S/ssh.cfg" "$f" "st5:$dest/" </dev/null 2>/dev/null; then ok=1; break; fi
    sleep 4
  done
  [ $ok = 1 ] || { echo "FAILED $f"; fail=1; }
done
echo "pushed $# file(s), fail=$fail"
exit $fail
