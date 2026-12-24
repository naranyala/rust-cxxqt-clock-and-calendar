# Rust + CXX-Qt Analog Clock and Calendar

A small desktop app built with **Rust** + **CXX-Qt** (Qt 6 / QML).

![Qt/QML frontend](qml/main.qml)

## Features

- **Analog clock** — hour, minute, and second hands with hour/minute marks, drawn in QML.
- **Digital time** — `HH:MM:SS` readout driven by the Rust backend.
- **Monthly calendar** — current month grid (Sun–Sat) with today highlighted.
- **Theme picker** — a horizontal bottom bar to switch predefined themes live (`Nordic`, `Solar`, `Mint`, `Noir`).
- **Two backends** (one at a time):
  - `qt` (default) — CXX-Qt/QML native desktop frontend.
  - `fallback` — pure-Rust `egui` frontend (no Qt required).

## Project layout

```text
.
├── .cargo/
│   └── config.toml            # local Qt env (gitignored; generated helper)
├── .qt/                       # optional local Qt kit (gitignored)
├── build.rs                   # CXX-Qt build (QML module registration) when feature=qt
├── Cargo.toml
├── qml/
│   └── main.qml               # Qt Quick UI (clock, calendar, theme bar)
├── scripts/
│   ├── configure-local-qt.sh  # writes .cargo/config.toml for a local ./.qt kit
│   ├── doctor-unix.sh         # environment check (Unix)
│   ├── doctor-windows.ps1     # environment check (Windows)
│   ├── run-unix.sh            # run with Qt env auto-configured (Unix)
│   ├── run-windows.cmd        # run (Windows cmd)
│   └── run-windows.ps1        # run with qmake auto-detect (Windows PowerShell)
└── src/
    ├── clock.rs               # Rust QObject exposed to QML via cxx-qt (qt feature)
    └── main.rs                # entry point: Qt backend + egui fallback backend
```

## How it works

- `src/clock.rs` defines a `Clock` QObject (`#[cxx_qt::bridge]`, `#[qobject]`, `#[qml_element]`) in QML module `com.example.clock`.
- Exposed properties: `hour`, `minute`, `second`, `year`, `month`, `day`, `time_text`, `date_text`.
- `tick()` (invokable from QML) reads `chrono::Local::now()` and updates the properties.
- `qml/main.qml` instantiates `Clock`, calls `tick()` on a 1s `Timer`, and renders the analog hands + calendar.
- `build.rs` registers the QML module with `CxxQtBuilder::new().qml_module(...)` (CXX-Qt 0.7 style) when the `qt` feature is enabled.
- `src/main.rs` loads the QML via `qrc:/qt/qml/com/example/clock/qml/main.qml`.

## Prerequisites

### Qt frontend (default)

- Rust (stable) + Cargo
- Qt 6 (recommended) or Qt 5.15 with **Qt Quick / QML / QuickControls2** modules
- `qmake` (used by cxx-qt/qt-build-utils to locate Qt)
- A C++ compiler matching your Qt kit
  - Linux: gcc/clang
  - macOS: Xcode command line tools
  - Windows: MSVC (for an MSVC Qt kit)

### Fallback frontend (no Qt)

- Rust (stable) + Cargo only.

## Run (Qt frontend, default)

### 1) Make sure Qt is discoverable

Pick one:

```bash
# a) qmake on PATH
qmake -query QT_VERSION

# b) explicit QMAKE
export QMAKE=/usr/lib/qt6/bin/qmake

# c) a local kit inside this repo (gitignored)
mkdir -p .qt
ln -s /path/to/Qt/6.x.y/gcc_64 .qt/6.x.y/gcc_64
./scripts/configure-local-qt.sh
```

### 2) Build and run

```bash
# Linux/macOS (recommended: sets Qt lib/plugin/QML env from qmake)
./scripts/run-unix.sh

# or plain cargo (works when qmake is on PATH or .cargo/config.toml is configured)
cargo run

# explicit qmake
QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
```

```powershell
# Windows (PowerShell, auto-detects qmake under C:\Qt)
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1

# explicit qmake
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -QmakePath "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
```

```bat
:: Windows (cmd)
scripts\run-windows.cmd "C:\Qt\6.7.2\msvc2022_64\bin\qmake.exe"
```

### Build only / check

```bash
cargo check
cargo build
cargo build --release
./scripts/run-unix.sh build --release
```

## Run (egui fallback, no Qt)

```bash
cargo run --no-default-features --features fallback
```

## Cargo features

```toml
[features]
qt = ["dep:cxx", "dep:cxx-qt", "dep:cxx-qt-lib", "dep:cxx-qt-build"] # default
fallback = ["dep:eframe"]
default = ["qt"]
```

> Only one backend can be enabled at a time. `default = ["qt"]` means plain `cargo run` launches the Qt frontend.

## Environment variables

| Variable | Purpose |
|---|---|
| `QMAKE` | Full path to `qmake`/`qmake6` (highest priority). |
| `QT_VERSION_MAJOR` | Force Qt major version (e.g. `6`). |
| `QT_QPA_PLATFORM` | Qt platform plugin (`xcb`, `wayland`, `offscreen`, ...). The Unix runner picks an available one when unset. |
| `LD_LIBRARY_PATH` / `DYLD_LIBRARY_PATH` | Qt libs (set by `run-unix.sh` / `.cargo/config.toml`). |
| `QT_PLUGIN_PATH` / `QML_IMPORT_PATH` | Qt plugins & QML modules (set by runner/config). |

## Troubleshooting

```bash
# Check your environment
./scripts/doctor-unix.sh
```

```powershell
# Windows
powershell -ExecutionPolicy Bypass -File scripts/doctor-windows.ps1
```

- **`Qt/qmake was not found`** — install Qt (Quick/QML), set `QMAKE`, or place a kit under `./.qt` and run `./scripts/configure-local-qt.sh`. Fallback: `cargo run --no-default-features --features fallback`.
- **Wrong Qt kit/version** — point `QMAKE` at the exact kit and set `QT_VERSION_MAJOR=6`.
- **QML module not found at runtime** — ensure `QML_IMPORT_PATH`/`QT_PLUGIN_PATH` point to the same Qt kit used to build (the run scripts do this automatically).
- **Linux: window fails to start / wrong platform plugin** — run via `./scripts/run-unix.sh` (it selects an available `xcb`/`wayland`/`offscreen` plugin) or set `QT_QPA_PLATFORM` explicitly.
- **Windows link/runtime issues** — use a Rust toolchain matching the Qt kit (MSVC Qt -> MSVC Rust target) and run from a Qt/MSVC developer shell if needed.
- **Qt 6 + cxx-qt 0.7 build note** — this project uses `cxx-qt 0.7` and `cxx-qt-build` with the `link_qt_object_files` feature.

## Development notes

```bash
# format / lint
cargo fmt
cargo clippy --all-targets --no-default-features --features qt
```

Key files to touch when changing behavior:

- `src/clock.rs` — time/data exposed to QML (add properties/invokables here).
- `qml/main.qml` — UI, clock rendering, calendar, themes.
- `build.rs` — QML module URI / registered files.
- `src/main.rs` — application bootstrap and backend selection.

## License

MIT (see `Cargo.toml`).
