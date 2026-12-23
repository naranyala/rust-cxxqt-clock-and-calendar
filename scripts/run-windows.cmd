@echo off
setlocal

REM Usage:
REM   scripts\run-windows.cmd
REM   scripts\run-windows.cmd "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"

if not "%~1"=="" set "QMAKE=%~1"

if "%QMAKE%"=="" (
  for /f "delims=" %%i in ('where qmake 2^>nul') do (
    set "QMAKE=%%i"
    goto :found_qmake
  )
)

:found_qmake
if "%QMAKE%"=="" (
  echo Qt/qmake was not found.
  echo.
  echo Install Qt ^(with Qt Quick/QML^) and then either:
  echo   - add qmake to PATH
  echo   - set QMAKE to the full qmake.exe path
  echo   - pass the qmake path as the first argument
  echo.
  echo Example:
  echo   scripts\run-windows.cmd "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
  exit /b 1
)

for %%i in ("%QMAKE%") do set "QT_BIN=%%~dpi"
set "PATH=%QT_BIN%;%PATH%"

for /f "delims=" %%v in ('"%QMAKE%" -query QT_VERSION 2^>nul') do set "QT_VERSION=%%v"
for /f "tokens=1 delims=." %%m in ("%QT_VERSION%") do set "QT_VERSION_MAJOR=%%m"

echo Using QMAKE: %QMAKE%
if not "%QT_VERSION_MAJOR%"=="" echo Detected QT_VERSION_MAJOR: %QT_VERSION_MAJOR%
echo Running: cargo run --features gui
cargo run --features gui
exit /b %ERRORLEVEL%
