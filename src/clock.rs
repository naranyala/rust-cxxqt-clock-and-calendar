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

pub struct ClockRust {
    hour: i32,
    minute: i32,
    second: i32,
    year: i32,
    month: i32,
    day: i32,
    date_text: QString,
    time_text: QString,
    days_remaining: i32,
    target_date_text: QString,
    target_cycle_days: i32,
    target_cycle_progress: f64,
    target_clamped: bool,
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
            days_remaining: -1,
            target_date_text: QString::default(),
            target_cycle_days: 0,
            target_cycle_progress: 0.0,
            target_clamped: false,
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

        if let Some(countdown) = self.settings.monthly_countdown(now.date_naive()) {
            self.as_mut()
                .set_days_remaining(countdown.days_remaining as i32);
            self.as_mut().set_target_date_text(QString::from(&format!(
                "{:04}-{:02}-{:02}",
                countdown.next_date.year(),
                countdown.next_date.month(),
                countdown.next_date.day()
            )));
            self.as_mut()
                .set_target_cycle_days(countdown.cycle_days as i32);
            self.as_mut()
                .set_target_cycle_progress(countdown.progress());
            self.as_mut().set_target_clamped(countdown.clamped);
        } else {
            self.as_mut().set_days_remaining(-1);
            self.as_mut().set_target_date_text(QString::default());
            self.as_mut().set_target_cycle_days(0);
            self.as_mut().set_target_cycle_progress(0.0);
            self.as_mut().set_target_clamped(false);
        }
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
