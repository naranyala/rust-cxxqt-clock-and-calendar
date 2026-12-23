use std::env;
use std::path::PathBuf;
use std::process::Command;

fn has_qmake() -> bool {
    if let Ok(qmake) = env::var("QMAKE") {
        let p = PathBuf::from(&qmake);
        if p.is_file() {
            return true;
        }
    }

    // Fall back to PATH lookup.
    let cmd = if cfg!(windows) { "where" } else { "which" };
    Command::new(cmd)
        .arg("qmake")
        .output()
        .map(|o| o.status.success())
        .unwrap_or(false)
}

#[cfg(feature = "qt")]
fn build_qt() {
    use cxx_qt_build::{CxxQtBuilder, QmlModule};

    CxxQtBuilder::new()
        .qml_module(QmlModule {
            uri: "com.example.clock",
            rust_files: &["src/clock.rs"],
            qml_files: &["qml/main.qml"],
            ..Default::default()
        })
        .build();
}

fn main() {
    // Only require Qt when building the Qt/CXX-Qt backend.
    #[cfg(feature = "qt")]
    {
        if !has_qmake() {
            panic!(
                "\n\nQt/qmake was not found.\nThis project includes a CXX-Qt + QML backend, which needs Qt (Qt 5.15+ or Qt 6).\n\nFix options:\n1) Install Qt (including Quick/QML) and ensure qmake is on PATH\n2) Set QMAKE to the full qmake path, then rerun cargo\n\nWindows PowerShell example:\n  $env:QMAKE='C:/Qt/6.7.2/msvc2022_64/bin/qmake.exe'\n  cargo run --no-default-features --features qt\n\nOr run the fallback GUI (no Qt required):\n  cargo run\n\nHelper scripts are available in ./scripts\n"
            );
        }

        build_qt();
    }

    // Non-Qt builds do nothing in build.rs.
    println!("cargo:rerun-if-env-changed=QMAKE");
    println!("cargo:rerun-if-env-changed=QT_VERSION_MAJOR");
}
