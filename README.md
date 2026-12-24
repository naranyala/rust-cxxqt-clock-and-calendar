# Rust + CXX-Qt Analog Clock and Calendar

A desktop analog clock and monthly calendar built with **Rust**, **CXX-Qt 0.7**, and **Qt 6 / QML**, with a Qt-free **egui** fallback frontend. Both frontends share one persistent settings model and a dark-only palette.

## Contents

- [Features](#features)
- [Screens and layout](#screens-and-layout)
- [Project layout](#project-layout)
- [Architecture](#architecture)
- [Quick start](#quick-start)
- [Windows guide](#windows-guide)
- [Unix / macOS guide](#unix--macos-guide)
- [Configuration and settings](#configuration-and-settings)
- [Cargo features](#cargo-features)
- [Helper scripts](#helper-scripts)
- [Environment variables](#environment-variables)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Features

| Feature | Qt/QML (`qt`, default) | egui (`fallback`) |
|---|:---:|:---:|
| Analog clock with 12 hour marks, hour/minute/second hands | ✅ | ✅ |
| Settings-driven digital readout (12/24-hour, seconds on/off) | ✅ | ✅ |
| Monthly calendar with configurable week start and today highlight | ✅ | ✅ |
| Equal-height clock face and calendar grid | ✅ | ✅ |
| Dark-only theme picker (`Nordic`, `Solar`, `Mint`, `Noir`) | ✅ | ✅ |
| Persistent settings page with automatic save and reset | ✅ | ✅ |
| Requires Qt 6 + `qmake` | ✅ | ❌ |

- **Dark by default**: the default theme is `Nordic`; all four built-in themes are dark variations.
- **Matched heights**: the clock face and calendar grid both expand with `Layout.fillHeight: true` inside equal-height columns (Qt), and share `PANEL_CONTENT_HEIGHT = 360.0` (egui).
- **Settings persist** across restarts to a user-specific JSON file, with `serde` defaults for any missing fields.

## Screens and layout

The main view places the analog clock on the left and the calendar on the right, with a quick theme bar underneath (Qt). The **Settings** tab switches the main view for the settings form.

```text
┌──────────────────────────────────────────────────────────────────────┐
│ Rust Analog Clock + Calendar             [Clock & Calendar] [Settings]│
├───────────────────────────────┬──────────────────────────────────────┤
│ Analog Clock                  │ Calendar                             │
│                               │ December 2026                        │
│         ╭───────────╮         │ Today: 2026-12-24                    │
│         │    XII    │         │ ──────────────────────────────────── │
│         │  IX   III │         │ Sun Mon Tue Wed Thu Fri Sat          │
│         │     VI    │         │ [ ][ ][1][2][3][4][5]                │
│         ╰───────────╯         │ ...                                  │
│         13:36:33              │                                      │
├───────────────────────────────┴──────────────────────────────────────┤
│ Theme  [Nordic] [Solar] [Mint] [Noir]                          Nordic │
└──────────────────────────────────────────────────────────────────────┘
```

## Project layout

```text
.
├── .cargo/
│   └── config.toml            # machine-local Qt env for plain `cargo run` (gitignored)
├── .qt/                       # optional local Qt kit (gitignored)
├── build.rs                   # CXX-Qt build & QML module registration (qt feature)
├── Cargo.toml
├── qml/
│   ├── main.qml               # window shell, navigation, analog clock, calendar, theme bar
│   ├── SettingsPage.qml       # settings form (Qt backend)
│   └── SettingToggle.qml      # reusable dark toggle control
├── scripts/
│   ├── configure-local-qt.sh  # writes .cargo/config.toml for a local ./.qt kit
│   ├── doctor-unix.sh         # environment diagnostics (Unix)
│   ├── doctor-windows.ps1     # environment diagnostics (Windows)
│   ├── run-unix.sh            # sets Qt env and invokes cargo (Unix)
│   ├── run-windows.cmd        # thin cmd.exe wrapper over run-windows.ps1
│   └── run-windows.ps1        # main Windows runner (qmake/MSVC auto-detect)
└── src/
    ├── main.rs                # entry point: backend selection only
    ├── settings.rs            # shared persistent Settings model (serde JSON)
    ├── clock.rs               # Clock QObject exposed to QML (qt feature)
    ├── settings_qobject.rs    # SettingsStore QObject for QML (qt feature)
    ├── qt/
    │   └── mod.rs             # QGuiApplication + QQmlApplicationEngine bootstrap
    └── fallback/
        ├── mod.rs             # egui app shell + page navigation
        ├── theme.rs           # dark-only palettes + egui Visuals
        ├── clock_panel.rs     # analog clock + digital readout
        ├── calendar_panel.rs  # monthly calendar grid
        └── settings_panel.rs  # settings form (auto-save + reset)
```

## Architecture

```mermaid
flowchart LR
    S["src/settings.rs<br/>Settings (serde JSON)"] --> C["src/clock.rs<br/>Clock QObject"]
    S --> SS["src/settings_qobject.rs<br/>SettingsStore QObject"]
    S --> F["src/fallback/*<br/>egui panels"]
    C --> Q["qml/main.qml<br/>clock + calendar"]
    SS --> Q
    Q --> SP["qml/SettingsPage.qml"]
    C <-->|"settings_versionChanged<br/>→ reload_settings()"| SS
    S <-->|"load() / save()"| D[("settings.json")]
```

### Shared settings model

`src/settings.rs` is the single source of truth for configuration. It loads/saves JSON using `serde` and provides formatting and calendar helpers used by both backends:

```rust
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct Settings {
    pub theme: Theme,                   // Nordic | Solar | Mint | Noir
    pub hour_format: HourFormat,        // TwentyFour | Twelve
    pub show_seconds: bool,
    pub show_digital_time: bool,
    pub week_starts_monday: bool,
    pub highlight_today: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            theme: Theme::Nordic,
            hour_format: HourFormat::TwentyFour,
            show_seconds: true,
            show_digital_time: true,
            week_starts_monday: false,
            highlight_today: true,
        }
    }
}
```

Because the struct is annotated with `#[serde(default)]`, adding a new field with a default does not break existing config files.

### Qt/CXX-Qt bridge

`src/clock.rs` exposes live time/date state to QML and reloads settings whenever they change:

```rust
#[cxx_qt::bridge]
mod qobject {
    unsafe extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qproperty(i32, hour)]
        #[qproperty(i32, minute)]
        #[qproperty(i32, second)]
        #[qproperty(i32, year)]
        #[qproperty(i32, month)]
        #[qproperty(i32, day)]
        #[qproperty(QString, date_text)]
        #[qproperty(QString, time_text)]
        type Clock = super::ClockRust;

        #[qinvokable]
        fn tick(self: Pin<&mut Clock>);
        #[qinvokable]
        fn reload_settings(self: Pin<&mut Clock>);
    }
    impl cxx_qt::Initialize for Clock {}
}
```

`src/settings_qobject.rs` exposes the same `Settings` fields as QML properties with custom Rust setters (`WRITE = set_*`). Each setter validates the value, updates the property's `*_changed()` notify signal, calls `Settings::save()`, and increments `settings_version`:

```rust
#[qproperty(i32, theme_index, READ, WRITE = set_theme_index, NOTIFY)]
#[qproperty(i32, hour_format, READ, WRITE = set_hour_format, NOTIFY)]
#[qproperty(bool, show_seconds, READ, WRITE = set_show_seconds, NOTIFY)]
#[qproperty(bool, show_digital_time, READ, WRITE = set_show_digital_time, NOTIFY)]
#[qproperty(bool, week_starts_monday, READ, WRITE = set_week_starts_monday, NOTIFY)]
#[qproperty(bool, highlight_today, READ, WRITE = set_highlight_today, NOTIFY)]
#[qproperty(i32, settings_version)]
#[qproperty(QString, config_path)]
#[qproperty(QString, save_status)]
type SettingsStore = super::SettingsStoreRust;
```

In `qml/main.qml`, a 1-second `Timer` drives `clock.tick()`, and a `Connections` block reloads the Rust clock whenever settings are saved:

```qml
SettingsStore { id: settingsStore }

Connections {
    target: settingsStore
    function onSettings_versionChanged() {
        clock.reload_settings()
    }
}

Clock {
    id: clock
    Component.onCompleted: tick()
}

Timer {
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: clock.tick()
}
```

`build.rs` registers the Rust QObjects and QML files as QML module `com.example.clock` (CXX-Qt 0.7 style):

```rust
CxxQtBuilder::new()
    .qml_module(QmlModule {
        uri: "com.example.clock",
        rust_files: &["src/clock.rs", "src/settings_qobject.rs"],
        qml_files: &[
            "qml/main.qml",
            "qml/SettingsPage.qml",
            "qml/SettingToggle.qml",
        ],
        ..Default::default()
    })
    .build();
```

`src/qt/mod.rs` loads the compiled QML from the Qt resource system:

```rust
engine.load(&QUrl::from("qrc:/qt/qml/com/example/clock/qml/main.qml"));
```

### Backend selection

`src/main.rs` only selects a backend; enabling both at once is a compile error:

```rust
#[cfg(all(feature = "qt", feature = "fallback"))]
compile_error!("Enable only one GUI backend at a time: use default features (Qt/CXX-Qt) or --no-default-features --features fallback (egui fallback).");

#[cfg(feature = "qt")]
fn main() { qt::run(); }

#[cfg(all(feature = "fallback", not(feature = "qt")))]
fn main() {
    if let Err(e) = fallback::run() { eprintln!("Failed to start fallback GUI: {e}"); }
}
```

## Quick start

### Option A — Qt/QML frontend (default)

```bash
# Requires Rust, a C++ compiler and Qt 6 with Quick/QML/QuickControls2
cargo run
```

If `qmake` is not on `PATH`, set `QMAKE` or use the run scripts (they configure Qt env vars automatically):

```bash
export QMAKE=/usr/lib/qt6/bin/qmake
./scripts/run-unix.sh
```

### Option B — egui fallback (no Qt required)

```bash
cargo run --no-default-features --features fallback
```

## Windows guide

On Windows, plain `cargo run` needs a **matching MSVC Qt kit** and MSVC build tools. A local Qt kit can be installed inside the repo (gitignored) so nothing is installed system-wide.

### 1) Install a local Qt 6 kit (optional, recommended)

```powershell
# One-time: install aqtinstall
py -m pip install aqtinstall

# Qt 6.8.0 MSVC 2022 (64-bit), installed into ./.qt
py -m aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O .qt
```

> Qt 6.7.2 does not publish a `win64_msvc2022_64` archive; 6.8.0 matches Visual Studio 2022 Build Tools.

### 2) Make plain `cargo run` work

Create the gitignored `.cargo/config.toml` pointing at the local kit:

```powershell
@'
[env]
QMAKE = { value = ".qt/6.8.0/msvc2022_64/bin/qmake.exe", relative = true, force = false }
QT_VERSION_MAJOR = { value = "6", force = false }
QT_PLUGIN_PATH = { value = ".qt/6.8.0/msvc2022_64/plugins", relative = true, force = false }
QML_IMPORT_PATH = { value = ".qt/6.8.0/msvc2022_64/qml", relative = true, force = false }
'@ | Set-Content -Path .cargo/config.toml -Encoding UTF8

cargo run
```

### 3) Or use the Windows runner scripts

```powershell
# Auto-detect qmake, load vcvars64.bat, export Qt env, then cargo run
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1

# Explicit qmake
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -QmakePath "C:\Qt\6.8.0\msvc2022_64\bin\qmake.exe"

# Other cargo commands
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -CargoArgs "build --release"
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -CargoArgs "check"

# Skip MSVC vcvars auto-load (when already in a VS developer shell)
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -SkipMsvcEnv

# Qt-free egui GUI (no Qt installation required)
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -Fallback
```

```bat
:: cmd.exe wrapper — forwards all arguments to run-windows.ps1
scripts\run-windows.cmd
scripts\run-windows.cmd "C:\Qt\6.8.0\msvc2022_64\bin\qmake.exe"
scripts\run-windows.cmd -Fallback
```

Check your setup at any time:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/doctor-windows.ps1
```

## Unix / macOS guide

Install Qt 6 development packages with Qt Quick / QML:

```bash
# Ubuntu / Debian
sudo apt install qt6-base-dev qt6-declarative-dev qml6-module-qtquick-controls

# macOS (Homebrew)
brew install qt@6
export QMAKE="$(brew --prefix qt@6)/bin/qmake"
```

Then run via the helper script or plain cargo:

```bash
./scripts/run-unix.sh
./scripts/run-unix.sh build --release
QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
```

`run-unix.sh` exports `PATH`, `LD_LIBRARY_PATH` / `DYLD_LIBRARY_PATH`, `QT_PLUGIN_PATH`, `QML_IMPORT_PATH`, `QT_VERSION_MAJOR`, and picks an available `QT_QPA_PLATFORM` plugin when unset.

For a local Qt kit inside the repo:

```bash
ln -s /path/to/Qt/6.x.y/gcc_64 .qt/6.x.y/gcc_64
./scripts/configure-local-qt.sh   # writes .cargo/config.toml
cargo run
```

## Configuration and settings

Settings are saved automatically whenever a value changes in the **Settings** page (both frontends) and loaded on startup. The file location is platform-specific:

| Platform | Path |
|---|---|
| Windows | `%APPDATA%\RustClockCalendar\settings.json` |
| macOS | `~/Library/Application Support/RustClockCalendar/settings.json` |
| Linux / other Unix | `$XDG_CONFIG_HOME/RustClockCalendar/settings.json` (default `~/.config/...`) |

Example `settings.json`:

```json
{
  "theme": "nordic",
  "hour_format": "twentyfour",
  "show_seconds": true,
  "show_digital_time": true,
  "week_starts_monday": false,
  "highlight_today": true
}
```

| Field | Values | Default | Effect |
|---|---|---|---|
| `theme` | `nordic`, `solar`, `mint`, `noir` | `nordic` | Dark-only color palette for clock, calendar and controls |
| `hour_format` | `twentyfour`, `twelve` | `twentyfour` | Digital time format (`13:05:09` vs `01:05:09 PM`) |
| `show_seconds` | `true`, `false` | `true` | Show seconds in the digital readout and animate the second hand |
| `show_digital_time` | `true`, `false` | `true` | Show/hide the digital time label under the analog clock |
| `week_starts_monday` | `true`, `false` | `false` | Calendar weekday order and first-weekday offset |
| `highlight_today` | `true`, `false` | `true` | Accent highlight on today's calendar cell |

Both settings pages also expose **Reset to defaults** and display the config file path / save status.

## Cargo features

```toml
[features]
qt = ["dep:cxx", "dep:cxx-qt", "dep:cxx-qt-lib", "dep:cxx-qt-build"] # default
fallback = ["dep:eframe"]
default = ["qt"]
```

- `default = ["qt"]` — plain `cargo run` launches the Qt/CXX-Qt GUI.
- `--no-default-features --features fallback` — launches the pure-Rust egui GUI without Qt.
- Enabling both `qt` and `fallback` triggers a `compile_error!` in `src/main.rs`.

## Helper scripts

| Script | Responsibility |
|---|---|
| `scripts/run-windows.ps1` | Main Windows runner: Rust/MSVC toolchain check, `vcvars64.bat` loading, `qmake` discovery (hint → `PATH` → `./.qt` → `target/qt` → `C:\Qt` → `C:\Program Files\Qt`), Qt env export, then cargo. Flags: `-Fallback`, `-QmakePath`, `-CargoArgs`, `-SkipMsvcEnv`. |
| `scripts/run-windows.cmd` | Thin `cmd.exe` wrapper forwarding all arguments to `run-windows.ps1`. |
| `scripts/doctor-windows.ps1` | Windows diagnostics: Rust host, `qmake` sources, local/system Qt kits, MSVC vcvars, `.cargo/config.toml`. |
| `scripts/run-unix.sh` | Unix/macOS runner: `qmake` discovery, Qt env export, QPA platform selection, then `cargo "$@"`. |
| `scripts/doctor-unix.sh` | Unix/macOS diagnostics. |
| `scripts/configure-local-qt.sh` | Generates `.cargo/config.toml` for a Qt kit under `./.qt`. |

## Environment variables

| Variable | Purpose |
|---|---|
| `QMAKE` | Full path to `qmake`/`qmake6` (highest priority; read by `build.rs` via `cargo:rerun-if-env-changed`). |
| `QT_VERSION_MAJOR` | Force Qt major version (e.g. `6`) for `cxx-qt` / `qt-build-utils`. |
| `QT_QPA_PLATFORM` | Qt platform plugin (`xcb`, `wayland`, `offscreen`, ...); chosen automatically by `run-unix.sh` if unset. |
| `LD_LIBRARY_PATH` / `DYLD_LIBRARY_PATH` | Qt shared libraries (set by `run-unix.sh` / `.cargo/config.toml`). |
| `QT_PLUGIN_PATH` | Qt plugins directory, needed at runtime for the QPA platform plugin. |
| `QML_IMPORT_PATH` / `QML2_IMPORT_PATH` | Qt QML module import directories. |

## Development

```bash
# Format Rust code
cargo fmt

# Check formatting
cargo fmt -- --check

# Unit tests (settings formatting, week offsets, serde defaults)
cargo test --no-default-features --features fallback

# Lint (Qt backend; requires qmake/Qt env)
cargo clippy --all-targets
```

To add a new configuration option:

1. Add a field with a default to `Settings` in `src/settings.rs` (and a unit test if it has formatting/calendar logic).
2. Expose it on `SettingsStore` in `src/settings_qobject.rs` with a `#[qproperty(...)]` and a `#[qinvokable]` setter that calls `persist()`.
3. Add a control to `qml/SettingsPage.qml` and bind to it in `qml/main.qml`.
4. Add the matching control to `src/fallback/settings_panel.rs`.

Key files by concern:

| Concern | Files |
|---|---|
| Configuration schema & JSON I/O | `src/settings.rs` |
| Time data for QML | `src/clock.rs` |
| Settings data for QML | `src/settings_qobject.rs` |
| Qt Quick UI | `qml/main.qml`, `qml/SettingsPage.qml`, `qml/SettingToggle.qml` |
| egui UI | `src/fallback/*` |
| QML module registration | `build.rs` |
| Bootstrap / backend selection | `src/main.rs`, `src/qt/mod.rs` |

## Troubleshooting

```bash
# Unix / macOS diagnostics
./scripts/doctor-unix.sh
```

```powershell
# Windows diagnostics
powershell -ExecutionPolicy Bypass -File scripts/doctor-windows.ps1
```

| Symptom | Fix |
|---|---|
| `Qt/qmake was not found` / `Could not find Qt installation: QtMissing` | Install Qt 6 with Quick/QML, put a kit under `./.qt`, or set `QMAKE`. On Windows use `scripts/run-windows.ps1`. Emergency fallback: `cargo run --no-default-features --features fallback`. |
| `Could not open ... Qt6Qml.prl` / missing `QtQml/QQmlEngine` | Your Qt kit lacks `qtdeclarative`/`Qt Quick`. Install the full Qt 6 desktop kit (e.g. `aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O .qt`). |
| `QML module com.example.clock not found` | Ensure all three QML files are listed in `build.rs`, and that `QT_PLUGIN_PATH` / `QML_IMPORT_PATH` match the Qt kit used to build. |
| Blank QML window or `Label was not found` | `qml/*.qml` must import `QtQuick.Controls 2.15` for `Label`. Check with `.qt/6.8.0/msvc2022_64/bin/qmllint.exe -I <qml_modules_dir> qml/main.qml`. |
| Windows MSVC link errors (`LNK2019`, `cl.exe` missing) | Install VS 2022 Build Tools with *Desktop development with C++* and use an MSVC Qt kit with the `stable-x86_64-pc-windows-msvc` Rust toolchain; `run-windows.ps1` loads `vcvars64.bat` automatically. |
| Windows runtime DLL missing (`0xC0000135`) | Add the Qt kit's `bin` directory to `PATH` (done by `run-windows.ps1` and `.cargo/config.toml`). |
| Settings not persisted | Check the config path printed on the Settings page and ensure the user has write permission to that directory; invalid JSON silently falls back to defaults. |

## License

MIT (see `Cargo.toml`).
