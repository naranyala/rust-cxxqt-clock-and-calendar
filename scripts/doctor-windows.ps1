$ErrorActionPreference = "Continue"

Write-Host "== Rust/CXX-Qt environment check (Windows) =="

$cmd = Get-Command cargo -ErrorAction SilentlyContinue
if ($cmd) { Write-Host "cargo: $($cmd.Source)" } else { Write-Host "cargo: NOT FOUND" }

$cmd = Get-Command rustc -ErrorAction SilentlyContinue
if ($cmd) { Write-Host "rustc: $($cmd.Source)" } else { Write-Host "rustc: NOT FOUND" }

$cmd = Get-Command qmake -ErrorAction SilentlyContinue
if ($cmd) { Write-Host "qmake (PATH): $($cmd.Source)" } else { Write-Host "qmake (PATH): NOT FOUND" }

if ($env:QMAKE) {
    if (Test-Path $env:QMAKE) {
        Write-Host "QMAKE env: $env:QMAKE (exists)"
    } else {
        Write-Host "QMAKE env: $env:QMAKE (MISSING)"
    }
} else {
    Write-Host "QMAKE env: (not set)"
}

if (Test-Path "C:\Qt") {
    Write-Host "Qt candidates under C:\Qt:"
    Get-ChildItem -Path "C:\Qt" -Recurse -Filter "qmake.exe" -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match "\bin\qmake\.exe$" } |
        Select-Object -First 10 -ExpandProperty FullName
} else {
    Write-Host "C:\Qt: not found"
}

Write-Host ""
Write-Host "Next step (GUI):"
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1"
