//! Qt/CXX-Qt frontend bootstrap.

pub mod blur;

use cxx_qt_lib::{QGuiApplication, QQmlApplicationEngine, QUrl};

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
