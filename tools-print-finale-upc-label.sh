#!/bin/zsh
# Print a Finale "Print Product ID Label" (2x1 Code 128 product-ID label) on the UPC Zebra (ZD420 LEFT, lg-station-1).
# Usage: tools-print-finale-upc-label.sh <Finale product ID / SKU> [copies]
# 1) on the mini: finale-hygiene oneoff/upc-label-2026-11-08/capture2.mjs (= tools-finale-product-id-label.mjs here) logs in with the
#    nightly job's session, opens the product, clicks Print Product ID Label -> qty 1 -> Print PDF, saves label.pdf (144x72 pt = 2x1 in)
# 2) here: pdftoppm 300 dpi -> 600x300 mono -> ^GFA ZPL (no rotation: this printer feeds right-side up)
# 3) scp to C:\LG and send RAW through the "ZD420 LEFT" queue IN-PROCESS (& send-zpl.ps1): a nested powershell -File with the 45 KB
#    -Zpl argument exceeds the command-line limit and silently prints nothing.
set -e
SKU="$1"; COUNT="${2:-1}"; [ -n "$SKU" ] || { echo "usage: $0 <productId> [copies]"; exit 1; }
D=$(mktemp -d); HERE=${0:a:h}; HOST="Lakeside T-Mobile@100.70.246.71"; KEY=~/.ssh/id_ed25519_mini
ENC=${SKU// /%20}   # a product ID with a space (STAGGJR 22B) only opens URL-encoded (11/13)
ssh -n mini "export PATH=/opt/homebrew/bin:\$PATH; cd ~/projects/finale-hygiene && rm -f oneoff/upc-label-2026-11-08/label.pdf && node oneoff/upc-label-2026-11-08/capture2.mjs '$ENC' 2>&1 | grep -E 'PDF saved|LOGIN WALL'"
scp -q mini:~/projects/finale-hygiene/oneoff/upc-label-2026-11-08/label.pdf "$D/label.pdf"
pdftoppm -r 300 -png -singlefile "$D/label.pdf" "$D/label"; echo "label png: $D/label.png"
python3 - "$D/label.png" "$D/label.zpl" <<'PY'
import sys; from PIL import Image
im = Image.open(sys.argv[1]).convert('L').resize((600, 300)); bw = im.point(lambda p: 255 if p > 160 else 0, '1')
inv = bytes(b ^ 0xFF for b in bw.tobytes())
open(sys.argv[2], 'w').write(f"^XA^PW600^LL300^LH0,0^FO0,0^GFA,{len(inv)},{len(inv)},75,{inv.hex().upper()}^FS^PQ1^XZ")
PY
scp -q -i $KEY "$D/label.zpl" "$HOST:C:/LG/finale-label.zpl"
scp -q -i $KEY "$HERE/send-zpl.ps1" "$HERE/print-finale-label.ps1" "$HOST:C:/LG/" 2>/dev/null || true
# -File + a station-side script: the old inline -Command with \"ZD420 LEFT\" died in the parser ("string is missing the terminator", 11/13).
ssh -n -i $KEY "$HOST" "powershell -NoProfile -ExecutionPolicy Bypass -File C:\\LG\\print-finale-label.ps1 -n $COUNT" 2>&1 | grep -v -i "post-quantum\|decrypt later\|openssh.com/pq"
