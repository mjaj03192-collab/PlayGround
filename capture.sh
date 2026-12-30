#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the source tree}"
case "$CAPTURE_URL" in http://*|https://*) ;; *) echo 'CAPTURE_URL must be an absolute HTTP(S) URL.' >&2; exit 1 ;; esac
case "$(cd "$(dirname "$CAPTURE_DIR")" && pwd)/$(basename "$CAPTURE_DIR")/" in
  "$PROJECT_DIR"/*) echo 'CAPTURE_DIR must be outside the project source tree.' >&2; exit 1 ;;
esac

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p node - "$CAPTURE_URL" "$CAPTURE_DIR" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

const runtime = path.join(process.env.HOME, '.local/share/omgithub-playwright');
const requireFromRuntime = createRequire(path.join(runtime, 'package.json'));
let chromium;
try {
  ({ chromium } = requireFromRuntime('playwright'));
} catch (error) {
  console.error(`Playwright runtime is unavailable: ${error.message}`);
  process.exit(75);
}

const [url, output] = process.argv.slice(2);
const configPath = path.join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json');
let config;
try {
  config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
} catch (error) {
  console.error(`Browser configuration is unavailable: ${error.message}`);
  process.exit(75);
}
if (process.platform === 'linux') {
  try { process.env.DISPLAY ||= ':' + fs.readFileSync(path.join(runtime, 'display'), 'utf8').trim(); }
  catch (error) { console.error(`Capture display is unavailable: ${error.message}`); process.exit(75); }
}

let browser;
let exitCode = 0;
const infrastructureFailure = error => {
  console.error(`Temporary browser/navigation failure: ${error.message}`);
  exitCode = 75;
};
const defect = message => {
  console.error(`Rendered app defect: ${message}`);
  exitCode = 1;
};

(async () => {
  try {
    try {
      browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 });
    } catch (error) {
      infrastructureFailure(error);
      return;
    }

    const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1 });
    page.setDefaultTimeout(30000);
    const pageErrors = [];
    page.on('pageerror', error => pageErrors.push(error.message));
    page.on('response', response => {
      if (response.status() >= 400 && new URL(response.url()).origin === new URL(url).origin) {
        pageErrors.push(`HTTP ${response.status()} for ${response.url()}`);
      }
    });

    let response;
    try {
      response = await page.goto(url, { waitUntil: 'load', timeout: 45000 });
    } catch (error) {
      infrastructureFailure(error);
      return;
    }
    if (!response || !response.ok()) {
      const status = response?.status();
      if (!response || [408, 429, 500, 502, 503, 504].includes(status)) {
        infrastructureFailure(new Error(`Preview navigation returned HTTP ${status || 'no response'}`));
      } else {
        defect(`Preview returned HTTP ${status}`);
      }
      return;
    }

    try {
      await page.locator('body').waitFor({ state: 'visible' });
      await page.waitForFunction(() => document.readyState === 'complete' && document.body && document.body.innerText.trim().length > 0);
      await page.evaluate(() => document.fonts.ready);
      await page.waitForFunction(() => {
        const canvas = document.querySelector('canvas');
        return !canvas || (canvas.width > 0 && canvas.height > 0);
      });
    } catch (error) {
      defect(`Page did not render visible content: ${error.message}`);
      return;
    }

    for (const [name, width, height] of [['desktop', 1440, 900], ['mobile', 390, 844]]) {
      try {
        await page.setViewportSize({ width, height });
        await page.waitForTimeout(500);
        const rendered = await page.evaluate(() => {
          const body = document.body;
          const canvas = document.querySelector('canvas');
          const text = body?.innerText?.trim() || '';
          if (!body || !text) return false;
          if (canvas) {
            const ctx = canvas.getContext('2d');
            if (!ctx || !canvas.width || !canvas.height) return false;
            const sample = ctx.getImageData(Math.floor(canvas.width / 2), Math.floor(canvas.height / 2), 1, 1).data;
            if (sample[3] === 0) return false;
          }
          return true;
        });
        if (!rendered) {
          defect(`${name} view has no rendered page/canvas content`);
          return;
        }
        if (pageErrors.length) {
          defect(pageErrors.join('; '));
          return;
        }
        await page.screenshot({ path: path.join(output, `final-${name}.png`), fullPage: false, timeout: 30000 });
        console.log(`Saved ${path.join(output, `final-${name}.png`)} (${width}x${height})`);
      } catch (error) {
        if (error.name === 'TimeoutError' || !browser.isConnected()) infrastructureFailure(error);
        else defect(`${name} screenshot failed: ${error.message}`);
        return;
      }
    }
  } catch (error) {
    defect(error.stack || error.message);
  } finally {
    if (browser) {
      try { await browser.close(); }
      catch (error) {
        console.error(`Could not close capture browser cleanly: ${error.message}`);
        if (exitCode === 0) exitCode = 75;
      }
    }
    process.exitCode = exitCode;
  }
})();
NODE
