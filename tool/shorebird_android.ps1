# Android: Shorebird ile yeni surum (release) ya da guncelleme (patch). Cift tiklanan .bat dosyalari bunu calistirir.
param([Parameter(Mandatory)][ValidateSet('release', 'patch')][string]$Mode, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot)
$dev = "$env:USERPROFILE\dev"
$env:JAVA_HOME = "$dev\jdk-21.0.13.1+2"
$env:ANDROID_HOME = "$dev\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:Path = "$env:USERPROFILE\.shorebird\bin;$env:JAVA_HOME\bin;$env:Path"
foreach ($f in 'android\key.properties', 'inceleme_kodu.json', 'shorebird.yaml') {
  if (-not (Test-Path $f)) { Write-Host "Eksik dosya: $f" -ForegroundColor Red; exit 1 }
}
# Inceleme kodu surumde ve guncellemede ayni olmali, yoksa Shorebird guncellemeyi reddeder.
$a = @($Mode, 'android')
if ($Mode -eq 'patch') { $a += '--release-version=latest', '--track=stable' }
if ($DryRun) { $a += '--dry-run' }
$a += '--dart-define-from-file=inceleme_kodu.json'
& shorebird.ps1 @a
if ($LASTEXITCODE -ne 0) { Write-Host "`nOLMADI. Yukaridaki hatayi Claude'a goster." -ForegroundColor Red; exit 1 }
if ($Mode -eq 'release') {
  Write-Host "`nTAMAM. Google Play'e yuklenecek dosya: build\app\outputs\bundle\release\app-release.aab" -ForegroundColor Green
} elseif (-not $DryRun) {
  Write-Host "`nTAMAM. Guncelleme Android kullanicilarina gonderildi." -ForegroundColor Green
}
