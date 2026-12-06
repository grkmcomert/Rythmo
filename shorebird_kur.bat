@echo off
REM Rhythmo Shorebird kurulumu (Windows). Bir kez calistirilir.
REM 1) Shorebird CLI yoksa kurar  2) Shorebird hesabina girer (tarayici acilir)
REM 3) shorebird init: shorebird.yaml olusturur ve pubspec.yaml assets'e ekler
REM 4) CI anahtari icin Shorebird konsolunu acar (Codemagic'te SHOREBIRD_TOKEN olacak)
setlocal
cd /d "%~dp0"
set "PATH=%USERPROFILE%\.shorebird\bin;%PATH%"

where shorebird >nul 2>&1
if errorlevel 1 (
  echo 1/4 Shorebird CLI kuruluyor...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://shorebird.dev/install.ps1 | iex"
  if errorlevel 1 goto hata
) else (
  echo 1/4 Shorebird CLI zaten kurulu.
)

echo 2/4 Shorebird hesabina giriliyor (tarayici acilabilir)...
call shorebird login
if errorlevel 1 goto hata

if exist shorebird.yaml (
  echo 3/4 shorebird.yaml zaten var, init atlaniyor.
) else (
  echo 3/4 Proje Shorebird'e baglaniyor...
  call shorebird init --display-name Rhythmo
  if errorlevel 1 goto hata
)

call shorebird doctor

echo 4/4 CI anahtari icin Shorebird konsolu aciliyor...
echo     Acilan sayfada bir servis hesabi anahtari (API key) olustur ve kopyala.
echo     Codemagic ^> Team settings ^> Global variables: grup adi "shorebird",
echo     degisken adi SHOREBIRD_TOKEN, Secure isaretli olsun.
call shorebird tokens create

echo.
echo Hazir. Simdi shorebird.yaml ve pubspec.yaml degisikligini commit'leyip push'la.
echo Magaza surumu: Codemagic'te "Rhythmo - iOS Shorebird surumu" is akisi.
echo Yama: "Rhythmo - iOS Shorebird yamasi" is akisi.
goto son

:hata
echo.
echo Bir adim basarisiz oldu. Yukaridaki hatayi oku.
:son
pause
