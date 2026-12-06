@echo off
REM Rhythmo kurulum (Windows): android/ios klasorlerini uretir, ayarlarini yapar. lib ve pubspec.yaml'a dokunmaz.
cd /d "%~dp0"
set ORG=com.grkmcomert
set BAK=%TEMP%\rythmo_bak

echo 1/6 Yedek aliniyor...
rmdir /s /q "%BAK%" 2>nul
mkdir "%BAK%"
xcopy /e /i /q lib "%BAK%\lib" >nul
copy /y pubspec.yaml "%BAK%\pubspec.yaml" >nul
copy /y README.md "%BAK%\README.md" >nul

echo 2/6 Platform klasorleri uretiliyor...
call flutter create --org %ORG% --project-name rythmo --platforms=android,ios .
if errorlevel 1 goto hata

echo 3/6 Kendi dosyalar geri yukleniyor...
rmdir /s /q lib
xcopy /e /i /q "%BAK%\lib" lib >nul
copy /y "%BAK%\pubspec.yaml" pubspec.yaml >nul
copy /y "%BAK%\README.md" README.md >nul
del /q test\widget_test.dart 2>nul

echo 4/6 Paketler indiriliyor...
call flutter pub get
if errorlevel 1 goto hata

echo 5/6 Android ve iOS ayarlari yapiliyor...
call dart tool\platform_setup.dart
if errorlevel 1 goto hata
call dart tool\i18n_apply.dart

echo 6/6 Ikon yerlestiriliyor...
call dart run flutter_launcher_icons

echo.
echo Hazir. Calistirmak icin: flutter run
goto son

:hata
echo.
echo Bir adim basarisiz oldu. Yukaridaki hatayi oku.
:son
