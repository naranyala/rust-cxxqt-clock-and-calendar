//! QML-facing settings store backed by the shared `Settings` configuration.

use core::pin::Pin;

use cxx_qt::CxxQtType;
use cxx_qt_lib::QString;

use crate::settings::{ClockStyle, HourFormat, Settings, Theme};

#[cxx_qt::bridge]
mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        type QString = cxx_qt_lib::QString;
    }

    unsafe extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qproperty(i32, theme_index, READ, WRITE = set_theme_index, NOTIFY)]
        #[qproperty(i32, clock_style_index, READ, WRITE = set_clock_style_index, NOTIFY)]
        #[qproperty(i32, hour_format, READ, WRITE = set_hour_format, NOTIFY)]
        #[qproperty(bool, show_seconds, READ, WRITE = set_show_seconds, NOTIFY)]
        #[qproperty(bool, show_digital_time, READ, WRITE = set_show_digital_time, NOTIFY)]
        #[qproperty(bool, week_starts_monday, READ, WRITE = set_week_starts_monday, NOTIFY)]
        #[qproperty(bool, highlight_today, READ, WRITE = set_highlight_today, NOTIFY)]
        #[qproperty(bool, transparent_outer, READ, WRITE = set_transparent_outer, NOTIFY)]
        #[qproperty(bool, blur_background, READ, WRITE = set_blur_background, NOTIFY)]
        #[qproperty(bool, blur_supported)]
        #[qproperty(i32, target_day, READ, WRITE = set_target_day, NOTIFY)]
        #[qproperty(i32, settings_version)]
        #[qproperty(QString, config_path)]
        #[qproperty(QString, save_status)]
        type SettingsStore = super::SettingsStoreRust;

        #[qinvokable]
        fn set_theme_index(self: Pin<&mut SettingsStore>, value: i32);
        #[qinvokable]
        fn set_clock_style_index(self: Pin<&mut SettingsStore>, value: i32);
        #[qinvokable]
        fn set_hour_format(self: Pin<&mut SettingsStore>, value: i32);
        #[qinvokable]
        fn set_show_seconds(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn set_show_digital_time(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn set_week_starts_monday(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn set_highlight_today(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn set_transparent_outer(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn set_blur_background(self: Pin<&mut SettingsStore>, value: bool);
        #[qinvokable]
        fn apply_window_effects(self: Pin<&mut SettingsStore>);
        #[qinvokable]
        fn set_target_day(self: Pin<&mut SettingsStore>, value: i32);
        #[qinvokable]
        fn reset_defaults(self: Pin<&mut SettingsStore>);
    }

    impl cxx_qt::Initialize for SettingsStore {}
}

#[derive(Default)]
pub struct SettingsStoreRust {
    theme_index: i32,
    clock_style_index: i32,
    hour_format: i32,
    show_seconds: bool,
    show_digital_time: bool,
    week_starts_monday: bool,
    highlight_today: bool,
    transparent_outer: bool,
    blur_background: bool,
    blur_supported: bool,
    target_day: i32,
    settings_version: i32,
    config_path: QString,
    save_status: QString,
}

impl qobject::SettingsStore {
    fn as_settings(&self) -> Settings {
        Settings {
            theme: Theme::from_index(self.theme_index.max(0) as usize),
            clock_style: ClockStyle::from_index(self.clock_style_index.max(0) as usize),
            hour_format: if self.hour_format == 1 {
                HourFormat::Twelve
            } else {
                HourFormat::TwentyFour
            },
            show_seconds: self.show_seconds,
            show_digital_time: self.show_digital_time,
            week_starts_monday: self.week_starts_monday,
            highlight_today: self.highlight_today,
            transparent_outer: self.transparent_outer,
            blur_background: self.blur_background,
            target_day: (self.target_day >= 1 && self.target_day <= 31)
                .then_some(self.target_day as u32),
        }
    }

    fn apply_settings(mut self: Pin<&mut Self>, settings: &Settings) {
        self.as_mut().rust_mut().theme_index = settings.theme.index() as i32;
        self.as_mut().rust_mut().clock_style_index = settings.clock_style.index() as i32;
        self.as_mut().rust_mut().hour_format = match settings.hour_format {
            HourFormat::TwentyFour => 0,
            HourFormat::Twelve => 1,
        };
        self.as_mut().rust_mut().show_seconds = settings.show_seconds;
        self.as_mut().rust_mut().show_digital_time = settings.show_digital_time;
        self.as_mut().rust_mut().week_starts_monday = settings.week_starts_monday;
        self.as_mut().rust_mut().highlight_today = settings.highlight_today;
        self.as_mut().rust_mut().transparent_outer = settings.transparent_outer;
        self.as_mut().rust_mut().blur_background = settings.blur_background;
        self.as_mut().rust_mut().target_day =
            settings.target_day.map(|d| d.clamp(1, 31) as i32).unwrap_or(0);
        self.as_mut().theme_index_changed();
        self.as_mut().clock_style_index_changed();
        self.as_mut().hour_format_changed();
        self.as_mut().show_seconds_changed();
        self.as_mut().show_digital_time_changed();
        self.as_mut().week_starts_monday_changed();
        self.as_mut().highlight_today_changed();
        self.as_mut().transparent_outer_changed();
        self.as_mut().blur_background_changed();
        self.as_mut().target_day_changed();
        self.as_mut().apply_window_effects();
    }

    fn persist(mut self: Pin<&mut Self>) {
        let message = match self.as_settings().save() {
            Ok(path) => format!("Saved to {}", path.display()),
            Err(err) => format!("Could not save settings: {err}"),
        };
        let next_version = self.settings_version + 1;
        self.as_mut().set_save_status(QString::from(&message));
        self.as_mut().set_settings_version(next_version);
    }

    pub fn set_theme_index(mut self: Pin<&mut Self>, value: i32) {
        let value = value.clamp(0, 3);
        if self.theme_index == value {
            return;
        }
        self.as_mut().rust_mut().theme_index = value;
        self.as_mut().theme_index_changed();
        self.as_mut().persist();
    }

    pub fn set_clock_style_index(mut self: Pin<&mut Self>, value: i32) {
        let max_idx = (ClockStyle::ALL.len() - 1) as i32;
        let value = value.clamp(0, max_idx);
        if self.clock_style_index == value {
            return;
        }
        self.as_mut().rust_mut().clock_style_index = value;
        self.as_mut().clock_style_index_changed();
        self.as_mut().persist();
    }

    pub fn set_hour_format(mut self: Pin<&mut Self>, value: i32) {
        let value = value.clamp(0, 1);
        if self.hour_format == value {
            return;
        }
        self.as_mut().rust_mut().hour_format = value;
        self.as_mut().hour_format_changed();
        self.as_mut().persist();
    }

    pub fn set_show_seconds(mut self: Pin<&mut Self>, value: bool) {
        if self.show_seconds == value {
            return;
        }
        self.as_mut().rust_mut().show_seconds = value;
        self.as_mut().show_seconds_changed();
        self.as_mut().persist();
    }

    pub fn set_show_digital_time(mut self: Pin<&mut Self>, value: bool) {
        if self.show_digital_time == value {
            return;
        }
        self.as_mut().rust_mut().show_digital_time = value;
        self.as_mut().show_digital_time_changed();
        self.as_mut().persist();
    }

    pub fn set_week_starts_monday(mut self: Pin<&mut Self>, value: bool) {
        if self.week_starts_monday == value {
            return;
        }
        self.as_mut().rust_mut().week_starts_monday = value;
        self.as_mut().week_starts_monday_changed();
        self.as_mut().persist();
    }

    pub fn set_highlight_today(mut self: Pin<&mut Self>, value: bool) {
        if self.highlight_today == value {
            return;
        }
        self.as_mut().rust_mut().highlight_today = value;
        self.as_mut().highlight_today_changed();
        self.as_mut().persist();
    }

    pub fn set_transparent_outer(mut self: Pin<&mut Self>, value: bool) {
        if self.transparent_outer == value {
            return;
        }
        self.as_mut().rust_mut().transparent_outer = value;
        self.as_mut().transparent_outer_changed();
        self.as_mut().apply_window_effects();
        self.as_mut().persist();
    }

    pub fn set_blur_background(mut self: Pin<&mut Self>, value: bool) {
        if self.blur_background == value {
            return;
        }
        self.as_mut().rust_mut().blur_background = value;
        self.as_mut().blur_background_changed();
        self.as_mut().apply_window_effects();
        self.as_mut().persist();
    }

    pub fn apply_window_effects(self: Pin<&mut Self>) {
        crate::qt::blur::set_blur_enabled(self.transparent_outer && self.blur_background);
    }

    pub fn set_target_day(mut self: Pin<&mut Self>, value: i32) {
        let value = if value <= 0 { 0 } else { value.clamp(1, 31) };
        if self.target_day == value {
            return;
        }
        self.as_mut().rust_mut().target_day = value;
        self.as_mut().target_day_changed();
        self.as_mut().persist();
    }

    pub fn reset_defaults(mut self: Pin<&mut Self>) {
        let settings = Settings::default();
        self.as_mut().apply_settings(&settings);
        self.as_mut().persist();
    }
}

impl cxx_qt::Initialize for qobject::SettingsStore {
    fn initialize(mut self: Pin<&mut Self>) {
        let settings = Settings::load();
        let path_text = match Settings::path() {
            Some(path) => format!("Config file: {}", path.display()),
            None => "Config file: (unavailable)".to_owned(),
        };
        self.as_mut().set_config_path(QString::from(&path_text));
        self.as_mut()
            .set_blur_supported(crate::qt::blur::is_supported());
        self.as_mut().apply_settings(&settings);
    }
}
