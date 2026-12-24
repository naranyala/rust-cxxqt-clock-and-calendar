# Rust + CXX-Qt Clock, Calendar & Monthly Counter

![image-01](./image-01.png)

![image-02](./image-02.png)

A compact desktop analog clock, vertically scrollable monthly calendar, and recurring monthly date counter built with **Rust**, **CXX-Qt 0.7**, and **Qt 6 / QML**. All preferences and the selected monthly target day persist automatically to a user-specific JSON file across four dark-only themes.

## Contents

- [Features](#features)
- [Layout](#layout)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [Code highlights](#code-highlights)
- [Quick start](#quick-start)
- [Windows guide](#windows-guide)
- [Unix / macOS guide](#unix--macos-guide)
- [Configuration and settings](#configuration-and-settings)
- [Helper scripts](#helper-scripts)
- [Environment variables](#environment-variables)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Features

- **Three equal-height main cards** in a compact `1120×620` window (min `860×480`, no separate top header or live-preview bar):
  1. **Analog Clock** — vector `Canvas` dial (`qml/AnalogClockFace.qml`) with **12 selectable styles** (`Classic`, `Minimal`, `Roman`, `Chrono`, `Arc`, `Retro`, `Diver`, `Skeleton`, `Neon`, `Sunburst`, `Orbit`, `Binary`), inline `‹ Style ›` cycler on the card, and a settings-driven digital readout (12/24-hour, seconds on/off).
  2. **Calendar** — top year navigation panel (`‹` / year / `›`, `1970..=9999`) with a **`Today`** jump button, sticky equal-width weekday headers, and a vertically scrollable Jan–Dec `ListView` that auto-scrolls to the current month. Each month renders only the `4`–`6` week rows it needs and highlights both today and the recurring target day.
  3. **Monthly Counter** — tracks a single recurring day of the month (`1..=31`). Click any day in the calendar or use the `−` / `Day Nth` (or `Pick today`) / `+` / `Clear` stepper to see days remaining, the next date, short-month clamping (e.g. `31` → Feb `28`/`29`), and a monthly cycle progress bar.
- **Compact collapsible top bar** — keeps the app title on the left and right-aligns the settings summary, active theme, chevron, and **`Open`** / **`Close`** pill button. Expanding drops the settings panel downward right below the bar.
- **Padded settings panel** — `Flickable` panel with real outer padding (`pad: 14`), two equal-width option cards (**Theme** and **Time format**), a 2×2 grid of padded full-row `SettingToggle` tiles, **Reset to defaults**, and elided save status / config path.
- **Dark-only themes** — `Nordic` (default), `Solar`, `Mint`, and `Noir`.
- **Automatic JSON persistence** — `serde` with `#[serde(default)]` keeps existing config files compatible when new fields are added.

## Layout

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ ┌────────────────────────────────────────────────────────────────────────────────────┐ │
│ │ Rust Analog Clock + Calendar   Theme, time format...  Theme: Nordic  ▼ Settings [Open] │
│ └────────────────────────────────────────────────────────────────────────────────────┘ │
│ ┌─────────────────────────┐ ┌─────────────────────────┐ ┌────────────────────────────┐ │
│ │      Analog Clock       │ │ Calendar        [Today] │ │ Monthly Counter            │ │
│ │                         │ │ [ ‹       2026      › ] │ │ Repeats every 15th         │ │
│ │       ╭─────────╮       │ │ Today: 2026-12-24       │ │ ────────────────────────── │ │
│ │       │    |    │       │ │ ─────────────────────── │ │        ╭──────────╮        │ │
│ │       │  ──•──  │       │ │ Sun Mon Tue Wed Thu ... │ │        │    22    │        │ │
│ │       │    |    │       │ │ ↕ December  Current     │ │        │ days left│        │ │
│ │       ╰─────────╯       │ │ [ ][ ][1][2][3][4][5]   │ │        ╰──────────╯        │ │
│ │        13:36:33         │ │ ... [15•] ... [24] ...  │ │     Next: 2027-01-15       │ │
│ │                         │ │   (scrolls Jan – Dec)   │ │   ██████░░░░░░░░░ 9/31     │ │
│ │                         │ │                         │ │  [−] [Day 15th] [+] [Clear]│ │
│ └─────────────────────────┘ └─────────────────────────┘ └────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

When the top bar is expanded (`296px`), the settings panel drops down above the three cards, which shrink smoothly (`Layout.minimumHeight: 200`) as the **Monthly Counter** circular badge switches to a compact size automatically.

## Project structure

```text
.
├── .cargo/
│   └── config.toml            # machine-local Qt env for plain `cargo run` (gitignored)
├── .qt/                       # optional local Qt 6 kit (gitignored)
├── build.rs                   # qmake lookup + CXX-Qt QML module registration
├── Cargo.toml                 # Qt/CXX-Qt-only crate manifest
├── run.bat                    # root Windows launcher (delegates to scripts/run-windows.*)
├── run.sh                     # root cross-platform launcher (Linux/macOS/Git Bash)
├── qml/
│   ├── main.qml               # window shell, 3 main cards, top drawer bar
│   ├── AnalogClockFace.qml    # Canvas renderer with 12 selectable analog clock styles
│   ├── SettingsPage.qml       # padded Flickable settings cards, toggles, footer
│   └── SettingToggle.qml      # reusable full-row dark toggle tile
├── scripts/
│   ├── configure-local-qt.sh  # generates .cargo/config.toml for ./.qt (Unix)
│   ├── doctor-unix.sh         # environment diagnostics (Unix)
│   ├── doctor-windows.ps1     # environment diagnostics (Windows)
│   ├── run-unix.sh            # exports Qt env and runs cargo (Unix)
│   ├── run-windows.cmd        # thin cmd.exe wrapper over run-windows.ps1
│   └── run-windows.ps1        # Windows runner (MSVC vcvars + qmake auto-detect)
└── src/
    ├── main.rs                # entry point calling qt::run()
    ├── settings.rs            # persistent Settings + MonthlyCountdown + unit tests
    ├── clock.rs               # Clock QObject (time/date + countdown properties)
    ├── settings_qobject.rs    # SettingsStore QObject (READ/WRITE/NOTIFY + JSON save)
    └── qt/
        └── mod.rs             # QGuiApplication + QQmlApplicationEngine bootstrap
```

## Architecture

```mermaid
flowchart LR
    S["src/settings.rs<br/>Settings & MonthlyCountdown"] --> C["src/clock.rs<br/>Clock QObject"]
    S --> SS["src/settings_qobject.rs<br/>SettingsStore QObject"]
    C --> Q["qml/main.qml<br/>Clock • Calendar • Counter"]
    SS --> Q
    Q --> SP["qml/SettingsPage.qml<br/>+ SettingToggle.qml"]
    SS -->|"settings_versionChanged<br/>→ clock.reload_settings()"| C
    S <-->|"load() / save()"| D[("settings.json")]
```

1. `SettingsStore` loads `settings.json` on initialization and exposes properties to QML with custom Rust setters.
2. Every change (theme, time format, toggles, `target_day`, or `reset_defaults()`) saves immediately and increments `settings_version`.
3. A `Connections` block in `qml/main.qml` listens to `onSettings_versionChanged()` and calls `clock.reload_settings()`, which reloads `Settings` and immediately recomputes both formatted time text and the monthly countdown.
4. A 1-second `Timer` calls `clock.tick()` to keep the analog hands, digital readout, calendar `Today` state, and countdown fresh.

## Code highlights

### `Cargo.toml`

Pure Qt/CXX-Qt configuration (no optional fallback backends or feature flags):

```toml
[package]
name = "rust-cxxqt-clock-and-calendar"
version = "0.1.0"
edition = "2021"
license = "MIT"
publish = false
default-run = "rust-cxxqt-clock-and-calendar"

[dependencies]
chrono = { version = "0.4", default-features = false, features = ["clock"] }
serde = { version = "1", features = ["derive"] }
serde_json = "1"
cxx = "1.0"
cxx-qt = "0.7"
cxx-qt-lib = { version = "0.7", features = ["qt_full"] }

[build-dependencies]
# The link_qt_object_files feature is required for statically linking Qt 6.
cxx-qt-build = { version = "0.7", features = ["link_qt_object_files"] }
```

### Entry point (`src/main.rs`) and Qt bootstrap (`src/qt/mod.rs`)

```rust
// src/main.rs
pub mod clock;
mod qt;
pub mod settings;
pub mod settings_qobject;

fn main() {
    qt::run();
}
```

```rust
// src/qt/mod.rs
pub fn run() {
    let mut app = QGuiApplication::new();
    let mut engine = QQmlApplicationEngine::new();

    // Path format: qrc:/qt/qml/<module-uri-with-slashes>/<qml-file>
    if let Some(engine) = engine.as_mut() {
        engine.load(&QUrl::from("qrc:/qt/qml/com/example/clock/qml/main.qml"));
    }

    if let Some(app) = app.as_mut() {
        app.exec();
    }
}
```

### QML module registration (`build.rs`)

```rust
fn build_qt() {
    use cxx_qt_build::{CxxQtBuilder, QmlModule};

    CxxQtBuilder::new()
        .qml_module(QmlModule {
            uri: "com.example.clock",
            rust_files: &["src/clock.rs", "src/settings_qobject.rs"],
            qml_files: &[
                "qml/main.qml",
                "qml/AnalogClockFace.qml",
                "qml/SettingsPage.qml",
                "qml/SettingToggle.qml",
            ],
            ..Default::default()
        })
        .build();
}
```

### Persistent settings & monthly countdown (`src/settings.rs`)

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
    /// Optional day of month (1..=31) used by the monthly countdown card.
    pub target_day: Option<u32>,
}
```

`Settings::monthly_countdown(today)` handles upcoming dates in the same month, exact target day (`0` remaining), year rollovers (December → January), and short-month clamping (e.g. `31` → Feb `28` / leap Feb `29`):

```rust
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MonthlyCountdown {
    pub target_day: u32,
    pub next_date: NaiveDate,
    pub prev_date: NaiveDate,
    pub days_remaining: i64,
    pub cycle_days: i64,
    pub clamped: bool,
}

impl Settings {
    pub fn monthly_countdown(&self, today: NaiveDate) -> Option<MonthlyCountdown> {
        let target_day = self.target_day?.clamp(1, 31);
        let (year, month) = (today.year(), today.month());
        let this_month_target = clamped_date(year, month, target_day);

        let (prev_date, next_date) = if today <= this_month_target {
            let (py, pm) = shift_month(year, month, -1);
            (clamped_date(py, pm, target_day), this_month_target)
        } else {
            let (ny, nm) = shift_month(year, month, 1);
            (this_month_target, clamped_date(ny, nm, target_day))
        };

        let days_remaining = (next_date - today).num_days();
        let cycle_days = (next_date - prev_date).num_days().max(1);
        let clamped = next_date.day() != target_day;

        Some(MonthlyCountdown {
            target_day,
            next_date,
            prev_date,
            days_remaining,
            cycle_days,
            clamped,
        })
    }
}
```

### CXX-Qt bridges (`src/clock.rs` & `src/settings_qobject.rs`)

```rust
// src/clock.rs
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
        #[qproperty(i32, days_remaining)]
        #[qproperty(QString, target_date_text)]
        #[qproperty(i32, target_cycle_days)]
        #[qproperty(f64, target_cycle_progress)]
        #[qproperty(bool, target_clamped)]
        type Clock = super::ClockRust;

        #[qinvokable]
        fn tick(self: Pin<&mut Clock>);
        #[qinvokable]
        fn reload_settings(self: Pin<&mut Clock>);
    }
    impl cxx_qt::Initialize for Clock {}
}
```

```rust
// src/settings_qobject.rs
#[qproperty(i32, theme_index, READ, WRITE = set_theme_index, NOTIFY)]
#[qproperty(i32, hour_format, READ, WRITE = set_hour_format, NOTIFY)]
#[qproperty(bool, show_seconds, READ, WRITE = set_show_seconds, NOTIFY)]
#[qproperty(bool, show_digital_time, READ, WRITE = set_show_digital_time, NOTIFY)]
#[qproperty(bool, week_starts_monday, READ, WRITE = set_week_starts_monday, NOTIFY)]
#[qproperty(bool, highlight_today, READ, WRITE = set_highlight_today, NOTIFY)]
#[qproperty(i32, target_day, READ, WRITE = set_target_day, NOTIFY)]
#[qproperty(i32, settings_version)]
#[qproperty(QString, config_path)]
#[qproperty(QString, save_status)]
type SettingsStore = super::SettingsStoreRust;
```

### Equal-width scrollable calendar cells (`qml/main.qml`)

Both the sticky weekday headers (`Layout.rightMargin: 10` matching the scrollbar gutter) and every month's day cells set `Layout.preferredWidth: 1` and `Layout.minimumWidth: 0` so wider headers like `Wed` cannot skew column widths:

```qml
GridLayout {
    Layout.fillWidth: true
    columns: 7
    rowSpacing: 4
    columnSpacing: 4

    Repeater {
        model: monthSection.weekRows * 7
        Rectangle {
            property int dayNumber: index - monthSection.offset + 1
            property bool isCurrentDay: dayNumber >= 1
                && dayNumber <= monthSection.totalDays
            property bool isToday: settingsStore.highlight_today
                && monthSection.isCurrentMonthYear
                && isCurrentDay
                && dayNumber === clock.day
            property bool isTargetDay: settingsStore.target_day > 0
                && isCurrentDay
                && (dayNumber === settingsStore.target_day
                    || (settingsStore.target_day > monthSection.totalDays
                        && dayNumber === monthSection.totalDays))

            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: 0
            Layout.preferredHeight: 30
            radius: 8
            // ...
        }
    }
}
```

### Padded `Flickable` settings panel (`qml/SettingsPage.qml`)

Instead of relying on ignored `anchors.margins` inside a `Flickable`, the inner `ColumnLayout` is positioned explicitly with `pad: 14`:

```qml
Flickable {
    id: page
    readonly property int pad: 14

    clip: true
    contentWidth: width
    contentHeight: content.implicitHeight + pad * 2
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
        id: content
        x: page.pad
        y: page.pad
        width: Math.max(0, page.width - page.pad * 2)
        spacing: 10
        // Theme card, Time format card, 2x2 SettingToggle grid, footer row
    }
}
```

## Quick start

Requires **Rust**, a **C++ compiler**, and **Qt 6** with `Qt Quick` / `QML` / `QuickControls2`.

```bash
cargo run
```

If `qmake` is not on `PATH`, use the platform runner script or set `QMAKE`:

```bash
# Auto-detect OS and delegate to ./scripts/run-unix.sh or ./scripts/run-windows.*
./run.sh                    # rebuild & run
./run.sh build --release    # release rebuild only

# Windows cmd.exe / PowerShell
.\run.bat                   # rebuild & run
.\run.bat build --release   # release rebuild only
.\run.bat test              # run unit tests
```

Or invoke the scripts inside `./scripts` directly:

```bash
# Windows (PowerShell or cmd.exe)
.\scripts\run-windows.cmd

# Linux / macOS
QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
```

## Windows guide

On Windows, plain `cargo run` needs a **matching MSVC Qt 6 kit** and Visual Studio 2022 Build Tools (*Desktop development with C++*).

### 1) Install a local Qt 6.8.0 kit (optional, recommended)

```powershell
# One-time: install aqtinstall
py -m pip install aqtinstall

# Qt 6.8.0 MSVC 2022 (64-bit) into ./.qt (gitignored)
py -m aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O .qt
```

> Qt 6.7.2 does not publish a `win64_msvc2022_64` archive; `6.8.0` matches VS 2022 Build Tools.

### 2) Configure `.cargo/config.toml` (gitignored)

```toml
[env]
QMAKE = { value = ".qt/6.8.0/msvc2022_64/bin/qmake.exe", relative = true, force = false }
QT_VERSION_MAJOR = { value = "6", force = false }
QT_PLUGIN_PATH = { value = ".qt/6.8.0/msvc2022_64/plugins", relative = true, force = false }
QML_IMPORT_PATH = { value = ".qt/6.8.0/msvc2022_64/qml", relative = true, force = false }
```

### 3) Run via helper scripts (recommended)

```powershell
# Auto-detect qmake, load vcvars64.bat, export Qt env + PATH, then cargo run
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1

# Thin cmd.exe wrapper (forwards all arguments)
.\scripts\run-windows.cmd

# Explicit qmake path
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -QmakePath "C:\Qt\6.8.0\msvc2022_64\bin\qmake.exe"

# Other cargo subcommands
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -CargoArgs "build --release"
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -CargoArgs "test"

# Skip MSVC vcvars auto-load (when already inside a VS developer shell)
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -SkipMsvcEnv
```

Diagnose your setup:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/doctor-windows.ps1
```

## Unix / macOS guide

```bash
# Ubuntu / Debian
sudo apt install qt6-base-dev qt6-declarative-dev qml6-module-qtquick-controls

# macOS (Homebrew)
brew install qt@6
export QMAKE="$(brew --prefix qt@6)/bin/qmake"
```

Run via `scripts/run-unix.sh`:

```bash
./scripts/run-unix.sh
./scripts/run-unix.sh build --release
QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
```

For a local kit under `./.qt`:

```bash
ln -s /path/to/Qt/6.x.y/gcc_64 .qt/6.x.y/gcc_64
./scripts/configure-local-qt.sh
cargo run
```

## Configuration and settings

Changes save automatically when modified in the **Settings** drawer, by clicking a date in the **Calendar**, or via the **Monthly Counter** stepper.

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
  "highlight_today": true,
  "target_day": 15
}
```

| Field | Values | Default | Effect |
|---|---|---|---|
| `theme` | `nordic`, `solar`, `mint`, `noir` | `nordic` | Dark-only palette for all cards, hands, calendar, and controls |
| `clock_style` | `classic`, `minimal`, `roman`, `chrono`, `arc`, `retro`, `diver`, `skeleton`, `neon`, `sunburst`, `orbit`, `binary` | `classic` | Analog clock face style (selectable on the card or in Settings) |
| `hour_format` | `twentyfour`, `twelve` | `twentyfour` | Digital readout format (`13:05:09` vs `01:05:09 PM`) |
| `show_seconds` | `true`, `false` | `true` | Show seconds in digital readout and draw the second hand |
| `show_digital_time` | `true`, `false` | `true` | Show/hide digital time under the analog clock |
| `week_starts_monday` | `true`, `false` | `false` | Calendar weekday header order and column offset |
| `highlight_today` | `true`, `false` | `true` | Highlight today's cell in the current month and year |
| `target_day` | `1..=31` or `null` | `null` | Recurring monthly day tracked by **Monthly Counter** (clamped in shorter months) |

## Helper scripts

| Script | Responsibility |
|---|---|
| `scripts/run-windows.ps1` | Checks Rust/MSVC host, loads `vcvars64.bat`, discovers `qmake` (hint → `PATH` → `./.qt` → `target/qt` → `C:\Qt` → `C:\Program Files\Qt`), exports Qt env + `PATH`, and invokes `cargo`. Flags: `-QmakePath`, `-CargoArgs`, `-SkipMsvcEnv`. |
| `scripts/run-windows.cmd` | Thin `cmd.exe` wrapper forwarding all arguments to `run-windows.ps1`. |
| `scripts/doctor-windows.ps1` | Reports Rust host, `qmake` sources, local/system Qt kits, MSVC `vcvars64.bat`, and `.cargo/config.toml`. |
| `scripts/run-unix.sh` | Discovers `qmake`, exports Qt env + library paths + `QT_QPA_PLATFORM`, and runs `cargo "$@"`. |
| `scripts/doctor-unix.sh` | Unix/macOS environment diagnostics. |
| `scripts/configure-local-qt.sh` | Writes `.cargo/config.toml` for a Qt kit under `./.qt`. |

## Environment variables

| Variable | Purpose |
|---|---|
| `QMAKE` | Full path to `qmake`/`qmake6` (highest priority; watched via `cargo:rerun-if-env-changed`). |
| `QT_VERSION_MAJOR` | Force Qt major version (e.g. `6`) for `cxx-qt` / `qt-build-utils`. |
| `QT_QPA_PLATFORM` | Qt platform plugin (`xcb`, `wayland`, `offscreen`, `cocoa`, ...). |
| `LD_LIBRARY_PATH` / `DYLD_LIBRARY_PATH` | Qt shared libraries path (Unix/macOS). |
| `QT_PLUGIN_PATH` | Qt plugins directory (required at runtime for platform plugins). |
| `QML_IMPORT_PATH` / `QML2_IMPORT_PATH` | Qt QML module import directories. |

## Development

```bash
# Format code
cargo fmt
cargo fmt -- --check

# Unit tests (time formatting, week offsets, serde defaults, countdown & clamping)
powershell -ExecutionPolicy Bypass -File scripts/run-windows.ps1 -CargoArgs "test"
# (or on Unix / with Qt bin already on PATH)
cargo test

# Lint QML syntax & layout warnings
.qt\6.8.0\msvc2022_64\bin\qmllint.exe -I .qt\6.8.0\msvc2022_64\qml qml\main.qml qml\SettingsPage.qml qml\SettingToggle.qml

# Clippy
cargo clippy --all-targets
```

To add a new setting:

1. Add a field with a default to `Settings` in `src/settings.rs` (plus unit tests for any date/formatting logic).
2. Expose it in `src/settings_qobject.rs` with `#[qproperty(..., READ, WRITE = set_*, NOTIFY)]` and a setter calling `persist()`.
3. Bind it in `src/clock.rs` if derived values should recompute on `tick()` / `reload_settings()`.
4. Add the control to `qml/SettingsPage.qml` and wire it in `qml/main.qml`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Qt/qmake was not found` | Install Qt 6 with Quick/QML, place a kit under `./.qt`, or set `QMAKE`. On Windows, run `scripts/run-windows.ps1`. |
| `failed to remove file ... rust-cxxqt-clock-and-calendar.exe (os error 5)` | Close the already-running app window before rebuilding or re-running. |
| `link.exe` / `cl.exe` not found on Windows | Install VS 2022 Build Tools with *Desktop development with C++* and use `scripts/run-windows.ps1` (loads `vcvars64.bat`). |
| Windows runtime DLL missing (`0xC0000135`) | Run through `scripts/run-windows.ps1` / `.cmd`, or prepend `.qt\6.8.0\msvc2022_64\bin` to `PATH`. |
| `QML module com.example.clock not found` | Ensure all three QML files are listed in `build.rs` and `QT_PLUGIN_PATH` / `QML_IMPORT_PATH` point to the matching Qt kit. |
| Settings not persisted | Check write permissions for the config path shown in the Settings footer; invalid JSON silently falls back to defaults. |
| Linker note `warning LNK4044: unrecognized option '/lrust-cxxqt-clock-and-calendar-cxxqt-generated'; ignored` | Harmless MSVC linker notice emitted by CXX-Qt static object linking. |

## License

MIT (see `Cargo.toml`).
