# Runs the quality gates: generated code, formatting, strict analysis, tests.
# Exits non-zero on the first failure, so it can be used as a pre-commit hook
# or CI step. Windows twin of tool/check.sh: keep the steps in sync.
# Usage:  powershell -ExecutionPolicy Bypass -File tool/check.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# Find the Flutter SDK: PATH first, then FLUTTER_ROOT, then the SDK that
# `flutter pub get` recorded in .dart_tool/package_config.json.
function Find-FlutterBin {
    $cmd = Get-Command flutter -ErrorAction SilentlyContinue
    if ($cmd) { return Split-Path -Parent $cmd.Source }
    if ($env:FLUTTER_ROOT) { return Join-Path $env:FLUTTER_ROOT 'bin' }
    $config = Join-Path $root '.dart_tool/package_config.json'
    if (Test-Path $config) {
        $flutterRoot = (Get-Content $config -Raw | ConvertFrom-Json).flutterRoot
        if ($flutterRoot) { return Join-Path ([Uri]$flutterRoot).LocalPath 'bin' }
    }
    throw 'Flutter SDK not found. Add it to PATH or set FLUTTER_ROOT.'
}

$bin = Find-FlutterBin
$flutter = Join-Path $bin 'flutter.bat'
$dart = Join-Path $bin 'dart.bat'

function Invoke-Step([string]$name, [scriptblock]$step) {
    Write-Host "`n==> $name" -ForegroundColor Cyan
    & $step
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $name" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

Invoke-Step 'Generate localizations' { & $flutter gen-l10n | Out-Null }
Invoke-Step 'Format' { & $dart format --output=none --set-exit-if-changed lib test }
Invoke-Step 'Analyze' { & $flutter analyze --fatal-infos }
Invoke-Step 'Test' { & $flutter test }

Write-Host "`nAll checks passed." -ForegroundColor Green
