@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0demo_aula02_windows.ps1" (
 echo Arquivo PS1 ausente. Extraia todo o pacote.
 pause
 exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0demo_aula02_windows.ps1" %*
set "rc=%errorlevel%"
pause
exit /b %rc%
