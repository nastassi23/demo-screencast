// Film one loop of a Stageshow demo in slowed time: high-DPR JPEG frames + stage timestamps.
// node record.mjs <demo.html> <outdir> [slow=10] [viewport=1280x800] [dpr=2] [maxStageSec=200]
import { createRequire } from 'node:module'
import fs from 'node:fs'; import path from 'node:path'
const STAGESHOW = process.env.STAGESHOW_DIR || path.join(process.env.HOME, '.claude/skills/stageshow')
const require = createRequire(path.join(STAGESHOW, 'package.json'))
const { chromium } = require('playwright-core')
const [, , file, out, slowA = '10', vp = '1280x800', dprA = '2', maxA = '200'] = process.argv
const slow = +slowA, [VW, VH] = vp.split('x').map(Number)
fs.rmSync(out, { recursive: true, force: true }); fs.mkdirSync(out, { recursive: true })
const b = await chromium.launch({ channel: 'chrome' })
const ctx = await b.newContext({ viewport: { width: VW, height: VH }, deviceScaleFactor: +dprA })
const p = await ctx.newPage()
await p.addInitScript((s) => { window.__stageshow = { slow: s } }, slow)
const cdp = await ctx.newCDPSession(p)
await cdp.send('Animation.enable'); await cdp.send('Animation.setPlaybackRate', { playbackRate: 1 / slow })
await p.goto('file://' + path.resolve(file))
await p.waitForSelector('[data-mark]', { state: 'attached', timeout: 600000 })
const mark = () => p.evaluate(() => document.querySelector('[data-mark]')?.getAttribute('data-mark') || '')
const t0 = Date.now(); const idx = []; let i = 0, first = '', moved = false
while ((Date.now() - t0) / slow < +maxA * 1000) {
  const a = Date.now()
  const buf = await p.screenshot({ type: 'jpeg', quality: 95 })
  const t = ((a + Date.now()) / 2 - t0) / slow   // stage ms
  const m = await mark()
  if (!first && m) first = m
  if (first && m && m !== first) moved = true
  if (moved && m === first) { idx.push({ t, end: true }); break }
  const name = String(i++).padStart(5, '0') + '.jpg'
  fs.writeFileSync(path.join(out, name), buf); idx.push({ t, name, m })
}
fs.writeFileSync(path.join(out, 'index.json'), JSON.stringify(idx))
console.log('frames', i, 'stage sec', (idx.at(-1).t / 1000).toFixed(1), 'avg step ms', (idx.at(-1).t / i).toFixed(1))
await b.close()
