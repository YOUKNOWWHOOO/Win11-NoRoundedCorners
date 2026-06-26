@echo off
chcp 65001 >nul

:: Wrapper: call status.ps1 (no admin needed)

cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\status.ps1"
pause
