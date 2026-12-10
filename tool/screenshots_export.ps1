# build/screenshots/<yerel>/*.png -> fastlane/screenshots/<yerel>/*.jpg (App Store PNG'de alfa kanalını kabul etmez).
# iPhone: 01.jpg..10.jpg (1290x2796)   iPad: ipad_01.jpg..ipad_10.jpg (2048x2732)
# Kullanım:  powershell -File tool/screenshots_export.ps1 [-Only ipad|iphone]
param([ValidateSet('all', 'ipad', 'iphone')][string]$Only = 'all')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'build\screenshots'
$dst = Join-Path $root 'fastlane\screenshots'
$codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$params = New-Object Drawing.Imaging.EncoderParameters 1
$params.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality, [long]92)
$count = 0
# Eski, sıfırsız adlar (1.jpg, ipad_1.jpg) kalırsa aynı görsel iki kez yüklenir.
Get-ChildItem $dst -Recurse -File -Filter *.jpg | Where-Object { $_.BaseName -match '^(ipad_)?[1-9]$' } | Remove-Item
foreach ($dir in Get-ChildItem $src -Directory) {
  foreach ($png in Get-ChildItem $dir.FullName -Filter *.png) {
    $isPad = $png.BaseName -like 'ipad_*'
    if (($Only -eq 'ipad' -and -not $isPad) -or ($Only -eq 'iphone' -and $isPad)) { continue }
    $img = [Drawing.Image]::FromFile($png.FullName)
    try {
      # Beyaz zemine çizerek alfayı kaldır.
      $bmp = New-Object Drawing.Bitmap $img.Width, $img.Height, ([Drawing.Imaging.PixelFormat]::Format24bppRgb)
      $g = [Drawing.Graphics]::FromImage($bmp)
      $g.Clear([Drawing.Color]::White)
      $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
      $g.Dispose()
      $out = Join-Path $dst $dir.Name
      New-Item -ItemType Directory -Force $out | Out-Null
      # fastlane deliver dosya adına göre sıralar: 01..10 (10, 1'den sonra gelmesin).
      $num = [int]($png.BaseName -replace '\D', '')
      $name = ($(if ($isPad) { 'ipad_' } else { '' })) + $num.ToString('00') + '.jpg'
      $bmp.Save((Join-Path $out $name), $codec, $params)
      $bmp.Dispose()
      $count++
    } finally { $img.Dispose() }
  }
}
"$count jpg -> $dst"
