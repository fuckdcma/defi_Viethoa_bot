@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
python -X utf8 -u tools\update_scan.py
set "rc=%errorlevel%"
if /i not "%~1"=="--no-pause" pause
exit /b %rc%
