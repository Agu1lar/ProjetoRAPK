Param(
    [string]$SymbolDir = ".\\build\\symbols"
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$fullSymbol = Resolve-Path (Join-Path $root $SymbolDir) -ErrorAction SilentlyContinue
if (-not $fullSymbol) { New-Item -ItemType Directory -Path $SymbolDir -Force | Out-Null }

Write-Host "Building Flutter release APK with Dart obfuscation and split debug info..."
flutter build apk --release --obfuscate --split-debug-info=$SymbolDir
Write-Host "Build complete. Symbols saved to: $SymbolDir"
Write-Host "Set the following environment variables to sign with your keystore: RELEASE_KEYSTORE_PATH, RELEASE_KEYSTORE_PASSWORD, RELEASE_KEY_ALIAS, RELEASE_KEY_PASSWORD"