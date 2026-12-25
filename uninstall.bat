@echo off
REM Double-click to remove "QR Code Share" from Windows right-click menu.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\uninstall.ps1"
pause
