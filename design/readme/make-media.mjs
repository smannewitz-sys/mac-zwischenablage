// Erzeugt die Bilder für README und GitHub-Vorschau aus der Landingpage (docs/).
// Aufruf (im Repo-Hauptordner):  node design/readme/make-media.mjs
// Braucht: Node, Playwright mit Chromium, ffmpeg.
// Ergebnis: docs/assets/readme/demo.gif, docs/assets/readme/demo.png, design/readme/social-preview.png
import { createRequire } from 'node:module';
import { createServer } from 'node:http';
import { readFile, mkdir, rm, writeFile } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import { join, extname } from 'node:path';
import { tmpdir } from 'node:os';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');
const root = process.cwd();
const docs = join(root, 'docs');
const outDir = join(docs, 'assets', 'readme');
const types = { '.html': 'text/html', '.png': 'image/png', '.woff2': 'font/woff2', '.css': 'text/css', '.svg': 'image/svg+xml' };

const server = createServer(async (req, res) => {
  let p = decodeURIComponent(req.url.split('?')[0]);
  if (p.endsWith('/')) p += 'index.html';
  try {
    const base = p.startsWith('/design/') ? root : docs;
    const body = await readFile(join(base, p));
    res.writeHead(200, { 'content-type': types[extname(p)] || 'application/octet-stream' });
    res.end(body);
  } catch { res.writeHead(404); res.end(); }
}).listen(0);
const url = `http://127.0.0.1:${server.address().port}`;

const browser = await chromium.launch();
await mkdir(outDir, { recursive: true });

// ---------- Demo: nur die "Bühne" der Landingpage, in Szenen ----------
const page = await browser.newPage({ viewport: { width: 1000, height: 900 }, deviceScaleFactor: 1, reducedMotion: 'reduce' });
await page.goto(url + '/');
await page.evaluate(() => document.fonts.ready);
await page.addStyleTag({ content: `
  body > *:not(main), .skip, header.top, footer { display: none !important; }
  main section:not(.hero), .hero > :not(.stage) { display: none !important; }
  .stage { margin: 0 !important; width: 960px; max-width: none; border-radius: 0; box-shadow: none; border: 0; }
  .hero { padding: 0 !important; margin: 0 !important; }
  .wrap { padding: 0 !important; max-width: none !important; }
  main { padding: 0 !important; margin: 0 !important; }
  body { margin: 0; background: #000; }
  .keys-float kbd { transition: none; }
  .keys-float kbd.on { background: #0a84ff !important; color: #fff !important; border-color: #0a84ff !important; }
  .panel { transition: none; }
  .ins { color: #fff; background: rgba(10,132,255,.35); border-radius: 3px; }
`});
const stage = page.locator('.stage');
await stage.scrollIntoViewIfNeeded();

const setState = (s) => page.evaluate((s) => {
  const panel = document.querySelector('.panel');
  const keys = document.querySelector('.keys-float');
  const body = document.querySelector('.doc-window .body');
  const caret = body.querySelector('.caret');
  if (!window.__keysOrig) window.__keysOrig = keys.innerHTML;
  // Grundzustand
  keys.innerHTML = s.keys ? s.keys.map(k => `<kbd class="${s.on ? 'on' : ''}">${k}</kbd>`).join('') : '';
  keys.style.visibility = s.keys ? 'visible' : 'hidden';
  panel.style.opacity = s.panel ?? 0;
  panel.style.transform = s.panel === undefined || s.panel === 1 ? 'none' : `translateY(${(1 - s.panel) * 10}px) scale(${0.96 + 0.04 * s.panel})`;
  panel.querySelectorAll('li').forEach((li, i) => li.classList.toggle('sel', i === (s.sel ?? 0)));
  let ins = body.querySelector('.ins');
  if (s.inserted !== undefined) {
    if (!ins) { ins = document.createElement('span'); ins.className = 'ins'; caret.before(ins); }
    ins.textContent = s.inserted;
    ins.style.background = s.highlight ? '' : 'none';
  } else if (ins) ins.remove();
  caret.style.visibility = s.caret === false ? 'hidden' : 'visible';
}, s);

const scenes = [
  // [Zustand, Dauer in 1/100 s]
  [{ caret: true }, 70],
  [{ caret: false }, 50],
  [{ caret: true, keys: ['⌥', '⌘', 'V'] }, 45],
  [{ caret: true, keys: ['⌥', '⌘', 'V'], on: true }, 25],
  [{ caret: true, keys: ['⌥', '⌘', 'V'], on: true, panel: 0.4 }, 5],
  [{ caret: true, keys: ['⌥', '⌘', 'V'], on: true, panel: 0.8 }, 5],
  [{ caret: true, panel: 1, sel: 0 }, 110],
  [{ caret: true, panel: 1, sel: 4, keys: ['5'] }, 50],
  [{ caret: true, panel: 1, sel: 4, keys: ['5'], on: true }, 40],
  [{ caret: true, inserted: 'Mit freundlichen Grüßen', highlight: true }, 60],
  [{ caret: true, inserted: 'Mit freundlichen Grüßen' }, 80],
  [{ caret: false, inserted: 'Mit freundlichen Grüßen' }, 50],
  [{ caret: true, inserted: 'Mit freundlichen Grüßen' }, 90],
];
const tmp = join(tmpdir(), 'tenclip-demo-frames');
await rm(tmp, { recursive: true, force: true });
await mkdir(tmp, { recursive: true });
let concat = '';
for (let i = 0; i < scenes.length; i++) {
  await setState(scenes[i][0]);
  const f = join(tmp, `f${String(i).padStart(2, '0')}.png`);
  await stage.screenshot({ path: f });
  concat += `file '${f}'\nduration ${scenes[i][1] / 100}\n`;
}
concat += `file '${join(tmp, `f${String(scenes.length - 1).padStart(2, '0')}.png`)}'\n`;
await writeFile(join(tmp, 'list.txt'), concat);
// Standbild für README-Fallback / Social Media
await setState(scenes[6][0]);
await stage.screenshot({ path: join(outDir, 'demo.png') });
execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', join(tmp, 'list.txt'),
  '-vf', 'scale=800:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=full[p];[b][p]paletteuse=dither=sierra2_4a',
  '-loop', '0', join(outDir, 'demo.gif')]);

// ---------- Social Preview 1280×640 ----------
const sp = await browser.newPage({ viewport: { width: 1280, height: 640 }, deviceScaleFactor: 1 });
await sp.goto(url + '/design/readme/social-preview.html');
await sp.evaluate(() => document.fonts.ready);
await sp.screenshot({ path: join(root, 'design', 'readme', 'social-preview.png') });

await browser.close();
server.close();
console.log('fertig');
