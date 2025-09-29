# Doctor Report App - Build Error Fix Script
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Doctor Report App - Build Error Fix" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[1/6] Killing all related processes..." -ForegroundColor Yellow
Get-Process | Where-Object {$_.ProcessName -match "flutter|dart|java|gradle|studio|idea|code"} | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host "Processes killed." -ForegroundColor Green

Write-Host ""
Write-Host "[2/6] Waiting 3 seconds for processes to fully terminate..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

Write-Host ""
Write-Host "[3/6] Cleaning Flutter..." -ForegroundColor Yellow
flutter clean
Write-Host "Flutter cleaned." -ForegroundColor Green

Write-Host ""
Write-Host "[4/6] Manually removing build directories..." -ForegroundColor Yellow
if (Test-Path "build") {
    Write-Host "Removing build directory..." -ForegroundColor Yellow
    Remove-Item -Path "build" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Build directory removed." -ForegroundColor Green
} else {
    Write-Host "Build directory not found." -ForegroundColor Gray
}

if (Test-Path ".dart_tool") {
    Write-Host "Removing .dart_tool directory..." -ForegroundColor Yellow
    Remove-Item -Path ".dart_tool" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host ".dart_tool directory removed." -ForegroundColor Green
} else {
    Write-Host ".dart_tool directory not found." -ForegroundColor Gray
}

Write-Host ""
Write-Host "[5/6] Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get
Write-Host "Dependencies updated." -ForegroundColor Green

Write-Host ""
Write-Host "[6/6] Building the app..." -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Starting Flutter App" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
flutter run

Write-Host ""
Write-Host "Build process completed!" -ForegroundColor Green
Read-Host "Press Enter to continue"




