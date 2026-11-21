# ChatGPT ile çeviri döngüsü: parçaları sırayla panoya koyar, panoya kopyaladığın yanıtı doğrular ve kaydeder.
#   powershell -ExecutionPolicy Bypass -File tool\chatgpt_loop.ps1 -Code de
#   powershell -ExecutionPolicy Bypass -File tool\chatgpt_loop.ps1 -Code de -Mode kontrol
# Her parça için sen: Ctrl+V (ChatGPT'ye yapıştır), gönder, yanıttaki KOPYALA düğmesine bas. Gerisini bu betik yapar.
param(
  [Parameter(Mandatory = $true)][string]$Code,
  [ValidateSet('ceviri', 'kontrol')][string]$Mode = 'ceviri'
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$root = Split-Path -Parent $PSScriptRoot
$dart = (Get-Command dart -ErrorAction SilentlyContinue).Source
if (-not $dart) { $dart = Join-Path $env:USERPROFILE 'dev\flutter\bin\dart.bat' }
$kit = Join-Path $root 'tool\chatgpt_kit.dart'
$tmp = Join-Path ([IO.Path]::GetTempPath()) 'rythmo_chatgpt'
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pf = Join-Path $tmp 'prompt.txt'
$rf = Join-Path $tmp 'reply.txt'
$mf = Join-Path $tmp 'message.txt'

function Kit { param([string[]]$a) & $dart $kit @a }

if (-not (Test-Path (Join-Path $root 'i18n\chatgpt\manifest.json'))) { Kit @('prepare') | Out-Null }
$n = [int](Kit @('count', $Code, $Mode) | Select-Object -First 1)
$talimat = if ($Mode -eq 'ceviri') { 'talimat_ceviri.txt' } else { 'talimat_kontrol.txt' }

Write-Host ''
Write-Host "== $Code / $Mode : $n mesaj =="
Write-Host "1) ChatGPT'de YENİ bir sohbet aç. Önce şu dosyanın içeriğini yapıştırıp gönder: i18n\chatgpt\$talimat"
Write-Host "   (ChatGPT'de en güçlü / düşünen modeli seç; yanıtı bekle, 'Anladım' benzeri bir cevap verecektir.)"
[void](Read-Host "Talimatı gönderdiysen Enter'a bas")

for ($i = 1; $i -le $n; $i++) {
  $done = Kit @('done', $Code, $Mode, "$i") | Select-Object -First 1
  if ($done -match 'yes') { Write-Host "[$i/$n] zaten kabul edilmiş, atlandı"; continue }
  Kit @('prompt', $Code, $Mode, "$i", $pf) | Out-Null
  $text = [IO.File]::ReadAllText($pf, $utf8)
  Set-Clipboard -Value $text
  $baseline = $text
  Write-Host "[$i/$n] Parça panoda. ChatGPT'ye YAPIŞTIR (Ctrl+V) ve gönder. Yanıt bitince yanıttaki KOPYALA düğmesine bas."
  while ($true) {
    Start-Sleep -Milliseconds 700
    $c = Get-Clipboard -Raw -ErrorAction SilentlyContinue
    if (-not $c) { continue }
    if ($c -eq $baseline) { continue }
    $t = $c.TrimStart()
    if (-not ($t.StartsWith('{') -or $t.StartsWith('```'))) { continue }
    [IO.File]::WriteAllText($rf, $c, $utf8)
    Kit @('accept', $Code, $Mode, "$i", $rf, $mf) | Out-Null
    if ($LASTEXITCODE -eq 0) {
      [Console]::Beep(880, 150)
      Write-Host '   kabul edildi'
      break
    }
    $msg = [IO.File]::ReadAllText($mf, $utf8)
    Set-Clipboard -Value $msg
    $baseline = $msg
    [Console]::Beep(300, 300)
    Write-Host '   HATA var: düzeltme isteği panoya kopyalandı. ChatGPT''ye yapıştır, yeni yanıtı yine KOPYALA ile al.'
  }
}

Write-Host ''
Kit @('merge', $Code, $Mode)
if ($LASTEXITCODE -ne 0) { exit 1 }
& $dart (Join-Path $root 'tool\i18n_validate.dart') $Code | Select-Object -First 3
if ($Mode -eq 'ceviri') {
  Write-Host "Sıradaki adım: aynı dil için kontrol turu:  powershell -ExecutionPolicy Bypass -File tool\chatgpt_loop.ps1 -Code $Code -Mode kontrol"
} else {
  Write-Host "$Code incelendi. Bana '$Code bitti' yaz ya da çalıştır: dart tool\i18n_apply.dart"
}
