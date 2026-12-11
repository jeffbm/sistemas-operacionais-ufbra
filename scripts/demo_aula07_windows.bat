@echo off
setlocal
cd /d "%~dp0"
echo UFBRA - Aula 07 - demonstracao guiada
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0demo_aula07_windows.ps1"
set "rc=%errorlevel%"
pause
exit /b %rc%
