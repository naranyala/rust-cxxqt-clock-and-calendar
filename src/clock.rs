//! CXX-Qt QObject exposing live clock/date state and settings-aware text to QML.

use core::pin::Pin;

use chrono::{Datelike, Local, Timelike};
use cxx_qt::CxxQtType;
use cxx_qt_lib::QString;

use crate::settings::Settings;

#[cxx_qt::bridge]
mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        type QString = cxx_qt_lib::QString;
    }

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

pub struct ClockRust {
    hour: i32,
    minute: i32,
    second: i32,
    year: i32,
    month: i32,
    day: i32,
    date_text: QString,
    time_text: QString,
    settings: Settings,
}

impl Default for ClockRust {
    fn default() -> Self {
        Self {
            hour: 0,
            minute: 0,
            second: 0,
            year: 0,
            month: 0,
            day: 0,
            date_text: QString::default(),
            time_text: QString::default(),
            settings: Settings::load(),
        }
    }
}

impl qobject::Clock {
    pub fn tick(mut self: Pin<&mut Self>) {
        let now = Local::now();

        let hour = now.hour();
        let minute = now.minute();
        let second = now.second();
        let year = now.year();
        let month = now.month() as i32;
        let day = now.day() as i32;

        self.as_mut().set_hour(hour as i32);
        self.as_mut().set_minute(minute as i32);
        self.as_mut().set_second(second as i32);
        self.as_mut().set_year(year);
        self.as_mut().set_month(month);
        self.as_mut().set_day(day as i32);

        let time_text = self.settings.format_time(hour, minute, second);
        self.as_mut().set_time_text(QString::from(&time_text));
        self.as_mut().set_date_text(QString::from(&format!(
            "{:04}-{:02}-{:02}",
            year, month, day
        )));
    }

    pub fn reload_settings(mut self: Pin<&mut Self>) {
        self.as_mut().rust_mut().settings = Settings::load();
        self.as_mut().tick();
    }
}

impl cxx_qt::Initialize for qobject::Clock {
    fn initialize(self: Pin<&mut Self>) {
        self.tick();
    }
}
