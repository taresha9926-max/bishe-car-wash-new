@echo off
cd /d "%~dp0e2e"
rem Browser checks of the web app (phone and laptop). First run installs Playwright.
rem Check another site:  set BISHE_URL=https://your-test-site  then run this file.
if not exist node_modules (
  call npm install
  call npx playwright install chromium
)
call npx playwright test --project=phone --project=laptop > "..\.scratch\browser_checks.txt" 2>&1
type "..\.scratch\browser_checks.txt"
echo.
echo Pictures and the full report: e2e\report\index.html
pause
