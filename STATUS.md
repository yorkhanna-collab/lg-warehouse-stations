# STATUS — lg-warehouse-stations

**2026-11-23 18:40 PT — station 4 (CALAKM01) has its own shipping Zebra. DONE, a ShipStation label printed on it end to end.**
York: "i just set up a new label zebra printer on station 4 set it up fully. i put 4x6 labels on it."
- **Printer:** used ZD420c `ZD42043-C01W018N` (same model as the other three, no cartridge), serial **50J201007950**, firmware V84.20.23Z, 182,435 in on the odometer. Windows had already made queue **`ZDesigner ZD420-300dpi ZPL`** on **USB005** from the staged driver.
- **Found on the printer (read first, `zebra-status.ps1 -Serial`):** `~HQES 00010001` = media out + paused with labels loaded (sensor never calibrated for this roll), override list EMPTY, darkness 27, speed 3. Fixed over direct USB: `^MT` override added (active yes), `~JA`, `~JC`, `~PS` → errors 0, media ok, label length 1908 dots (the other two measure 1923 / 1927); `print.tone 15.0`, `media.speed 4.0` to match stations 1 and 3; `^JUS`.
- **Windows side:** Zebra EPM + selective suspend off, `pnputil /restart-device`; `PI_StatusCheckType` 5 → 0 (+ stream log `C:\LG\zlog`), spooler restart; page 3x2 → **4x6 global AND per-user** from the desktop session (`run-interactive.ps1` + new `set-label-size-interactive.ps1`), stale `HKCU DevModes2` entry removed. Default printer stays the HP 9130e (slips).
- **Driver proof:** `driver-test-label.ps1` from the desktop session 18:03:37 (event 307, USB005); stream `^PW1200 ^LL1800 ^PR4,4 ~SD15`; printer read after = errors 0, direct thermal.
- **The real gap: ShipStation Connect on this PC was signed out.** `/settings/connect` showed CALAKM01 with "No Printers connected"; the Connect log said `Shell - Workstation auth lost … reason: noRefreshToken` (state "Connecting" since at least 11/21). The app keeps running and the tray icon looks normal. Signed back in with `tools-remote-gui` (now takes `HOST=st4`): restart Connect in the desktop session → its window offers "Log in with browser" → **Edge** opens (Edge is the default browser here and has the yorkhanna3 password saved) → Sign In → 6-digit code from `~/.playwright-google/ss-code.py` (first row = newest) typed into the first box → "Continue to ShipStation Connect". No `ssconnect://` hand-off problem this time. Connect then listed 5 printers, all Shared; same registration `3c2d8930…`.
- **Packer's Chrome (Profile 11) Print To:** every row was "Always Prompt". Set **Label + Return Label → CALAKM01 / ZDesigner ZD420-300dpi ZPL, Packing Slip → CALAKM01 / HP OfficeJet Pro 9130e**; Scan page Printer follows. Method without killing Chrome: build the value in a browser where the DOM can be read (playwright-auth lane, pick the printer under the `workstation-name` span that equals CALAKM01), read `localStorage['v3-f2882640.shipstation.printSettings']`, then on the station focus the ShipStation tab, Ctrl+L, paste the JS from a file, `{HOME}` + type `javascript:`, Enter, reload. Keys are `label` and `packing-slip` (Return Label has no key of its own, it follows `label`). **Never pick by screen position in that dialog: LiquorGeeks and CALAKM01 both list a "ZDesigner ZD420-300dpi ZPL".**
- **End-to-end proof:** label reprint of shipment 340397629 (order 47858, shipped 11/19) from the reference browser with the same Print To value → Connect PDF on CALAKM01 18:33:53 → event 307 job 36 on USB005 18:33:54 → stream `^PW1200 ^LL1800 ^FO8,160` (same geometry as station 3) → printer errors 0, odometer 182,452. **That label is a duplicate: toss it** (so is the "CALAKM01 OK" box label).
- **Also done:** station 1's `ZD420 RIGHT` (50J194903190) override list was empty (the open item from 11/12): `^MT` added with the queue idle, read back `^MT` / direct thermal / errors 0. Every ZD420c in the building now has it. New `connect-auth.ps1` on stations 1-4 prints `CONNECT signedin|signedout|notrunning`; `~/bin/fleet-scan` runs it on every hello and now also checks `lg-station-4` on the tailnet. `run-interactive.ps1` takes `-ScriptArgs`; `driver-test-label.ps1` takes `-Line`.
- **Seen, not touched:** ShipStation lists a second registration for the RIGHT PC, "LiquorGeeks" (`efbd04dc…`, Iker's user, 6 printers, live), next to "LG RIGHT PC" (`031b4946…`, 0 printers, dead). Someone re-activated Connect there. Station 3 prints, so the dead one is clutter: deactivate after hours by exact id, never by position. `LG-PrinterInstall` still retries two absent HP printers every 30 min on station 4; its driver re-add does not reset the status check (read 0 after the 18:10 run).
- **Checklist for the next Zebra on any station:** read the printer (`~HQES`, print method, override list) → `^MT` override → calibrate → tone 15 / speed 4 → EPM off + restart-device → `PI_StatusCheckType 0` → 4x6 global + per-user from the desktop → driver test from the desktop → Connect signed in and listing the queue → Print To in the packer's browser → one ShipStation label through Connect.

**2026-11-16 18:55 PT — station 5 laser: paper-mask + gold-fill test on the rotary. It works. Laser still in ROTARY mode.**
- York taped the Tapatio test bottle with paper transfer tape, put the red dot mid-tape and said "u can push the design go ahead". Sent the open `Ballo Tapatio ROTARY` job unchanged (ENGRAVE 85 mm/s 60 %, Mirror Output OFF, Start From Current Position, Job Origin center). Controller read X 373.76 / Y 248.44 before Start (Move tab → Get Position), same as his panel photo. Start clicked 18:24:55.
- Result: letters cut clean through the tape, tape and the islands inside B / a / o stayed stuck. Half filled with Rub 'n Buff Gold Leaf, half with the Krylon leafing pen, peeled when touch-dry, no wiping: crisp edges, no bleed. York picked **Rub 'n Buff** (even coverage; the pen side is shinier but patchy).
- Photos: `~/Documents/LG-Engraving/ballo-tapatio/mask-test-20261116/` (1 taped, 2 panel, 3 engraved through tape, 4 + 5 after the peel).
- Open: York's thumb-rub test Tue 11/17; first real Woodford (flat bed) = Rotary Setup → Enable Rotary OFF, Y cable back on the gantry, panel Reset. LightBurn still has `Ballo Tapatio ROTARY *` open with unsaved layer-output changes (ENGRAVE on); the right-hand dock was left on the Move tab.
- `tools-remote-gui/shot.png` + `ui.out` are per-run output, now git-ignored.

**2026-11-13 18:10 PT — station 5 laser is in ROTARY mode (York engraved "Ballo" on a Tapatio Reposado 750 ml as a gift; done, "good ty").**
- Left as: **Enable Rotary ON, Mirror Output to Rotary OFF** (Roller, Y axis, 6900 steps/rotation, roller 63.5 mm), rotary lying left-right on the bed with the **motor end on the right**, bottle neck to the left. **Before the next flat-bed Woodford: Rotary Setup → Enable Rotary OFF, Y cable back on the gantry, panel Reset.**
- Job `C:\LG\engraving\Ballo Tapatio ROTARY.lbrn2` + run sheet `BALLO-ROTARY-HOW-TO.txt`; source and generator on the MacBook `~/Documents/LG-Engraving/ballo-tapatio/make_ballo.py <width_mm> <left|right> [flip]` (writes the .lbrn2 directly: two layers, TAPE TEST 300 mm/s 12 % and ENGRAVE 85 mm/s 60 %). The copy open in LightBurn has unsaved layer-output changes (ENGRAVE on); on disk the test layer is the one switched on.
- What went wrong on the way, in order: (1) the rotary was first laid front-to-back; with the rotary on the Y driver the bottle must lie parallel to the gantry. (2) After a panel Reset, and after every finished job (`Return Position = Absolute Origin`), the controller sits at **Y 0**, so Frame/Start with Job Origin center only does half the design: Move tab → Move to Position, same X, Y 100 → Go, then the bottle is re-seated by hand. (3) First label test printed mirrored with Mirror Output ON (the Dec 2025 glass setting); OFF is right for this placement. Mirror Output is a LightBurn switch, not in the controller dump, no re-home needed.
- No paper tape on hand: a blank 4x6 Zebra shipping label on the glass works as the test surface (thermal paper marks at 12 %).
- Remote clicks used, all on York's "go": Move to Position, Start. `tools-remote-gui/ssh.cfg` (host `st5`) is now in the repo so `ui.sh` runs without rebuilding it. Screen coordinates at 1366x768: Rotary Setup = Ctrl+Shift+R (Enable 472,397 · Mirror 472,447 · OK 787,684 · Cancel 873,684); Move tab 1080,485 (Get Position 1010,216 · X 1120,241 · Y 1228,241 · Go 1320,241); Cuts tab 1007,485 (layer Output switches 1205,219 and 1205,243); Start 1214,563.

**2026-11-13 15:35 PT — Finale Product ID labels ("print barcodes for …"): 6 labels sent to `ZD420 LEFT`, script fixed twice on the way.**
York: "print barcodes for gts 2023 1, 22b x2, 24d 1, 131 proof 1, 23b 1" then "sku barcodes like i told u about last time … Print Product ID Label".
- Sent, one RAW job per label, each logged `sent` in `C:\LG\print-finale-label.log` on st-1: `GTS2023` ×1 (15:28:21), `STAGGJR 22B` ×2 (15:31:00), `STAGGJR 24D` ×1 (15:31:48), `STAGGJR 18` ×1 (15:33:11), `STAGGJR 23B` ×1 (15:33:56). No count back from the floor.
- **Defect 1:** the inline `powershell -Command "… -Printer \"ZD420 LEFT\" …"` died in the PowerShell parser ("The string is missing the terminator") and printed nothing while the script still exited 0. Now: new station-side `print-finale-label.ps1` (`-f` zpl file, `-n` copies, one RAW job per copy, logs each send) called with `-File`.
- **Defect 2:** a product ID with a space (`STAGGJR 22B`) never opened in Finale, the capture grep matched nothing and the script exited 1 silently. Now the ID is URL-encoded (`%20`) before the capture; the stale `label.pdf` on the mini is removed first so an old label cannot be re-sent.
- New usage: `tools-print-finale-upc-label.sh "<Finale product ID>" [copies]`; it prints the rendered `label png:` path so the label can be looked at.
- A SKU created on Shopify minutes ago is not in Finale yet (capture fails): on the mini `cd ~/projects/finale-hygiene && node oneoff/finale-run-task.mjs 100001 SYNC_PRODUCTS`, both new Stagg SKUs existed ~2 min later.

**2026-11-12 17:10 PT — 5th machine: `lg-station-5` = STATION_5_LAPTO, the ENGRAVER laptop (HP Laptop 15-da0xxx, Windows 11 Home 23H2, i5-8250U, 12 GB, account `yorkh`, 100.84.6.84, LAN 192.168.1.212, Wi-Fi "Air flex" 2.4 GHz). DONE; LightBurn licensed and talking to the laser; Woodford job staged.**
York: "new laptop, station 5, on the wifi. set it up fully how we do. it's gonna be used for the engraving machine so we need lightburn and everything … fully setup the woodford design too."
- **Join:** found on the gateway table as `Station_5_Lapto` (every port filtered). One-off untagged Tailscale key (2 days, id `khUSCH7Sb911CNTRL`, console via the HEADED lane: GitHub's "Authorize tailscale" button never enabled in the headless lane), one-liner to York's Slack DM, pasted 16:08, joined 16:09, SSH up 16:15, key expiry disabled. sshd keys + `lgadmin`, power/USB hardening, `LG-ConnectWatchdog` from `station-setup.ps1`.
- **Wi-Fi trap (cost 20 min):** Realtek RTL8723DE on 2.4 GHz; every SSH session longer than ~60 s died ("Read from remote host: Operation timed out"), which killed the first install run and truncated a 27 MB scp. Fixes: `wifi-harden.ps1` (PnPCapabilities 16 → 24 on the Wi-Fi adapter's class key, wireless power plan = Maximum Performance, adapter restart), sshd `ClientAliveInterval 20`, and a working pattern: **long work runs detached** (`run-detached.ps1` = one-shot SYSTEM task with a log), **short ssh calls poll the log**, **big files go up in 3 MB pieces** with a SHA-256 check (`tools-remote-gui/push.sh` retries per file). First version of the Wi-Fi script matched the unplugged Realtek *Ethernet* port (filter on "Realtek"); pick the adapter by `Status Up` + 802.11.
- **Laptop hardening (as the Arrow ThinkPad):** never sleep / lid + power button = nothing on AC and battery, hibernate off, USB selective suspend off, Windows Update may not restart on its own (`NoAutoRebootWithLoggedOnUsers=1`, `AUOptions=3`, active hours 06–23), TZ Pacific. Script: `engraver-base.ps1`.
- **Laser:** OMTech AF2028-60 / Ruida KT332N on USB = FTDI `USB Serial Port (COM3)` (driver 2.12.36.20 was already there; the ThinkPad's package was staged anyway). **LightBurn 2.0.05** (same build as the ThinkPad, the last one inside the license's update window; `AutoCheckForUpdates` off), device profile copied from the ThinkPad's `prefs.ini` (`engraver-lbprefs.ps1`): "Ruida KT332N", 700×500, origin top-right. License activated with the OMTech key (mail 476250): a seat was free, nothing was deactivated on the MacBook. Title reads "LightBurn Core" until the first restart after activation, and a Core session hides the Ruida device: restart once → "Ruida KT332N - LightBurn Pro 2.0.05", Laser window "Ready".
- **Controller state found and changed:** Rotary Setup read from the controller = **Enable Rotary ON, Mirror Output ON** (Roller, Y axis, 6900 steps/rotation, roller 63.5 mm; left from the Dec 2025 glass jobs). Both switched OFF for the flat-bed Woodford job and read back OFF (Laser window now plain "Ready", no "(Mirror output)"). For glasses on the rotary again: turn both back on, same numbers.
- **After the rotary switch changes either way, home the machine (panel Reset or power cycle) before any job.** 11/12: the first Woodford test ended with the head ramming the top-right corner. The controller returns to machine zero at job end (`Return Position = Absolute Origin`, homing on, 700 × 500 travel), and its position count was wrong: the head had been jogged while the rotary was still on (Y counted in roller units), then the rotary was turned off with no re-home. Nothing written to the controller for this. Settings dump: `C:\LG\engraving\ruida-machine-settings-20261112-after-woodford.lbset`.
- **Woodford job:** `C:\LG\engraving\Woodford Happy Thanksgiving.lbrn2` (LightBurn's own import of `happy-thanksgiving-woodford-84mm.svg`, 83.0 × 29.9 mm, layer C00 = Fill 85 mm/s, 80 % min/max, 0.1 mm, the Dec glass settings), Start From Current Position, Job Origin center. Preview checked on screen: text reads correctly. Desktop: `LG Engraving` folder shortcut, the project shortcut, run sheet `WOODFORD-THANKSGIVING-HOW-TO.txt`. Start is York's press at the machine.
- **Packing-station pieces:** Chrome 157; **HP OfficeJet Pro 9130e** = local queue on Local Port `\\DESKTOP-NC5RQH1\HP9130e` (driver from `hp9130.tar`, `lgprint` cmdkey in the desktop session, default printer, test page rc 0, queue empty); slips.hannaoffice.com `pk` cookie in Chrome's Default profile (visible minimized launch; `--headless=new` from a hidden task writes no profile on a fresh Chrome). ShipStation Connect 5.3.1 is installed and running but NOT signed in: no Zebra on this laptop, same as station 4.
- **Remote GUI on a Win 11 Home box (no RDP):** `tools-remote-gui/` = `act.ps1` (steps file: launch / activate / click / keys / paste-from-file / wait, then a screenshot) run by `ui5.ps1` as an Interactive task, driven by `ui.sh` from the Mac. An open menu does not survive between two runs: open the menu and click the item in ONE steps file. A license key or other secret goes up as a 0600 file and is pasted from the clipboard, never typed into a steps file.
- Not done on purpose: `~/.ssh/config` alias (that file is write-protected in the session that built this; use `ssh -i ~/.ssh/id_ed25519_mini yorkh@100.84.6.84`), Ethernet (Wi-Fi only), Chrome sign-in to the packer Google profile.

**2026-11-12 12:25 PT — "station 4 not connected to the left UPC Zebra" (Ronee, via York). It was connected; two defects stopped every label. Both FIXED, driver test label printed from station 4.**
- Link was fine: share `\\DESKTOP-BQ2D6JS\ZD420LEFT` up, 445 open, `lgprint` logged on at 11:02:36, station 4's Chrome job 13 (11:02:43) arrived on station 1 as job 169. Nothing came out, so the packer walked to station 1 and printed 7 UPC labels there (11:27-11:32). Same story on 11/10 (two tries at 17:01 + 17:06).
- **Defect 1 (the one that printed nothing): station 4's ZDesigner queue stamps `^MTT` (ribbon mode) + `^JUS` on every job, and this printer (ZD420c 50J194906607, no cartridge) had an EMPTY `device.command_override.list`.** One station-4 driver job flips it to "thermal trans" → `~HQES` `00010002` = ribbon out + paused, and it stays dead for station 1 too until someone power-cycles it. Station 1's own driver jobs do not flip it. Read live after my first test label: `ezpl.print_method "thermal trans"`, odometer not moving. Fixed on the printer over direct USB: `ezpl.print_method "direct thermal"`, `device.command_override.add "^MT"` (+ `.active yes`), `~PS`, `^XA^JUS^XZ`. Read back: errors 0, direct thermal, list `^MT`.
- **Defect 2: station 4's PER-USER page default for `ZD420 LEFT` was still 3x2.** The 11/08 fix ran `set-label-size.ps1` over SSH, where SetPrinter level 9 fails (error 50) and DocumentProperties returns the global default, so it read back "2x1" while `HKCU\Printers\DevModePerUser` (what Chrome uses) stayed 762x508. Chrome's cached capabilities on station 4 showed exactly that (default Custom 76200x50800). Fixed by running `set-label-size.ps1 508 254` INSIDE the desktop session (`run-interactive.ps1`): `global=True user=True`, per-user now 508x254; the driver reports paper "Custom 200x100".
- **Proof (user's path, not raw ZPL):** `driver-test-label.ps1` = one GDI label through the ZDesigner driver from station 4's desktop session at 12:23:12 → sent through station 4's UNC port (first test at 12:21 = st-4 307 job 14), st-1 307 job 186 as `lgprint` on USB002, then printer read: errors 0, still direct thermal, odometer 304009 → 304012 (same ~3 in per label as the known-good prints). Station 4 had been idle 78 min (last input = the failed 11:02 print), so nothing was interrupted.
- New in the repo and in `C:\LG` on st-1 + st-4: `run-interactive.ps1` (run a script in the console user's desktop session from SSH), `driver-test-label.ps1`, `devmode-read.ps1` (now prints the per-user value too), `set-label-size.ps1` (shouts when the per-user default was not set). Station 4 also got the current `printers-install.ps1` (its 10/19 copy re-added the Zebra driver every 30 min without re-asserting `PI_StatusCheckType 0`).
- Rule going forward: a new queue for a ZD420c (any PC, any share) is not done until (1) the PRINTER has `^MT` in its override list and (2) a DRIVER job from the desktop session printed and `~HQES` reads 0 afterwards. Raw ZPL through the queue proves neither.
- Not checked (mid-shift, in constant use, not part of the ask): `ZD420 RIGHT` 50J194903190's override list. Only station 1's own driver prints to it and it works daily; read it the next time station 1 is idle.

**2026-11-09 16:30 PT — station 3 label print: one job per label.** A 9-label PirateShip PDF sent as one 4.8 MB RAW job printed only labels 1-2 (no spooler error, job gone), and the ssh never returned its "sent" line. The other 7 were resent one ~540 KB job each: 7/7 logged sent, spooler totalJobs 85 -> 92. `tools-print-labels-station3.sh` now splits every PDF into one .zpl + one capped ssh per page, logs each send on the station (`C:\LG\print-one.log` via `print-one.ps1`), reads the spooler counter before/after (`qcount.ps1`) and exits 2 if the logged count differs from the label count. NOT yet run end to end (the 7 went through the same steps by hand): watch its `labels=N logged_sent=N` line on the next batch.

**2026-11-08 14:30 PT — "left small barcode UPC Zebra not working" (Ronee, via York). Checked live; nothing wrong with the printer; two latent defects fixed.**
- Printer `ZD420 LEFT` (50J194906607, USB002 on DESKTOP-BQ2D6JS): `~HQES` 0 errors / 0 warnings, media ok, head latched, direct thermal, gap sensing; queue Normal, 0 jobs; spooler running; share `\\DESKTOP-BQ2D6JS\ZD420LEFT` up; station 4 reaches it (445 open). Two raw test UPC labels sent through the queue printed (events 307 at 14:28:14 and 14:30:02, odometer 303948 → 303953 in).
- **No print attempt reached the queue today from any PC** (st-1, st-2, st-3, st-4 all silent since 11/7 18:36). What the logs do show: st-1 was restarted from the Start menu at 17:05 on 11/7 and the retained jobs 172–174 (LEFT) + 212–214 (RIGHT) printed only after that reboot = the jobs were stuck in the spooler before it. Classic ZDesigner language-monitor hang.
- **Fixed 1:** `PI_StatusCheckType` 5 → 0 in `PrinterDriverData\Info` for BOTH queues on st-1 (`ZD420 LEFT`, `ZD420 RIGHT`) and for the UNC `ZD420 LEFT` queue on st-4; spoolers restarted with empty queues; backups at `HKLM\SOFTWARE\LG-backup-PrinterDriverData-*-20261108`. (Same fix the right PC got in October; st-1 had never had it.)
- **Fixed 2: label size.** The loaded stock is **2" × 1"** (printer-measured `odometer.label_dot_length` 321 dots at 300 dpi; print width 600). Both `ZD420 LEFT` queues had a 3.00 × 2.00 default page (the "3x2" in older notes came from the DEVMODE, not the roll); st-1's packer Chrome profile had been overriding to 2x1 per job, st-4's Chrome was still sending 3x2 → a UPC printed from station 4 spans two labels. Set the global default page to 2.00 × 1.00 on both queues with `set-label-size.ps1 -WidthTenthMm 508 -LengthTenthMm 254` (st-4 Chrome "Profile 11" still carries a sticky 3x2 media choice; it follows the queue default once the packer picks 2x1 once, or when Chrome is closed and `Preferences` is edited).
- Also copied `send-zpl.ps1`, `set-label-size.ps1`, `devmode-read.ps1` to `C:\LG` on st-1 (and the latter two on st-4). The PrintService log on st-1 holds only events since the 11/7 reboot: a 90-minute "Spooling job 99 / 212" loop (2,422 events) right after boot pushed out the earlier history.
- Chrome sticky print targets read today: st-1 Profile 11 → `ZD420 LEFT` 2x1; st-4 Profile 11 → `ZD420 LEFT` 3x2; st-2 → GX420t / 9130e; st-3 → 9130e. Only st-1 and st-4 have a route to the UPC printer.
- **15:19 — Finale "Print Product ID Label" reproduced on the UPC Zebra** (York: "print a finale one"). The button opens "Report parameters" → Quantity per label → Print PDF; the PDF is `api/content/<id>/file/PrintProductIdLabel.pdf`, **144×72 pt = 2×1 in** (Code 128 of the product ID + description) — confirms the 2x1 stock. One-command recipe: `tools-print-finale-upc-label.sh <productId>` (mini runs `finale-hygiene/oneoff/upc-label-2026-11-08/capture2.mjs` on the nightly job's Finale session, laptop converts to 600×300 ^GFA, sends RAW in-process through `ZD420 LEFT`). Printed 088076191433 (JW Blue Goat) at 15:19:07, event 307, 45,059 bytes. Trap: a nested `powershell -File send-zpl.ps1 -Zpl <45 KB>` exceeds the command-line limit and prints nothing silently; call `& send-zpl.ps1` in-process.
- **15:27 — station 4 re-verified** (York: "can that 4th station still do it"): the same Finale label sent from CALAKM01's own `ZD420 LEFT` queue inside the packer's desktop session (one-shot Interactive task `LG-ZDLEFT-TEST`, removed) → st-4 event 307 via `\\DESKTOP-BQ2D6JS\ZD420LEFT`, st-1 event 307 as `lgprint` on USB002, 45,059 bytes, both queues empty. Share path intact.
- If Ronee still sees nothing come out: the job is not leaving her browser (check the printer picked in Chrome's print dialog = `ZD420 LEFT`, paper 2x1), because every job that reaches the queue prints.

**2026-11-03 14:40 PT — station 4 (CALAKM01) prints to the UPC Zebra on station 3 over the network. DONE, test label printed.**
York: "connect the 4th packing station to the left zebra upc barcode printer on the 3rd packing station." His count runs from the RIGHT:
3rd station = DESKTOP-BQ2D6JS (our `lg-station-1`, the two-Zebra PC), 4th = CALAKM01 (`lg-station-4`). The UPC printer is its queue
**`ZD420 LEFT`** (ZD420c 50J194906607, USB002, 3x2 labels, ~6 jobs a month; `ZD420 RIGHT` is the shipping-label one, ~400 a month).
Same pattern as the 9130e share from station 2, done mid-shift without touching the spooler:
- **Station 1 (share side, over SSH):** local user `lgprint` (password in the laptop's `~/.config/liquorgeeks/lg-station-1-lgprint.env`,
  hidden from the welcome screen via `SpecialAccounts\UserList`), Wi-Fi "Air flex" profile Public → **Private**, the "File and Printer Sharing"
  rule group enabled for Private/Public (14 rules), `ZD420 LEFT` shared as **`\\DESKTOP-BQ2D6JS\ZD420LEFT`**.
- **Station 4 (over SSH + a one-shot Interactive scheduled task `LG-ZDLEFT`, removed afterwards):** `cmdkey /add:DESKTOP-BQ2D6JS` as
  `lgprint`, Local Port `\\DESKTOP-BQ2D6JS\ZD420LEFT`, LOCAL queue **`ZD420 LEFT`** on the already-staged `ZDesigner ZD420-300dpi ZPL` driver,
  page size 3x2 (`set-label-size.ps1 -WidthTenthMm 762 -LengthTenthMm 508`, global + user DevMode). `set-label-size.ps1` and `send-zpl.ps1`
  now live in `C:\LG` on station 4.
- **Verified:** raw ZPL test label (UPC-A 012345678905) sent from station 4 at 14:38:30 → station 1's PrintService 307 shows it printed on
  `ZD420 LEFT` through USB002 as `lgprint`; queue Normal, 0 jobs, SMB session from CALAKM01 open. The same queue name on both PCs means the
  crew picks "ZD420 LEFT" in the print dialog on either machine. **Depends on station 1 being on** (like the 9130e depends on station 2).
- Not done on purpose: the shipping Zebra (`ZD420 RIGHT`) is not shared, and ShipStation Connect on station 4 is still not signed in.

**2026-10-29 16:50 PT — RIGHT packing PC REPLACED: `lg-station-3` is now `LIQUORGEEKS` (Lenovo F0G100NLUS, Windows 11 Home, account `lynci`, 100.114.213.100). DONE, printing.**
The old DESKTOP-UKL2D68 died 10/29; York pasted the one-liner on the new PC (one-off untagged Tailscale key, `-Station 3`; joined 15:25 PT, the
OpenSSH capability install took ~14 min, key expiry disabled, the dead node was renamed `lg-station-3-dead` to free the name). Everything else was
done over SSH from the laptop, plus an in-session GUI agent for the parts Windows refuses from an SSH token. Verified 16:49 PT:
- **Zebra ZD420c 50J201201727** = queue `ZDesigner ZD420-300dpi ZPL` on USB001, Normal, 4x6 default page (`set-label-size.ps1`), raw ZPL test label printed.
  Trap: after the pnputil driver stage the printer bound only as "USB Printing Support" (usbprint parent); `pnputil /restart-device` on it created the
  USBPRINT child + USB001 + the ZDesigner queue. No printer-side fix was needed (same printer, already direct thermal + calibrated).
- **HP OfficeJet Pro 9130e** = local queue on a Local Port `\DESKTOP-NC5RQH1\HP9130e` (station-2's share, `lgprint` cmdkey), HP PCL3 V3 driver from
  `hp9130.tar`, default printer, Windows test page OK. `Add-PrinterPort` is "Access denied" from SSH even as admin; it (and `cmdkey`) ran inside an
  Interactive, RunLevel Highest scheduled task. Depends on the MIDDLE PC being on (same as station-4).
- **Chrome 156** (MSI, policies: ShipStation awaiting-shipment as startup page, `ShipStation.lnk` on the shared desktop), signed in with the packer's synced
  profile (ShipStation user MathewK). Chrome was made the default browser (Settings) because Connect's "Log in with browser" opened Edge.
- **ShipStation Connect 5.3.1** per-machine, signed in as workstation **"LG RIGHT PC"** (MathewK, registrationId `031b4946…`), Connected/Open, all 5 queues
  Shared. Login trick: the browser flow ends on a `ssconnect://auth?data=…` link that Chrome would not hand to the app; copying the link address and
  `Start-Process` of that URL (HKCR\ssconnect → Connect.exe "%1") completed the sign-in. Never paste that URL anywhere (it is a token).
- **ShipStation side, in the packer's browser:** Scan page Printer = LG RIGHT PC / ZDesigner ZD420-300dpi ZPL (it was still the MIDDLE GX420t);
  Settings → Printing → Print To: Label + Return Label = ZDesigner ZD420-300dpi ZPL, Packing Slip = HP OfficeJet Pro 9130e (were all "Always Prompt").
  The dead registration DESKTOP-UKL2D68 `0b8313fe` (Iker) was deactivated by `DELETE /api/workstations/deleteWorkstation/<id>` (200) from that
  browser; `/api/seller/workstations` now lists exactly 4: NC5RQH1 `30c4ccf9`, LG RIGHT PC `031b4946`, CALAKM01 `3c2d8930`, BQ2D6JS `7ee07952`.
- **Hardening:** TZ Pacific, power/sleep/lid buttons = nothing, USB selective suspend off, WU no-auto-reboot policy (`NoAutoRebootWithLoggedOnUsers=1`,
  `AUOptions=3`, active hours 06–23), `LG-ConnectWatchdog` + `LG-PrinterInstall` Ready, sshd Running/Automatic (laptop + mini keys, `lgadmin` created).
  Wi-Fi (Realtek RTL8852AE) power saving reduced (PnPCapabilities=24, Leisure Power Save Low, DeviceSleepOnDisconnect Disabled) + adapter restarted,
  because SSH stalled every few minutes during the build. Windows 11 **Home** has no RDP server: GUI work = the scheduled-task agent pattern, not RDP.
- Teardown: the elevated GUI agent task `LG-UI` and its scratch files were removed from `C:\LG`. Old Tailscale node `lg-station-3-dead` still exists (harmless).

**2026-10-22 — USB selective-suspend GUID fix (02d235a) + a 5th LG-way machine, the Arrow ThinkPad.** `station-setup.ps1` wrote USB selective suspend to `…53bb50f7e206`, a GUID that does not exist; the real setting is `48e6b7a6-50f5-4782-a5d4-53bb8f07e226` (found by parsing `powercfg /q`). Fixed in the script and applied live on all 4 stations the same afternoon. Also set up outside this repo but LG-way: **arrow-thinkpad** (ARROW-THINKPAD, 100.73.14.90, Veuve Clicquot Arrow cutter + OMTech laser; memory project_lg_vc_arrow_thinkpad_test). It got two things the stations do not have yet: power/sleep/lid buttons = do nothing on AC **and DC**, and the Windows Update policy `NoAutoRebootWithLoggedOnUsers=1` / `AUOptions=3` / active hours 06–23 (York 10/22: "make this laptop not turn off by itself"; the 16:04 outage was a lock-screen power-off, System log 1074). Open: decide whether the 4 stations get the no-auto-reboot policy too (flagged to York 10/22, not applied).

**2026-10-19 18:08 PT — 4th packing PC DONE: `lg-station-4` = CALAKM01 (100.110.89.38, LAN 192.168.1.190, Wi-Fi "Air flex", Windows 10 Pro 22H2, account `LP Telecom`).**
York pasted the one-liner 17:59; joined 18:01; key expiry disabled in the console 18:06. Verified over SSH 18:08: sshd Running/Automatic
(laptop + mini keys, `lgadmin` created), RDP on, Tailscale 1.104.1, power/USB hardening applied, `LG-ConnectWatchdog` + `LG-PrinterInstall` Ready.
- **Printers:** ZDesigner 10.6.12 driver staged with pnputil + ZD420 203/300 dpi drivers pre-added (no Zebra is plugged in yet; it binds on plug-in).
  Epson XP-15000 `EPSONEACE23` was already there as a WSD queue and is now the default. HP OfficeJet Pro 9130e, HP Color LaserJet M283cdw and
  HP LaserJet M209dw were asleep/off, so `LG-PrinterInstall` (logon + every 30 min) adds them as IPP queues when they answer and then removes itself.
  Cleaned out of the old office image: "HP LaserJet MFP M426fdw" (PendingDeletion, 6 stuck jobs) and the USB "HP OfficeJet Pro 8020" (printer not
  attached). The WSD `HPBC0742 (HP OfficeJet Pro 8020)` queue was left (offline, harmless).
- **ShipStation Connect:** installer 5.x went per-machine to `C:\Program Files\ShipStation Connect` (the script expected the per-user Squirrel path and
  logged a false WARN); it is running, HKCU Run key added, and the watchdog already checks the Program Files path. **Still needs a one-time
  sign-in on the PC with the station's ShipStation login** so its Zebra appears under Settings → Printing → ShipStation Connect.
- **HP OfficeJet Pro 9130e on lg-station-4 — DONE 18:17 PT, via station-2.** The 9130e's own Wi-Fi fell off "Air flex" at 11:34 10/19 (gateway: `HPI34FA9A` off), but it is on the
  MIDDLE PC's USB (st-2, queue Normal). So: st-2 now shares that queue as `\\DESKTOP-NC5RQH1\HP9130e` (local account `lgprint`, password in the laptop's
  `~/.config/liquorgeeks/lg-station-2-lgprint.env`; "File and Printer Sharing" rules on, Wi-Fi profile set Private). On st-4 the credential is stored with
  `cmdkey` for `LP Telecom` — this had to run INSIDE the desktop session (scheduled task, LogonType Interactive, RunLevel Highest): `cmdkey` from an SSH logon
  says "Credentials cannot be saved from this logon session". Point-and-Print connection is impossible (`Add-Printer -ConnectionName` → "driver cannot be
  retrieved", PrintService 869 0xBCB "Driver has no valid catalog": the HP PCL3 V3 package has no .cat), so the queue is a LOCAL printer
  "HP OfficeJet Pro 9130e" with the installed HP driver (pnputil from st-2's `hpygid38.inf_amd64_*` DriverStore tar) on a Local Port named
  `\\DESKTOP-NC5RQH1\HP9130e`. Windows test page: rc 0, queue drained, Normal. It is the default printer. **Depends on the MIDDLE PC being on.**
  If the 9130e rejoins Wi-Fi, `LG-PrinterInstall` skips it (same queue name exists) — switch the port to IPP by hand if the USB host ever goes away.
- York 18:12: this station will NOT have a Zebra ("im not using a connected zebra"); the ZDesigner drivers stay staged, harmless.

- **Lesson:** the mini watcher never fired: the mini has no Tailscale CLI at `/Applications/Tailscale.app/Contents/MacOS/Tailscale` (it runs a
  different Tailscale build). The post-join steps were run from the laptop instead (`-F` ssh config with `User "LP Telecom"`; scp cannot take a
  user with a space inline). Next time: trigger off the report file alone, or find the mini's tailscale binary first.

## What was wrong, and what fixed it (9/24 – 10/12)
The "disconnects" were never the printers. Two things caused them: Windows USB power management, and per-user ShipStation
Connect re-activations that left duplicate registrations and ghost queues. `station-setup.ps1` was run once per PC and
re-run once more. It hardened power/USB/spooler/default-printer behaviour, installed the `LG-ConnectWatchdog` task, and
joined each PC to the tailnet with SSH + RDP. The right ZD420 also had a printer-side fault: a ZD420c saved in ribbon mode
with no cartridge, plus an uncalibrated label sensor. Fixed via SGD; see ZEBRA-DIAGNOSE.md.

## Stations, verified 2026-10-12 17:19 PT
| tailnet | PC | account | printer(s) | labels last 7d | state |
|---|---|---|---|---|---|
| lg-station-1 100.70.246.71 | DESKTOP-BQ2D6JS (LEFT; York calls it the **3rd** station) | `Lakeside T-Mobile` | TWO ZD420c: 50J194903190 = queue "ZD420 RIGHT" (USB001, shipping), 50J194906607 = queue "ZD420 LEFT" (USB002, **UPC labels; SHARED as `\\DESKTOP-BQ2D6JS\ZD420LEFT` since 11/03**, `lgprint` account) | 163 (156 "ZD420 RIGHT", 7 "ZD420 LEFT"), 28 today | working; 3x2 label size |
| lg-station-2 100.85.242.68 | DESKTOP-NC5RQH1 (MIDDLE) | `liquor geeks` | GK420t 29J215301686 (queue name "ZDesigner GX420t") | 30 Connect PDFs, last 10/8 (this PC's PrintService/Operational log is off, so no event-307 count) | working, lightly used; 3x2 label size |
| lg-station-3 **100.114.213.100** (NEW PC 10/29) | **LIQUORGEEKS** (RIGHT; was DESKTOP-UKL2D68, died 10/29) | `lynci` | ZD420c 50J201201727 (same printer) + HP 9130e via st-2 share | test label 10/29 | rebuilt 10/29, see top; 4x6 default page; Connect = "LG RIGHT PC" |
| lg-station-4 100.110.89.38 | CALAKM01 (NEW 10/19) | `LP Telecom` | **own shipping Zebra since 11/23: ZD420c 50J201007950 = queue `ZDesigner ZD420-300dpi ZPL` (USB005, 4x6)**; **`ZD420 LEFT`** = station 1's UPC Zebra via UNC port `\\DESKTOP-BQ2D6JS\ZD420LEFT` (11/03, needs st-1 on); **HP 9130e default** (local queue → UNC port `\\DESKTOP-NC5RQH1\HP9130e`, needs st-2 on); Epson XP-15000 WSD | ShipStation label 11/23 18:33 | Connect signed in 11/23 (yorkhanna3, `3c2d8930…`), Print To set in Chrome Profile 11 |

All three: queues Normal, 0 stuck jobs, 0 PrintService/Admin errors since 9/25, and Connect is running.
`LG-ConnectWatchdog` has **both triggers** (at-logon + a 5-min clock trigger) on all three and last ran 0x0. The clock trigger
was added on the LEFT PC 10/12 09:00 and on MIDDLE + RIGHT 10/12 17:20, so they match `station-setup.ps1`.
`C:\LG\watchdog.log` does not exist on any station, which means the watchdog has never had to restart Connect or clear an
offline flag. Tailscale 1.102.4 on all three; node key expiry is off. All three connect over Wi-Fi "Air flex".

**Tailnet reach:** the stations' packet filter (`tailscale debug netmap`) admits only yorkhanna-collab@ nodes: the 3 stations,
macmini, macbook-pro-4, iphone181, yorks-pc and lorends-mac-mini-2. **Bern's `laptop-jo95hkts` (bern@, 100.79.190.59) is on
the tailnet but cannot reach the stations.**

## How to work on it
- SSH from the mini: `ssh -i ~/.ssh/id_ed25519 "<account>@<ip>"`. From the laptop, use `-i ~/.ssh/id_ed25519_mini`. Either way
  you land in PowerShell as admin. From a /today sandbox, go through the proxy with ncat; the recipe is in the memory
  `project_lg_warehouse_stations`.
- Any printer complaint: open ShipStation `/settings/connect` first to see which workstation is offline. Then run
  `zebra-status.ps1` on that station (`-Serial` on the two-printer LEFT PC), read ZEBRA-DIAGNOSE.md, and check
  `C:\LG\watchdog.log`. To find a lost print, list each station's `%LocalAppData%\Temp\ShipStation Connect\*.pdf`.
- Never deactivate a live Connect workstation mid-shift. Re-activating one needs a ShipStation sign-in on that PC.
- New or re-imaged PC: mint a one-off auth key at console.tailscale.com/admin/settings/keys (GitHub sign-in) and pass it as
  `-TsKey` to the one-liner in README.md. The reusable 9/24 key was **revoked 2026-10-10**. A re-run on a station that is
  already joined skips `tailscale up`, so it needs no key.

## Printer network options (read off the printers 2026-10-12)
All three ZD420s are the same part, **ZD42043-C01W018N**: ZD420c, 300 dpi, USB + USB Host, factory **802.11ac Wi-Fi + Bluetooth 4.1**,
**no Ethernet** (`internal_wired.mac_addr` = 00:00:00:00:00:00). None has a ribbon cartridge, and all are saved as direct thermal.
Wi-Fi is present but not joined. The GK420t has no print server.
- **Ethernet** = Zebra field kit **P1080383-442**, ~$132–163 each (Zebra lists it as discontinued). Not bought, and not needed so far.
- **Free alternative if disconnects come back:** join the built-in Wi-Fi to "Air flex". That takes the `wlan.essid` + security
  SGDs, then `device.reset`, so it is after hours only. Then add a Standard TCP/IP port 9100 queue under the SAME queue name,
  so Connect's printer id still matches.

## Optional, nothing blocking
- ~~Stale Connect registrations~~ **DONE 2026-10-12 18:34 PT**: all 7 deactivated in ShipStation `/settings/connect` (F04617U ×2,
  GAAQTQN ×2, BQ2D6JS dup `e3980d84`, Ronees-MBP, MacBook-Pro-2). `/api/seller/workstations` now lists exactly the 3 live
  stations: NC5RQH1 `30c4ccf9`, BQ2D6JS `7ee07952` (Mathew), UKL2D68 `0b8313fe` (Iker). Their Zebra queues (GX420t, ZD420
  LEFT/RIGHT, ZD420-300dpi) are still Shared, not Disabled. A PC comes back by signing into Connect on it.
  Trap: the page's Deactivate button has no confirm dialog, and a Playwright ref click is resolved as `.first()` button on the
  page, which after two removals is the LIVE NC5RQH1 card. Match each card by name + "Activated by" owner, never by position.
- York's call: switch LEFT + MIDDLE to full 4x6 too (`set-label-size.ps1` + delete HKCU DevModes2; flip only if their stock
  needs it). Today's small labels scan fine.
- Durable network: run a cable to each PC (all on Wi-Fi). Only worth it if disconnects return.
- `lgadmin` does not exist on any station; the next setup re-run creates it. Not needed: each packer account is an admin.
- Any phone or other browser whose ShipStation Print To is still set to the middle printer will send labels there. Set Print To
  per device (`tools-set-shipstation-print-to.js` works for a station's own browser).

Resume: `cd ~/projects/lg-warehouse-stations && cat STATUS.md`, then SSH to the station in question (table above).

## 2026-11-04 — label print tools (abe5dc0)
- `tools-print-labels-station3.sh <pdf…>`: any 4x6 label PDF (PirateShip, carrier site) → ZPL via `tools-pdf2zpl.py` (300 dpi, 1200x1800, **rotated 180°** per York) → scp → raw print on lg-station-3's ZD420-300dpi; prints 'sent' per label + queue count. Runner deliberately has no `Get-Printer` (hangs over ssh) and no `&` chaining (ssh shell = PowerShell).
- Used 11/04 for 3 PirateShip UPS RI labels (#46359, GP1684, 193PV-C740B_125); those printed unrotated before the rule, rotation is on from the next print.

## 2026-11-08
- lg-station-3 raw-ZPL print hung again: the LG-PrinterInstall retry task re-ran printers-install.ps1 at 13:53 (pnputil /add-driver) and the ZD420 driver Info went back to PI_StatusCheckType 5. Installer now re-asserts 0 on every ZDesigner queue each run (block before the IPP section); pushed to station 3 and verified ("already 0"). Two PirateShip UPS labels (AccelPay 10554651 + 10184322-1) printed after the fix.
