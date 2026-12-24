@echo off
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0scripts"
set "WIN_CMD=%SCRIPT_DIR%\run-windows.cmd"
set "WIN_PS1=%SCRIPT_DIR%\run-windows.ps1"

if not exist "%WIN_CMD%" (
    echo Missing Windows runner script: "%WIN_CMD%" 1>&2
    exit /b 1
)

if "%~1"=="" (
    call "%WIN_CMD%"
    exit /b %ERRORLEVEL%
)

REM Forward PowerShell flags (-QmakePath, -CargoArgs, -SkipMsvcEnv, etc.) directly.
set "FIRST=%~1"
if "%FIRST:~0,1%"=="-" (
    call "%WIN_CMD%" %*
    exit /b %ERRORLEVEL%
)

REM Treat plain positional arguments (e.g. build, build --release, test) as CargoArgs.
powershell -NoProfile -ExecutionPolicy Bypass -File "%WIN_PS1%" -CargoArgs "%*"
exit /b %ERRORLEVEL%
