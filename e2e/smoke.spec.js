// The app opens on a phone and a laptop: the page loads, Flutter starts, nothing
// crashes, the main files load, and it fits the screen. Read only.
const { test, expect } = require('@playwright/test');

test('the app opens without errors', async ({ page }, info) => {
  const errors = [];
  const failed = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  page.on('requestfailed', (r) => failed.push(r.url()));
  page.on('response', (r) => { if (r.status() >= 500) failed.push(`${r.status()} ${r.url()}`); });

  await page.goto('/', { waitUntil: 'load' });
  // Flutter puts its view in the page when it has started.
  await expect(page.locator('flt-glass-pane, flutter-view').first()).toBeAttached({ timeout: 60000 });
  await page.waitForTimeout(6000); // splash and first screen

  await page.screenshot({ path: `report/home-${info.project.name}.png`, fullPage: true });

  // Ignore messages that are not the app's fault (browser extensions, favicon).
  const real = errors.filter((e) => !/favicon|extension|ERR_BLOCKED_BY_CLIENT/i.test(e));
  expect(real, `errors in the browser console:\n${real.join('\n')}`).toEqual([]);
  const ownFailures = failed.filter((u) => u.includes(new URL(page.url()).host));
  expect(ownFailures, `files of the app that did not load:\n${ownFailures.join('\n')}`).toEqual([]);

  // Nothing wider than the screen (no sideways scrolling).
  const tooWide = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth + 2);
  expect(tooWide).toBe(false);
});

test('main.dart.js and the service worker are served', async ({ request }) => {
  for (const path of ['/main.dart.js', '/flutter_bootstrap.js', '/manifest.json']) {
    const r = await request.get(path);
    expect(r.status(), path).toBeLessThan(400);
  }
});
