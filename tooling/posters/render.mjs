// Turns build/shots (tooling/screenshots.sh) into the 1242x1656 posters in docs/images.
//   npm i playwright-core && node tooling/posters/render.mjs   (CHROME=/path/to/chrome)
import { chromium } from 'playwright-core';
import { fileURLToPath } from 'node:url';

const here = fileURLToPath(new URL('.', import.meta.url));
const browser = await chromium.launch({ executablePath: process.env.CHROME, args: ['--allow-file-access-from-files'] });
const page = await browser.newPage({ viewport: { width: 1242, height: 1656 } });
for (const lang of ['zh', 'en']) {
  for (const [i, name] of ['cover', 'live', 'drawer', 'channels', 'themes', 'usage'].entries()) {
    await page.goto(`file://${here}poster.html?lang=${lang}&name=${name}`, { waitUntil: 'networkidle' });
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: `${here}../../docs/images/${lang}-${i + 1}-${name}.png` });
  }
}
await browser.close();
