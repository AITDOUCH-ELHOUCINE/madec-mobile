# Builds the Android APK (see BUILD_APK.md).
#   .\scripts\build_apk.ps1 -ApiBaseUrl "https://mymadec.madec.ma:10843" -MediaBaseUrl "https://mymadec.madec.ma:10843"
#   .\scripts\build_apk.ps1 -ApiBaseUrl "https://api.exemple.ma" -MediaBaseUrl "https://api.exemple.ma" -SkipAnalyze
param(
    [Parameter(Mandatory = $true)][string]$ApiBaseUrl,
    [Parameter(Mandatory = $true)][string]$MediaBaseUrl,
    [switch]$SkipAnalyze
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not (Test-Path "android\app\google-services.json")) {
    throw "android\app\google-services.json is missing (Firebase file of com.mymadec.mobile, see BUILD_APK.md)."
}
if ((Get-Content "android\app\google-services.json" -Raw) -notmatch '"package_name"\s*:\s*"com\.mymadec\.mobile"') {
    Write-Warning "google-services.json is not for com.mymadec.mobile: the build may fail and push will not work."
}

$insecure = ($ApiBaseUrl.StartsWith("http://") -or $MediaBaseUrl.StartsWith("http://"))
Write-Host "==> API   : $ApiBaseUrl"
Write-Host "==> Media : $MediaBaseUrl"
if ($insecure) { Write-Warning "HTTP (not HTTPS) server: ALLOW_INSECURE_HTTP=true is passed." }

flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }

if (-not $SkipAnalyze) {
    Write-Host "==> flutter analyze (errors stop the build)"
    $report = flutter analyze --no-pub 2>&1 | Out-String
    if ($report -match "(?m)^\s*error\s+-") { Write-Host $report; throw "flutter analyze found errors" }
}

flutter build apk --release --split-per-abi --obfuscate "--split-debug-info=build/debug-info" `
    "--dart-define=API_BASE_URL=$ApiBaseUrl" `
    "--dart-define=MEDIA_BASE_URL=$MediaBaseUrl" `
    "--dart-define=ALLOW_INSECURE_HTTP=$($insecure.ToString().ToLower())"
if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }

$out = "build\app\outputs\flutter-apk"
$arm64 = Join-Path $out "app-arm64-v8a-release.apk"
$final = Join-Path $out "myMadec.apk"
Copy-Item $arm64 $final -Force
Write-Host ""
Write-Host "APK ready: $((Resolve-Path $final).Path)  ($([math]::Round((Get-Item $final).Length / 1MB, 1)) MB)"
