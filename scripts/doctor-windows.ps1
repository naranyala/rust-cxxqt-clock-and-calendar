$ErrorActionPreference = "Continue"
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

Write-Host "== Rust/CXX-Qt environment check (Windows) =="

$cargo = Get-Command cargo -ErrorAction SilentlyContinue
if ($cargo) { Write-Host "cargo: $($cargo.Source)" } else { Write-Host "cargo: NOT FOUND" }

$rustc = Get-Command rustc -ErrorAction SilentlyContinue
if ($rustc) {
    Write-Host "rustc: $($rustc.Source)"
    $rustHost = (& rustc -vV | Where-Object { $_ -match '^host:' }) -replace '^host:\s*', ''
    Write-Host "rust host: $rustHost"
} else {
    Write-Host "rustc: NOT FOUND"
}

$qmakeOnPath = Get-Command qmake -ErrorAction SilentlyContinue
if ($qmakeOnPath) { Write-Host "qmake (PATH): $($qmakeOnPath.Source)" } else { Write-Host "qmake (PATH): NOT FOUND" }

if ($env:QMAKE) {
    if (Test-Path -LiteralPath $env:QMAKE) {
        Write-Host "QMAKE env: $env:QMAKE (exists)"
    } else {
        Write-Host "QMAKE env: $env:QMAKE (MISSING)"
    }
} else {
    Write-Host "QMAKE env: (not set)"
}

foreach ($rootName in @(".qt", "target\qt")) {
    $root = Join-Path $ProjectRoot $rootName
    if (Test-Path -LiteralPath $root) {
        Write-Host "Local kits under $rootName`:"
        Get-ChildItem -LiteralPath $root -Recurse -Filter "qmake.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match '\\bin\\qmake\.exe$' } |
            Select-Object -First 10 -ExpandProperty FullName
    }
}

foreach ($root in @("C:\Qt", "C:\Program Files\Qt")) {
    if (Test-Path -LiteralPath $root) {
        Write-Host "Qt candidates under $root`:"
        Get-ChildItem -LiteralPath $root -Recurse -Filter "qmake.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match '\\bin\\qmake\.exe$' } |
            Select-Object -First 10 -ExpandProperty FullName
    } else {
        Write-Host "$root`: not found"
    }
}

$vswhere = "C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path -LiteralPath $vswhere) {
    $vcvars = & $vswhere -latest -products * `
        -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
        -find VC\Auxiliary\Build\vcvars64.bat 2>$null | Select-Object -First 1
    if ($vcvars) { Write-Host "MSVC vcvars64: $vcvars" } else { Write-Host "MSVC vcvars64: NOT FOUND" }
} else {
    Write-Host "MSVC vswhere: NOT FOUND"
}

$cargoConfig = Join-Path $ProjectRoot ".cargo\config.toml"
if (Test-Path -LiteralPath $cargoConfig) {
    Write-Host ".cargo/config.toml: present"
} else {
    Write-Host ".cargo/config.toml: (not present)"
}

Write-Host ""
Write-Host "Next step (Qt GUI):"
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1"
Write-Host "Next step (Qt-free fallback GUI):"
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -Fallback"
