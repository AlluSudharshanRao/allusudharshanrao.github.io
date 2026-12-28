/** Checks the built site in Chrome: npm run build, then npm test. Set CHROME if Chrome is somewhere unusual. */
import { createServer } from 'node:http';
import { readFile, readdir, stat } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { extname, join } from 'node:path';
import puppeteer from 'puppeteer-core';

const DIST = 'dist', TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.webp': 'image/webp', '.woff2': 'font/woff2', '.pdf': 'application/pdf', '.xml': 'application/xml' };
const chrome = process.env.CHROME ?? ['C:/Program Files/Google/Chrome/Application/chrome.exe', '/usr/bin/google-chrome', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(existsSync);
const server = createServer(async (q, r) => {
  let f = join(DIST, decodeURIComponent(q.url.split('?')[0])); if (f.endsWith('/') || f.endsWith('\\')) f += 'index.html';
  try { r.writeHead(200, { 'Content-Type': TYPES[extname(f)] ?? 'text/plain' }).end(await readFile(f)); } catch { r.writeHead(404).end('not found'); }
}).listen(0);
const base = `http://localhost:${server.address().port}`;
const files = (await readdir(DIST, { recursive: true })).map((f) => f.replaceAll('\\', '/'));
const pages = files.filter((f) => /(^|\/)index\.html$/.test(f)).map((f) => '/' + f.replace(/index\.html$/, '')).concat('/404.html');
const problems = [], bad = (page, what) => problems.push(`${page}: ${what}`);

// Links and addresses
const exists = (p) => existsSync(join(DIST, p.endsWith('/') ? p + 'index.html' : p));
for (const f of files.filter((f) => f.endsWith('.html'))) {
  const s = await readFile(join(DIST, f), 'utf8');
  for (const [, h] of s.matchAll(/(?:href|src)="(\/[^"]*)"/g)) {
    const [p, id] = h.split('#');
    if (!exists(p)) bad(f, `broken link ${h}`);
    else if (id && !(await readFile(join(DIST, p.endsWith('/') ? p + 'index.html' : p), 'utf8')).includes(`id="${id}"`)) bad(f, `no such section ${h}`);
  }
  for (const [, set] of s.matchAll(/srcset="([^"]*)"/g)) for (const src of set.split(', ')) if (!exists(src.split(' ')[0])) bad(f, `missing picture ${src}`);
  for (const [, src] of s.matchAll(/url\(["']?(\/[^)"']+)/g)) if (!exists(src)) bad(f, `missing file ${src}`);
  if (/href="#"/.test(s)) bad(f, 'link that goes nowhere');
}

const browser = await puppeteer.launch({ executablePath: chrome, headless: true, args: process.env.CI ? ['--no-sandbox'] : [] });
const axe = await readFile('node_modules/axe-core/axe.min.js', 'utf8');
async function check(path) {
  const page = await browser.newPage();
  page.on('pageerror', (e) => bad(path, `script error: ${e.message}`));
  page.on('console', (m) => m.type() === 'error' && bad(path, `console: ${m.text()}`));
  for (const scheme of ['light', 'dark']) {
    await page.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: scheme }, { name: 'prefers-reduced-motion', value: 'reduce' }]);
    await page.setViewport({ width: scheme === 'light' ? 1440 : 375, height: 900 });
    await page.goto(base + path, { waitUntil: 'load' });
    await page.evaluate(axe);
    const r = await page.evaluate(() => axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] }));
    for (const v of r.violations) bad(path, `${scheme} ${v.id}: ${v.help} (${v.nodes.length}) ${v.nodes.slice(0, 2).map((n) => n.target + ' ' + (n.any[0]?.message ?? '').slice(0, 140)).join(' | ')}`);
  }
  for (const width of [320, 375, 768, 1024, 1440]) {
    await page.setViewport({ width, height: 900 });
    const over = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    if (over > 0) bad(path, `${over}px too wide at ${width}`);
    // The homepage hides what sticks out, so look at its parts.
    const cut = path === '/' && await page.evaluate(() => [...document.querySelectorAll('.first :is(a, button, p, b, small)')].filter((e) => e.offsetWidth && e.getBoundingClientRect().right > innerWidth).map((e) => e.textContent.trim()));
    if (cut.length) bad(path, `cut off at ${width}: ${cut.join(', ')}`);
  }
  // Every card and box fits on one screen. Heights are what is left after the browser's own bars.
  for (const [width, height] of [[1280, 585], [1366, 625], [1440, 760], [1024, 650], [768, 950], [390, 664], [375, 630], [360, 600]]) {
    await page.setViewport({ width, height });
    await page.evaluate(() => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))));
    const tall = await page.evaluate(() => [...document.querySelectorAll('.card, .run, .lab > div')].filter((c) => parseFloat(getComputedStyle(c).borderTopWidth) > 0 && c.offsetHeight > innerHeight - 16).map((c) => `${c.querySelector('h2,h3')?.textContent.trim() ?? c.className} ${c.offsetHeight}px`));
    // The homepage never scrolls.
    const whole = path === '/' && await page.evaluate(() => document.documentElement.scrollHeight);
    if (whole > height) bad(path, `${whole}px tall on a ${width}x${height} screen`);
    if (tall.length) bad(path, `taller than a ${width}x${height} screen: ${tall.join(', ')}`);
  }
  // Without JavaScript the text must still be there.
  const withJs = await page.evaluate(() => { const m = document.querySelector('main').cloneNode(true); m.querySelectorAll('script, .sr').forEach((x) => x.remove()); return m.textContent.replace(/\s+/g, ' ').length; });
  await page.setJavaScriptEnabled(false); await page.goto(base + path, { waitUntil: 'load' });
  const seen = await page.$eval('main', (m) => m.innerText.trim().length);
  if (seen < withJs * .6) bad(path, `only ${seen} of ${withJs} characters visible without JavaScript`);
  await page.close();
}
const queue = [...pages];
await Promise.all(Array.from({ length: 4 }, async () => { while (queue.length) await check(queue.shift()); }));

// Quick menu: open with the keyboard, search, go
const page = await browser.newPage(); await page.goto(base + '/', { waitUntil: 'load' });
await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
await page.keyboard.type('jobdx'); await Promise.all([page.waitForNavigation({ timeout: 5000 }).catch(() => {}), page.keyboard.press('Enter')]);
if (!page.url().endsWith('/work/jobdx/')) bad('menu', `Enter went to ${page.url()}`);
await browser.close(); server.close();
const size = async (f) => (await stat(join(DIST, f))).size;
console.log(`${pages.length} pages checked. Landing page HTML ${Math.round(await size('index.html') / 1024)} KB.`);
console.log(problems.length ? problems.join('\n') : 'No problems found.');
process.exit(problems.length ? 1 : 0);
