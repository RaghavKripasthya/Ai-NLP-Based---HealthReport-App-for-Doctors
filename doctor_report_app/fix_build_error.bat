@echo off
echo ========================================
echo  Doctor Report App - Build Error Fix
echo ========================================
echo.

echo [1/6] Killing all related processes...
taskkill /f /im flutter.exe >nul 2>&1
taskkill /f /im dart.exe >nul 2>&1
taskkill /f /im java.exe >nul 2>&1
taskkill /f /im gradle.exe >nul 2>&1
taskkill /f /im studio64.exe >nul 2>&1
taskkill /f /im idea64.exe >nul 2>&1
taskkill /f /im Code.exe >nul 2>&1
echo Processes killed.

echo.
echo [2/6] Waiting 3 seconds for processes to fully terminate...
timeout /t 3 /nobreak >nul

echo.
echo [3/6] Cleaning Flutter...
flutter clean
echo Flutter cleaned.

echo.
echo [4/6] Manually removing build directories...
if exist "build" (
    echo Removing build directory...
    rmdir /s /q "build" >nul 2>&1
    echo Build directory removed.
) else (
    echo Build directory not found.
)

if exist ".dart_tool" (
    echo Removing .dart_tool directory...
    rmdir /s /q ".dart_tool" >nul 2>&1
    echo .dart_tool directory removed.
) else (
    echo .dart_tool directory not found.
)

echo.
echo [5/6] Getting Flutter dependencies...
flutter pub get
echo Dependencies updated.

echo.
echo [6/6] Building the app...
echo.
echo ========================================
echo  Starting Flutter App
echo ========================================
flutter run

echo.
echo Build process completed!
pause




