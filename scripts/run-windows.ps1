param(
    [string]$QmakePath = $env:QMAKE,
    [string]$CargoArgs = "run"
)

$ErrorActionPreference = "Stop"

function Find-Qmake {
    param([string]$Hint)

    if ($Hint -and (Test-Path $Hint)) {
        return (Resolve-Path $Hint).Path
    }

    $cmd = Get-Command qmake -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }

    $candidates = @()
    if (Test-Path "C:\Qt") {
        $candidates += Get-ChildItem -Path "C:\Qt" -Recurse -Filter "qmake.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match "\\bin\\qmake\.exe$" } |
            Select-Object -ExpandProperty FullName
    }

    # Prefer Qt6 MSVC kits first, then any qmake.
    $preferred = $candidates | Where-Object { $_ -match "\\6\." -and $_ -match "msvc" } | Select-Object -First 1
    if ($preferred) { return $preferred }

    $any = $candidates | Select-Object -First 1
    if ($any) { return $any }

    return $null
}

$qmake = Find-Qmake -Hint $QmakePath
if (-not $qmake) {
    Write-Error @'
Qt/qmake was not found.

Install Qt (with Qt Quick/QML) and either:
- add qmake to PATH, or
- pass -QmakePath, or
- set QMAKE env var

Examples:
  powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -QmakePath "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
  $env:QMAKE='C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe'; cargo run

Or use the Qt-free fallback GUI:
  cargo run --no-default-features --features fallback
'@
    exit 1
}

$env:QMAKE = $qmake
$qtBin = Split-Path $qmake -Parent
if ($env:PATH -notlike "*$qtBin*") {
    $env:PATH = "$qtBin;$env:PATH"
}

# Try to auto-detect QT_VERSION_MAJOR from qmake.
try {
    $qtVersion = (& $qmake -query QT_VERSION) 2>$null
    if ($qtVersion -match '^(\d+)\.') {
        $env:QT_VERSION_MAJOR = $Matches[1]
    }
} catch {
    # ignore
}

Write-Host "Using QMAKE: $env:QMAKE"
if ($env:QT_VERSION_MAJOR) {
    Write-Host "Detected QT_VERSION_MAJOR: $env:QT_VERSION_MAJOR"
}
Write-Host "Running: cargo $CargoArgs"

# Support simple "run" / "build" / "check" or full arg string.
$argList = @()
if ($CargoArgs -match '\s') {
    # naive split is fine for common cases like "run --release"
    $argList = $CargoArgs -split '\s+'
} else {
    $argList = @($CargoArgs)
}

& cargo @argList
exit $LASTEXITCODE
