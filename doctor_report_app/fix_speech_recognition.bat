@echo off
echo ========================================
echo Fixing Speech Recognition Issues
echo ========================================
echo.

echo Step 1: Cleaning Flutter cache...
flutter clean
if %errorlevel% neq 0 (
    echo Error: Failed to clean Flutter cache
    pause
    exit /b 1
)

echo.
echo Step 2: Getting Flutter dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo.
    echo Error: Failed to get dependencies
    echo This might be due to:
    echo - Internet connection issues
    echo - Firewall blocking downloads
    echo - Antivirus software interference
    echo.
    echo Please try running manually:
    echo flutter pub get
    echo.
    pause
    exit /b 1
)

echo.
echo Step 3: Verifying speech_to_text package...
flutter pub deps | findstr speech_to_text
if %errorlevel% neq 0 (
    echo Warning: speech_to_text package not found in dependencies
) else (
    echo Success: speech_to_text package found
)

echo.
echo ========================================
echo Fix Complete!
echo ========================================
echo.
echo What was fixed:
echo 1. Restored SpeechToTextScreen class name
echo 2. Updated speech_to_text package to version 7.2.0
echo 3. Fixed compatibility issues with newer Flutter versions
echo.
echo Next steps:
echo 1. Try running the app again in Android Studio
echo 2. Navigate to Speech to Text screen
echo 3. Grant microphone permissions when prompted
echo 4. Test speech recognition
echo.
echo If you still have issues, the app will show a manual input option
echo.
pause






