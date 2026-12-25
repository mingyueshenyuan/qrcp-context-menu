@echo off
REM Double-click to install "QR Code Share" into Windows right-click menu (current user, no admin needed).
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" %*
pause
