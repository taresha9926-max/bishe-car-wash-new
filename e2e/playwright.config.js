// Browser checks of the BISHE web app. The site to check comes from BISHE_URL
// (default: the live site, read only — the checks never sign in or save anything).
const { defineConfig, devices } = require('@playwright/test');
module.exports = defineConfig({
  testDir: '.',
  timeout: 90000,
  retries: 1,
  reporter: [['list'], ['html', { open: 'never', outputFolder: 'report' }]],
  use: { baseURL: process.env.BISHE_URL || 'https://bishecarwash.vercel.app', screenshot: 'on' },
  projects: [
    { name: 'phone', use: { ...devices['Pixel 7'] } },
    { name: 'laptop', use: { viewport: { width: 1366, height: 800 } } },
  ],
});
