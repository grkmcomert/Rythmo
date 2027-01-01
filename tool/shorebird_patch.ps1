# Kod her iki platformda da GitHub main dalindaki ayni commit'ten gelir.
param([switch]$Check)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location -LiteralPath $root
$repo = 'grkmcomert/Rythmo'
$appId = '376146c2-0b32-4a04-9836-e3858a94b5c5'
$dev = "$env:USERPROFILE\dev"
$env:CI = 'true'
$env:Path = "$env:USERPROFILE\.shorebird\bin;$env:Path"

function Invoke-CheckedGit {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw 'Git islemi basarisiz.' }
}
$origin = Invoke-CheckedGit remote get-url origin
if ($origin -notin @("https://github.com/$repo.git", "https://github.com/$repo", "git@github.com:$repo.git")) {
    throw 'GitHub deposu eslesmedi.'
}
Invoke-CheckedGit fetch --quiet origin refs/heads/main
$sha = Invoke-CheckedGit rev-parse --verify 'FETCH_HEAD^{commit}'
$config = Invoke-CheckedGit show "$($sha):shorebird.yaml"
if (-not ($config -match "^app_id:\s*$appId\s*$")) { throw 'Shorebird uygulama kimligi eslesmedi.' }
Write-Host "$repo main: $sha"
$json = & shorebird.ps1 releases list --app-id=$appId --json
if ($LASTEXITCODE -ne 0) { throw 'Shorebird surumleri alinamadi. shorebird login ile oturumu kontrol edin.' }
$releases = ($json | ConvertFrom-Json).data.releases
$targets = @{}
foreach ($platform in 'ios','android') {
    $latest = $releases | Where-Object { $_.platform_statuses.$platform -eq 'active' } |
        Sort-Object updated_at -Descending | Select-Object -First 1
    if ($latest) {
        $targets[$platform] = $latest.version
        Write-Host "$platform -> $($latest.version) (stable)"
    } else {
        Write-Warning "$platform atlandi. Once Shorebird ile bir magaza surumu olusturun."
    }
}
if ($Check) { Write-Host 'Kontrol tamam. Yama gonderilmedi.'; exit 0 }
if (!$targets.Count) { throw 'Hedef surum yok. Yama gonderilmedi.' }

$failed = @()
if ($targets.ios) {
    try {
        $run = & gh workflow run shorebird-ios.yml --repo $repo --ref main -f "source=$sha" -f "release=$($targets.ios)"
        if ($LASTEXITCODE -ne 0) { throw 'GitHub Actions baslatilamadi.' }
        Write-Host "iOS kuyruga alindi. Sonucu GitHub Actions'tan kontrol edin: $run"
    } catch { $failed += 'iOS'; Write-Warning $_ }
}
if ($targets.android) {
    $dir = Join-Path $env:TEMP ("sb-" + [guid]::NewGuid().ToString('N'))
    try {
        if (Test-Path "$dev\jdk-21.0.13.1+2") { $env:JAVA_HOME = "$dev\jdk-21.0.13.1+2" }
        if (Test-Path "$dev\android-sdk") { $env:ANDROID_HOME = "$dev\android-sdk" }
        $env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
        $env:Path = "$env:JAVA_HOME\bin;$env:Path"
        Invoke-CheckedGit worktree add --quiet --detach $dir $sha
        try {
            foreach ($file in 'android\key.properties','android\app\upload-keystore.jks','inceleme_kodu.json') {
                if (Test-Path -LiteralPath "$dir\$file") { throw "Gizli dosya Git'te olmamali: $file" }
                Copy-Item -LiteralPath "$root\$file" -Destination "$dir\$file"
            }
            Set-Location -LiteralPath $dir
            & shorebird.ps1 patch android "--release-version=$($targets.android)" --track=stable --dart-define-from-file=inceleme_kodu.json
            if ($LASTEXITCODE -ne 0) { throw 'Android yamasi olusturulamadi.' }
            Write-Host 'Android islemi tamamlandi.'
        } finally {
            Set-Location -LiteralPath $root
            Invoke-CheckedGit worktree remove --force $dir
        }
    } catch { $failed += 'Android'; Write-Warning $_ }
}
if ($failed.Count) { throw "Basarisiz: $($failed -join ', ')" }
