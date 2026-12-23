# Rust + CXX-Qt Analog Clock and Calendar

A small desktop app built with **Rust** + **CXX-Qt (Qt/QML)**.

It shows:
- an analog clock (hour/minute/second hands)
- a digital time readout
- a monthly calendar with today's date highlighted

## Project structure

```text
.
├── Cargo.toml
├── build.rs
├── qml/
│   └── main.qml
├── scripts/
│   ├── run-windows.ps1
│   ├── run-windows.cmd
│   ├── run-unix.sh
│   ├── doctor-windows.ps1
│   └── doctor-unix.sh
└── src/
    ├── clock.rs   # Rust QObject exposed to QML via cxx-qt (GUI feature)
    └── main.rs    # App entry point
```

## Build modes

This repo has two Cargo modes to make setup easier:

- **Default (no Qt required):** `cargo run`  
  Prints setup/run instructions (useful when Qt is not installed yet).
- **GUI mode (Qt required):** `cargo run --features gui`  
  Builds and launches the CXX-Qt/QML app.

## Prerequisites (GUI mode)

- Rust (stable) + Cargo
- Qt 6 (recommended) or Qt 5.15 with Qt Quick/QML modules
- `qmake` available (used by cxx-qt to locate Qt)
- A C++ compiler matching your Qt kit
  - Windows: MSVC (recommended for MSVC Qt kits)
  - Linux: gcc/clang
  - macOS: Xcode command line tools

## Quick start

### Windows (PowerShell, recommended)
Use the helper script (auto-detects `qmake` under `C:\Qt` when possible):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1
```

Or specify `qmake` explicitly:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -QmakePath "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
```

### Windows (cmd)

```bat
scripts\run-windows.cmd "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
```

### Linux/macOS

```bash
./scripts/run-unix.sh
```

Or with an explicit qmake path:

```bash
QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
```

## Manual run (GUI)

If `qmake` is already on PATH:

```bash
cargo run --features gui
```

If not, set `QMAKE` first.

### PowerShell
```powershell
$env:QMAKE = "C:/Qt/6.7.2/msvc2022_64/bin/qmake.exe"
cargo run --features gui
```

### bash/zsh
```bash
export QMAKE=/usr/lib/qt6/bin/qmake
cargo run --features gui
```

## Troubleshooting

- **`Qt/qmake was not found`**
  - Install Qt (including Quick/QML)
  - Set `QMAKE` to the full `qmake`/`qmake.exe` path
  - Run `scripts/doctor-windows.ps1` or `scripts/doctor-unix.sh` to diagnose
- **Wrong Qt version selected**
  - Set `QMAKE` explicitly
  - Optionally set `QT_VERSION_MAJOR=6`
- **Windows link/runtime issues**
  - Use a Rust toolchain that matches the Qt kit (MSVC Qt -> MSVC Rust target)
  - Run from a Qt/MSVC developer shell if your Qt environment requires it
- **QML module load issues**
  - `build.rs` registers module URI `com.example.clock`
  - `main.rs` loads `qrc:/qt/qml/com/example/clock/qml/main.qml`

## Notes

- Uses `cxx-qt` 0.7 style (`CxxQtBuilder::new().qml_module(...)`).
- If upgrading `cxx-qt`, review `build.rs`, `Cargo.toml`, and bridge attributes for API changes.
