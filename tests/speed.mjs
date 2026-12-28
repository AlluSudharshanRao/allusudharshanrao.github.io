/** Lighthouse on a simulated phone. Start `npm run preview -- --port 4321` first, then `npm run speed`. */
import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import lighthouse from 'lighthouse';
import puppeteer from 'puppeteer-core';
const base = process.env.BASE ?? 'http://localhost:4321';
const chrome = process.env.CHROME ?? ['C:/Program Files/Google/Chrome/Application/chrome.exe', '/usr/bin/google-chrome', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(existsSync);
const all = ['/', '/about/', '/experience/', '/work/', '/work/gpu-power-simulator/', '/work/jobdx/', '/work/passage-search/', '/work/multi-tone/', '/writing/', '/writing/what-an-llm-server-does-to-a-gpu/', '/writing/why-i-kept-a-check-that-costs-right-answers/', '/writing/why-distributed-training-waits-on-the-network/', '/writing/reading-gpu-power-in-time-and-frequency/', '/writing/when-data-centers-and-the-grid-share-control/'];
const paths = process.argv.slice(2).length ? process.argv.slice(2) : all;
const TIMES = ['first-contentful-paint', 'largest-contentful-paint', 'total-blocking-time', 'cumulative-layout-shift'];
// Lighthouse keeps global state, so every run gets its own process.
if (process.env.ONE) {
  const browser = await puppeteer.launch({ executablePath: chrome, headless: true, args: process.env.CI ? ['--no-sandbox'] : [] });
  const r = (await lighthouse(base + paths[0], { port: +new URL(browser.wsEndpoint()).port, onlyCategories: process.env.ONE.split(','), logLevel: 'silent' })).lhr;
  await browser.close().catch(() => {});
  const cats = Object.values(r.categories);
  const failed = cats.flatMap((c) => c.auditRefs).filter((a) => a.weight && r.audits[a.id].score !== null && r.audits[a.id].score < .9).map((a) => `${a.id} ${r.audits[a.id].displayValue ?? ''}`);
  console.log(paths[0], cats.map((c) => `${c.title} ${Math.round(c.score * 100)}`).join(', '), process.env.ONE === 'performance' ? TIMES.map((a) => r.audits[a].displayValue).join(' / ') + ` ${Math.round(r.audits['total-byte-weight'].numericValue / 1024)} KB` : '', failed.join('; '));
  process.exit(cats.some((c) => c.score < .95) ? 1 : 0);
}
let low = false;
const run = (path, ONE) => new Promise((done) => spawn(process.execPath, ['tests/speed.mjs', path], { env: { ...process.env, ONE }, stdio: 'inherit' }).on('exit', (code) => { if (code) low = true; done(); }));
// These don't depend on speed, so they can share the computer. The timing runs go one at a time.
const queue = [...paths];
await Promise.all([1, 2, 3, 4].map(async () => { while (queue.length) await run(queue.shift(), 'accessibility,best-practices,seo'); }));
console.log('First paint / largest paint / blocking time / layout shift, size');
for (const p of paths) await run(p, 'performance');
process.exit(low ? 1 : 0);
