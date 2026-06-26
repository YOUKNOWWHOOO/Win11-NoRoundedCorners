@echo off
chcp 65001 >nul

:: Wrapper: check admin, call disable.ps1

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Administrator privileges required.
    echo Close this window, then right-click this file and select
    echo "Run as administrator".
    echo.
    pause
    exit /b
)

cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\disable.ps1"
pause
