#[cfg(feature = "qt")]
fn find_qmake() -> Option<std::path::PathBuf> {
    use std::env;
    use std::path::PathBuf;
    use std::process::Command;

    // Explicit QMAKE override.
    if let Ok(qmake) = env::var("QMAKE") {
        let p = PathBuf::from(qmake);
        if p.is_file() {
            return Some(p);
        }
    }

    // A Qt kit placed inside this project (ignored by git via /.qt).
    let manifest = PathBuf::from(env::var_os("CARGO_MANIFEST_DIR").unwrap_or_default());
    for root in [manifest.join(".qt"), manifest.join("target/qt")] {
        if let Ok(kits) = std::fs::read_dir(&root) {
            for kit in kits.flatten() {
                for rel in ["gcc_64/bin/qmake", "bin/qmake", "bin/qmake6"] {
                    let candidate = kit.path().join(rel);
                    if candidate.is_file() {
                        return Some(candidate);
                    }
                }
            }
        }
    }

    // Fall back to PATH lookup.
    let cmd = if cfg!(windows) { "where" } else { "which" };
    for candidate in ["qmake6", "qmake", "qmake-qt5"] {
        if Command::new(cmd)
            .arg(candidate)
            .output()
            .map(|o| o.status.success())
            .unwrap_or(false)
        {
            return Some(PathBuf::from(candidate));
        }
    }
    None
}

#[cfg(feature = "qt")]
fn build_qt() {
    use cxx_qt_build::{CxxQtBuilder, QmlModule};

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
}

fn main() {
    // Only require Qt when building the Qt/CXX-Qt backend.
    #[cfg(feature = "qt")]
    {
        let qmake = find_qmake().unwrap_or_else(|| {
            panic!(
                "\n\nQt/qmake was not found.\nThe default Qt/CXX-Qt + QML frontend needs Qt (Qt 5.15+ or Qt 6).\n\nFix options:\n1) Install Qt (including Quick/QML) and ensure qmake is on PATH\n2) Set QMAKE to the full qmake path, then rerun cargo\n3) Place a Qt kit under ./.qt in this project\n\nWindows PowerShell example:\n  $env:QMAKE='C:/Qt/6.7.2/msvc2022_64/bin/qmake.exe'\n  cargo run\n\nOr run the egui fallback (no Qt required):\n  cargo run --no-default-features --features fallback\n\nHelper scripts are available in ./scripts\n"
            )
        });

        // Pass the discovered qmake down to cxx-qt-build / qt-build-utils.
        std::env::set_var("QMAKE", &qmake);
        if let Some(bin_dir) = qmake.parent() {
            let existing = std::env::var_os("PATH").unwrap_or_default();
            let mut paths = std::env::split_paths(&existing).collect::<Vec<_>>();
            if !paths.iter().any(|p| p == bin_dir) {
                paths.insert(0, bin_dir.to_path_buf());
            }
            if let Ok(new_path) = std::env::join_paths(paths) {
                std::env::set_var("PATH", new_path);
            }
        }

        println!("cargo:rerun-if-changed=.qt");
        build_qt();
    }

    // Non-Qt builds do nothing in build.rs.
    println!("cargo:rerun-if-env-changed=QMAKE");
    println!("cargo:rerun-if-env-changed=QT_VERSION_MAJOR");
}
