# Builds the signed, real-data APKs (docs/RELEASE_PLAN.md).
#
#   .\scripts\build-release.ps1                      # uses env/prod.json
#   .\scripts\build-release.ps1 -EnvFile env/dev.json
#
# It stops instead of producing an APK that must not be shared: a demo build,
# a debug-signed one, or one with the wrong version code.
param([string]$EnvFile = 'env/prod.json')

Set-Location (Join-Path $PSScriptRoot '..')

function Stop-Build([string]$Why) {
    Write-Host "Release build stopped: $Why" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $EnvFile)) { Stop-Build "$EnvFile is missing (see env/example.json)." }
if ((Get-Content $EnvFile -Raw | ConvertFrom-Json).BACKEND -ne 'supabase') {
    Stop-Build "$EnvFile must set BACKEND to supabase, otherwise this is a demo build."
}
if (-not (Test-Path 'android/key.properties')) {
    Stop-Build 'android/key.properties is missing, so the APK would be debug-signed.'
}

$version = Select-String -Path pubspec.yaml -Pattern '^version:\s*([^+\s]+)\+(\d+)' | Select-Object -First 1
if (-not $version) { Stop-Build 'pubspec.yaml needs a version like 1.0.0+1.' }
$name = $version.Matches[0].Groups[1].Value
$code = $version.Matches[0].Groups[2].Value

$sdkLine = Select-String -Path android/local.properties -Pattern '^sdk\.dir=(.+)$' | Select-Object -First 1
if (-not $sdkLine) { Stop-Build 'android/local.properties has no sdk.dir. Run flutter build once.' }
$sdk = $sdkLine.Matches[0].Groups[1].Value.Replace('\\', '\').Replace('\:', ':')
$tools = Get-ChildItem (Join-Path $sdk 'build-tools') -Directory |
    Sort-Object { [version]($_.Name -replace '-.*$') } | Select-Object -Last 1

flutter analyze
if ($LASTEXITCODE -ne 0) { Stop-Build 'flutter analyze reported issues.' }
flutter test
if ($LASTEXITCODE -ne 0) { Stop-Build 'tests failed.' }

# Without the -P flag, per-ABI APKs get version codes like 2001, and a later
# universal APK or app bundle would be rejected as a downgrade.
flutter build apk --release --split-per-abi "--dart-define-from-file=$EnvFile" -P force-version-code-ignoring-abi=true
if ($LASTEXITCODE -ne 0) { Stop-Build 'flutter build failed.' }

$out = 'build/release'
New-Item -ItemType Directory -Force $out | Out-Null
Remove-Item "$out/*.apk" -ErrorAction SilentlyContinue

foreach ($abi in 'arm64-v8a', 'armeabi-v7a') {
    $apk = "build/app/outputs/flutter-apk/app-$abi-release.apk"

    $certs = & (Join-Path $tools.FullName 'apksigner.bat') verify --print-certs $apk
    if ($LASTEXITCODE -ne 0) { Stop-Build "$abi APK has no valid signature." }
    if ($certs -match 'Android Debug') { Stop-Build "$abi APK is debug-signed. Check android/key.properties." }

    $badging = & (Join-Path $tools.FullName 'aapt.exe') dump badging $apk | Select-Object -First 1
    if ($badging -notmatch "versionCode='$code'") { Stop-Build "$abi APK has the wrong version code: $badging" }

    Copy-Item $apk "$out/aCICStance-$name-$abi.apk"
    $certs | Select-String 'SHA-1' | ForEach-Object { Write-Host "$abi $($_.Line)" }
}

Write-Host "Done. Version $name ($code):" -ForegroundColor Green
Get-ChildItem "$out/*.apk" | ForEach-Object { Write-Host "  $($_.FullName)" }
