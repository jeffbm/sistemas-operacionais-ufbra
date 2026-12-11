@echo off
setlocal
cd /d "%~dp0"
where java >nul 2>&1 || (echo Instale previamente JDK 11 ou superior. & pause & exit /b 1)
chcp 65001 >nul
java -Dfile.encoding=UTF-8 DemoThreads.java
set "rc=%errorlevel%"
pause
exit /b %rc%
