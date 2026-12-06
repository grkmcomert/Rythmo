@echo off
setlocal
cd /d "%~dp0"
curl.exe -fsS --max-time 2 http://127.0.0.1:8765/ | findstr /C:"<title>Rhythmo</title>" >nul 2>&1
if not errorlevel 1 (
  start "" http://127.0.0.1:8765/
  exit /b 0
)
set "runtime=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies"
if exist "%runtime%\native\git\cmd\git.exe" set "PATH=%PATH%;%runtime%\native\git\cmd"
where py >nul 2>&1
if not errorlevel 1 (
  py -3 tool\web_preview.py --open
  goto done
)
where python >nul 2>&1
if not errorlevel 1 (
  python tool\web_preview.py --open
  goto done
)
if exist "%runtime%\python\python.exe" (
  "%runtime%\python\python.exe" tool\web_preview.py --open
  goto done
)
echo Python 3 bulunamadi.
pause
exit /b 1
:done
if errorlevel 1 pause
