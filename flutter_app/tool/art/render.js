// Renders every piece in art.html to ../../assets/art/<id>.webp.
// Usage: node render.js [text]     Only pieces whose id contains the text.
// Set CHROME to use another browser path.
const fs = require('fs'), http = require('http'), path = require('path');
const puppeteer = require('puppeteer-core');

const chrome = process.env.CHROME ?? 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const out = path.join(__dirname, '../../assets/art');
const roots = {
  '/three/': path.join(__dirname, 'node_modules/three'),
  '/fonts/': path.join(__dirname, '../../assets/fonts'),
};
const types = { '.html': 'text/html', '.js': 'text/javascript' };

const server = http.createServer((req, res) => {
  const prefix = Object.keys(roots).find((p) => req.url.startsWith(p));
  const file = prefix ? path.join(roots[prefix], req.url.slice(prefix.length)) : path.join(__dirname, req.url);
  fs.readFile(file, (err, data) => {
    res.writeHead(err ? 404 : 200, { 'Content-Type': types[path.extname(file)] ?? 'application/octet-stream' });
    res.end(data);
  });
});

server.listen(0, '127.0.0.1', async () => {
  const browser = await puppeteer.launch({
    executablePath: chrome,
    args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
  });
  try {
    const page = await browser.newPage();
    page.on('pageerror', (e) => console.error('PAGE', e.message));
    await page.setViewport({ width: 700, height: 900, deviceScaleFactor: 2.5 });
    await page.goto(`http://127.0.0.1:${server.address().port}/art.html`);
    await page.waitForFunction(() => window.done, { timeout: 90000 });
    fs.mkdirSync(out, { recursive: true });
    for (const id of await page.evaluate(() => window.done)) {
      if (!id.includes(process.argv[2] ?? '')) continue;
      const file = path.join(out, `${id}.webp`);
      await (await page.$(`#${id}`)).screenshot({ path: file, type: 'webp', quality: 88, omitBackground: true });
      console.log(id, Math.round(fs.statSync(file).size / 1024), 'KB');
    }
  } finally {
    await browser.close();
    server.close();
  }
});
