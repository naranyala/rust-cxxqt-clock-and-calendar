//! Application entry point: selects the Qt/CXX-Qt or egui fallback backend.

pub mod settings;

#[cfg(feature = "qt")]
pub mod clock;
#[cfg(feature = "qt")]
mod qt;
#[cfg(feature = "qt")]
pub mod settings_qobject;

#[cfg(feature = "fallback")]
mod fallback;

#[cfg(all(feature = "qt", feature = "fallback"))]
compile_error!("Enable only one GUI backend at a time: use default features (Qt/CXX-Qt) or --no-default-features --features fallback (egui fallback).");

#[cfg(not(any(feature = "qt", feature = "fallback")))]
fn main() {
    eprintln!("No GUI backend enabled.");
    eprintln!("Use one of:");
    eprintln!(
        "  cargo run                                      # Qt/CXX-Qt GUI (default, requires Qt)"
    );
    eprintln!("  cargo run --no-default-features --features fallback  # egui fallback (no Qt)");
}

#[cfg(feature = "qt")]
fn main() {
    qt::run();
}

#[cfg(all(feature = "fallback", not(feature = "qt")))]
fn main() {
    if let Err(e) = fallback::run() {
        eprintln!("Failed to start fallback GUI: {e}");
        eprintln!("You can try the default Qt backend instead (requires Qt installed):");
        eprintln!("  cargo run");
    }
}
