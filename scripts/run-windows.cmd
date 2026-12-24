@echo off
REM Thin wrapper: all detection and environment setup lives in run-windows.ps1.
REM Examples:
REM   scripts\run-windows.cmd
REM   scripts\run-windows.cmd "C:\Qt\6.8.0\msvc2022_64\bin\qmake.exe"
REM   scripts\run-windows.cmd -Fallback
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-windows.ps1" %*
exit /b %ERRORLEVEL%
