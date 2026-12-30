@echo off
setlocal
if exist "%~dp0..\START-ENGRAM-NDIV.bat" (
    call "%~dp0..\START-ENGRAM-NDIV.bat" %*
    exit /b %ERRORLEVEL%
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0bootstrap_ndiv.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%
