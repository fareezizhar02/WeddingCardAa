// Makes every app and browser icon from logo.png, without the name below the
// emblem: it would be unreadable that small.
// Usage: node icons.js     Needs `npm install` in ../art first.
// Set CHROME to use another browser path.
const fs = require('fs'), path = require('path');
const puppeteer = require('../art/node_modules/puppeteer-core');

const chrome = process.env.CHROME ?? 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const root = path.join(__dirname, '../..');
// The emblem in logo.png.
const emblem = { x: 801, y: 415, size: 648 };
const pngSize = (file) => fs.readFileSync(file).readUInt32BE(16);

const jobs = [['web/favicon.png', 48, 0.98]];
for (const size of [192, 512]) {
  jobs.push([`web/icons/Icon-${size}.png`, size, 0.84]);
  // Phones may cut these to a circle.
  jobs.push([`web/icons/Icon-maskable-${size}.png`, size, 0.66]);
}
const android = 'android/app/src/main/res', ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const dir of fs.readdirSync(path.join(root, android)).filter((d) => d.startsWith('mipmap')))
  jobs.push([`${android}/${dir}/ic_launcher.png`, 0, 0.84]);
for (const file of fs.readdirSync(path.join(root, ios)).filter((f) => f.endsWith('.png')))
  jobs.push([`${ios}/${file}`, 0, 0.84]);

(async () => {
  const browser = await puppeteer.launch({ executablePath: chrome });
  try {
    const page = await browser.newPage();
    await page.setViewport({ width: 1100, height: 1100 });
    await page.setContent('<body style="margin:0;background:#fff"><canvas id="c" style="display:block"></canvas>');
    await page.evaluate(async (src) => {
      const image = new Image();
      image.src = src;
      await image.decode();
      window.logo = image;
    }, 'data:image/png;base64,' + fs.readFileSync(path.join(__dirname, 'logo.png'), 'base64'));
    for (const [file, fixed, fill] of jobs) {
      const target = path.join(root, file), size = fixed || pngSize(target);
      await page.evaluate((size, fill, { x, y, size: crop }) => {
        // Draw large, then halve step by step, so that thin lines stay smooth.
        let side = size;
        while (side < 700) side *= 2;
        let from = document.createElement('canvas');
        from.width = from.height = side;
        let g = from.getContext('2d');
        g.fillStyle = '#fff';
        g.fillRect(0, 0, side, side);
        g.imageSmoothingQuality = 'high';
        const scale = (side * fill) / crop, half = crop / 2 + 6, at = side / 2 - half * scale;
        // The background of the logo is not quite white.
        g.filter = 'brightness(1.03)';
        g.drawImage(window.logo, x - half, y - half, half * 2, half * 2, at, at, half * 2 * scale, half * 2 * scale);
        while (side > size) {
          side /= 2;
          const next = document.createElement('canvas');
          next.width = next.height = side;
          g = next.getContext('2d');
          g.imageSmoothingQuality = 'high';
          g.drawImage(from, 0, 0, side, side);
          from = next;
        }
        const c = document.getElementById('c');
        c.width = c.height = size;
        c.getContext('2d').drawImage(from, 0, 0);
      }, size, fill, emblem);
      await page.screenshot({ path: target, clip: { x: 0, y: 0, width: size, height: size } });
      console.log(file, size);
    }
  } finally {
    await browser.close();
  }
})();
