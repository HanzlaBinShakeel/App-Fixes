# Flutter APK Build Script
# Make sure Flutter is installed and added to your PATH before running this script

Write-Host "Building Flutter APK..." -ForegroundColor Green

# Navigate to project directory
Set-Location $PSScriptRoot

# Get dependencies
Write-Host "`nStep 1: Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to get dependencies" -ForegroundColor Red
    exit 1
}

# Build APK
Write-Host "`nStep 2: Building APK..." -ForegroundColor Yellow
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✓ APK built successfully!" -ForegroundColor Green
    Write-Host "APK location: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Cyan
} else {
    Write-Host "`n✗ Build failed. Please check the error messages above." -ForegroundColor Red
    exit 1
}






