@echo off
title Marketplace App - Flutter Runner
color 0A

:: Add ADB and Flutter to PATH if not already present
set "PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools;C:\flutter_windows_3.38.9-stable\flutter\bin;%PATH%"

echo ===================================================
echo             Marketplace App Launcher
echo ===================================================
echo.
echo [1/2] Checking connected ADB devices...
adb devices
echo.

echo [2/2] Starting Flutter app on your mobile device...
cd /d "%~dp0marketplace_app"
flutter run

echo.
echo ===================================================
echo App execution ended.
echo ===================================================
pause
