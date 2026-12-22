# Auto-increments patch & build number in pubspec.yaml and builds zylu-flutter-app-version<BUILD>.apk
$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$pubspecPath = Join-Path $projectRoot "pubspec.yaml"
$content = Get-Content $pubspecPath -Raw

if ($content -match '(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)') {
    $major = [int]$matches[1]
    $minor = [int]$matches[2]
    $patch = [int]$matches[3] + 1
    $build = [int]$matches[4] + 1
    $newVersion = "$major.$minor.$patch+$build"

    $updated = $content -replace '(?m)^version:\s*\d+\.\d+\.\d+\+\d+', "version: $newVersion"
    Set-Content -Path $pubspecPath -Value $updated -NoNewline
    Write-Host "Version bumped to $newVersion"
} else {
    throw "Could not parse version in pubspec.yaml"
}

$flutterBin = "C:\Users\Admin\Downloads\flutter_windows_3.50.4-stable\flutter\bin"
if (Test-Path "$flutterBin\flutter.bat") {
    $env:Path = "$flutterBin;" + $env:Path
}
$env:JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true -Djava.net.useSystemProxies=true"

Push-Location $projectRoot
try {
    flutter build apk --release
    $apkDir = Join-Path $projectRoot "build\app\outputs\flutter-apk"
    $srcApk = Join-Path $apkDir "app-release.apk"
    $destApk = Join-Path $apkDir "zylu-flutter-app-version$build.apk"
    Move-Item -Path $srcApk -Destination $destApk -Force
    Write-Host "Built: $destApk"
} finally {
    Pop-Location
}
