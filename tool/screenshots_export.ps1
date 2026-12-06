# build/screenshots/<yerel>/*.png -> fastlane/screenshots/<yerel>/*.jpg (App Store PNG'de alfa kanalını kabul etmez).
# iPhone: 1.jpg..9.jpg (1290x2796)   iPad: ipad_1.jpg..ipad_9.jpg (2048x2732)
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
      $bmp.Save((Join-Path $out ($png.BaseName + '.jpg')), $codec, $params)
      $bmp.Dispose()
      $count++
    } finally { $img.Dispose() }
  }
}
"$count jpg -> $dst"
