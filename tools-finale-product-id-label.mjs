import os from "node:os"; import path from "node:path"; import fs from "node:fs"; import { execFileSync } from "node:child_process";
import { openFinale, BASE } from "../../lib/finale-session.mjs";
const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), "../..");
const OUT = path.dirname(new URL(import.meta.url).pathname);
const PROFILE = path.join(os.homedir(), "Library/Caches/ms-playwright-mcp/mcp-chrome-bundle-upclabel");
execFileSync("bash", [path.join(ROOT, "lib/clone-profile.sh"), PROFILE], { stdio: "ignore" });
const o = await openFinale({ profile: PROFILE, jobName: "upc-label-capture" }); if (!o.ok) { console.log("LOGIN WALL", o.reason); process.exit(2); }
const { ctx, page } = o;
const sku = process.argv[2] || "088076191433";
const b64 = Buffer.from(`/liquorgeeks/api/product/${sku}`).toString("base64");
await page.goto(`${BASE}/liquorgeeks/sc2/?product/detail/${b64}`, { waitUntil: "domcontentloaded" });
await page.waitForTimeout(6000);
const seen = [];
ctx.on("response", async (r) => { const ct = r.headers()["content-type"] || ""; const u = r.url(); if (/pdf|octet|label|report|print/i.test(u + ct) && !/\.js|\.css|\.png|\.woff|\.svg/.test(u)) { seen.push({ u: u.slice(0, 220), ct, st: r.status() }); if (/pdf/i.test(ct)) { try { fs.writeFileSync(path.join(OUT, "label.pdf"), await r.body()); console.log("PDF saved from", u.slice(0, 160)); } catch (e) { console.log("pdf body err", String(e).slice(0, 100)); } } } });
const popupP = ctx.waitForEvent("page", { timeout: 20000 }).catch(() => null);
const dlP = page.waitForEvent("download", { timeout: 20000 }).catch(() => null);
await page.locator("text=/Print Product ID Label/").first().click();
await page.waitForTimeout(1500);
const qty = page.locator(`xpath=//*[contains(normalize-space(.),"Quantity per label")]/following::input[1]`).first(); console.log("qty input", await qty.count()); await qty.fill("1");
await page.locator('text=/^Print PDF$/').first().click();
await page.waitForTimeout(8000);
const popup = await popupP; const dl = await dlP;
if (dl) { const p = path.join(OUT, "download-" + dl.suggestedFilename()); await dl.saveAs(p); console.log("DOWNLOAD", p); }
console.log("main url:", page.url());
if (popup) { await popup.waitForLoadState("domcontentloaded").catch(() => {}); await popup.waitForTimeout(4000); console.log("POPUP url:", popup.url()); try { const u = popup.url(); if (/^https?:/.test(u)) { const resp = await ctx.request.get(u); const ct = resp.headers()["content-type"]; console.log("popup fetch", resp.status(), ct); if (/pdf/i.test(ct || "")) { fs.writeFileSync(path.join(OUT, "label.pdf"), await resp.body()); console.log("PDF saved via popup url"); } else { fs.writeFileSync(path.join(OUT, "popup.html"), await resp.text()); } } } catch (e) { console.log("popup fetch err", String(e).slice(0, 120)); } await popup.screenshot({ path: path.join(OUT, "popup.png") }).catch(() => {}); }
const modal = await page.evaluate(() => { const m = document.querySelector(".slds-modal.slds-fade-in-open, [role=dialog]"); return m ? m.innerText.slice(0, 600) : null; });
console.log("MODAL:", modal);
await page.screenshot({ path: path.join(OUT, "after-pdf.png") });
console.log("responses:", JSON.stringify(seen.slice(0, 15), null, 1));
await ctx.close();
