//! Application entry point for the Qt/CXX-Qt GUI.

pub mod clock;
mod qt;
pub mod settings;
pub mod settings_qobject;

fn main() {
    qt::run();
}
