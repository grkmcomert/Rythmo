# Tanıtım karelerini müzikle birleştirip dikey mp4 (1080x1920, 30 fps, H.264) yapar.
#   dart tool/promo_music.dart                                        (tempolu müziği üretir: build/promo_music/music.wav)
#   flutter test tool/promo_test.dart --timeout=none                  (kareleri üretir: build/promo/frames)
#   powershell -ExecutionPolicy Bypass -File tool\promo_encode.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$ff = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source
if (-not $ff) {
  $ff = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter ffmpeg.exe -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $ff) { throw 'ffmpeg bulunamadi: winget install --id Gyan.FFmpeg -e' }
$music = 'build\promo_music\music.wav'
if (-not (Test-Path $music)) { $music = 'assets\audio\music.mp3' }
$frames = (Get-ChildItem 'build\promo\frames\f*.png').Count
$secs = [math]::Round($frames / 30, 2)
$fadeOut = [math]::Max(0, $secs - 1.4)
New-Item -ItemType Directory -Force -Path 'tanitim' | Out-Null
# Ses: videonun süresine kırp, kısa giriş/çıkış geçişi, Instagram için -14 LUFS.
& $ff -y -framerate 30 -i 'build\promo\frames\f%05d.png' -i $music `
  -filter_complex "[1:a]atrim=0:$secs,asetpts=PTS-STARTPTS,loudnorm=I=-14:TP=-1.5:LRA=7,afade=t=in:d=0.25,afade=t=out:st=${fadeOut}:d=1.4[a]" `
  -map 0:v -map '[a]' -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -ar 44100 -movflags +faststart -t $secs `
  'tanitim\rythmo_tanitim_dikey.mp4'
"Video: tanitim\rythmo_tanitim_dikey.mp4 ($secs sn, $frames kare, müzik: $music)"
