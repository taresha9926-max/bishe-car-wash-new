@echo off
REM ==================================================================
REM  BISHE Car Wash - build build\web for Vercel
REM  Reads the Supabase address and anon/publishable key from .env.release
REM  (that file is NOT in git). Without it the site would show
REM  "Station Terminal Not Configured", so this script stops instead.
REM ==================================================================
if not exist .env.release (
  echo Missing .env.release next to this file. Create it with two lines:
  echo SUPABASE_URL=https://YOUR-PROJECT.supabase.co
  echo SUPABASE_ANON_KEY=YOUR-ANON-OR-PUBLISHABLE-KEY
  exit /b 1
)
for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env.release") do set "%%A=%%B"
if "%SUPABASE_URL%"=="" (
  echo SUPABASE_URL is missing in .env.release
  exit /b 1
)
if "%SUPABASE_ANON_KEY%"=="" (
  echo SUPABASE_ANON_KEY is missing in .env.release
  exit /b 1
)
echo Building for %SUPABASE_URL%
flutter build web --release --dart-define=SUPABASE_URL=%SUPABASE_URL% --dart-define=SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY%
