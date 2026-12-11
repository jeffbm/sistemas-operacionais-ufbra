@echo off
setlocal
cd /d "%~dp0"
echo UFBRA - Aula 05 - demonstracao guiada
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0demo_aula05_windows.ps1"
set "rc=%errorlevel%"
pause
exit /b %rc%
