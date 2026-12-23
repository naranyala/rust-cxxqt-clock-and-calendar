#![cfg(feature = "gui")]

use core::pin::Pin;

use chrono::{Datelike, Local, Timelike};
use cxx_qt_lib::QString;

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
    }
}

#[derive(Default)]
pub struct ClockRust {
    hour: i32,
    minute: i32,
    second: i32,
    year: i32,
    month: i32,
    day: i32,
    date_text: QString,
    time_text: QString,
}

impl qobject::Clock {
    pub fn tick(mut self: Pin<&mut Self>) {
        let now = Local::now();

        let hour = now.hour() as i32;
        let minute = now.minute() as i32;
        let second = now.second() as i32;
        let year = now.year();
        let month = now.month() as i32;
        let day = now.day() as i32;

        self.as_mut().set_hour(hour);
        self.as_mut().set_minute(minute);
        self.as_mut().set_second(second);
        self.as_mut().set_year(year);
        self.as_mut().set_month(month);
        self.as_mut().set_day(day);

        self.as_mut().set_time_text(QString::from(&format!(
            "{:02}:{:02}:{:02}",
            hour, minute, second
        )));
        self.as_mut().set_date_text(QString::from(&format!(
            "{:04}-{:02}-{:02}",
            year, month, day
        )));
    }
}
