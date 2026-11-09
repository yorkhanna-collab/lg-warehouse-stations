#!/usr/bin/env python3
"""4x6 label PDF -> raw ZPL for the 300 dpi ZD420 (1200x1800). Rotated 180 degrees (York 2026-11-04:
"flip it 180 degrees when u print them" - the station-3 Zebra feeds so an unrotated label comes out upside down).
Usage: tools-pdf2zpl.py label.pdf out.zpl [--no-rotate] [--first N] [--last M]
Multi-page PDFs (PirateShip batch downloads) become one ^XA..^XZ block per page in the same .zpl (fixed 2026-11-08:
the old -singlefile call silently printed only page 1 of a 19-label batch).
"""
import sys, subprocess, tempfile, os
from PIL import Image
pdf, out = sys.argv[1], sys.argv[2]
rotate = "--no-rotate" not in sys.argv
def opt(name):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None
tmp = tempfile.mkdtemp()
cmd = ["pdftoppm", "-r", "300", "-png", "-mono"]
if opt("--first"): cmd += ["-f", opt("--first")]
if opt("--last"): cmd += ["-l", opt("--last")]
subprocess.run(cmd + [pdf, os.path.join(tmp, "p")], check=True)
pages = sorted(f for f in os.listdir(tmp) if f.endswith(".png"))
if not pages: sys.exit("no pages rendered")
W, H = 1200, 1800
blocks = []
for f in pages:
    im = Image.open(os.path.join(tmp, f)).convert("1")
    canvas = Image.new("1", (W, H), 1); canvas.paste(im, (0, 0))
    if rotate: canvas = canvas.rotate(180)
    inv = bytes(b ^ 0xFF for b in canvas.tobytes())  # PIL 1=white, ZPL ^GFA 1=black
    blocks.append(f"^XA^PW{W}^LL{H}^LH0,0^FO0,0^GFA,{len(inv)},{len(inv)},150,{inv.hex().upper()}^FS^PQ1^XZ")
zpl = "\n".join(blocks)
open(out, "w").write(zpl); print(out, len(pages), "label(s)", len(zpl), "bytes", "rotated" if rotate else "unrotated")
