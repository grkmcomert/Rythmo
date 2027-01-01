@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\shorebird_patch.ps1"
set "result=%ERRORLEVEL%"
pause
exit /b %result%
