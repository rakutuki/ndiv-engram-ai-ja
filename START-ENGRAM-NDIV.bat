@echo off
setlocal
set "SCRIPT=%~dp0templates\bootstrap_ndiv.ps1"
if not exist "%SCRIPT%" set "SCRIPT=%~dp0bootstrap_ndiv.ps1"
if not exist "%SCRIPT%" (
    echo [ERROR] Missing templates\bootstrap_ndiv.ps1. Extract the full ZIP archive first.
    pause
    exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%
