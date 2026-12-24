//! Shared, persistent application configuration used by both GUI backends.

use std::fs;
use std::path::PathBuf;

use chrono::{Datelike, NaiveDate};
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Theme {
    #[default]
    Nordic,
    Solar,
    Mint,
    Noir,
}

impl Theme {
    pub const ALL: [Theme; 4] = [Theme::Nordic, Theme::Solar, Theme::Mint, Theme::Noir];

    pub const fn index(self) -> usize {
        match self {
            Theme::Nordic => 0,
            Theme::Solar => 1,
            Theme::Mint => 2,
            Theme::Noir => 3,
        }
    }

    pub const fn label(self) -> &'static str {
        match self {
            Theme::Nordic => "Nordic",
            Theme::Solar => "Solar",
            Theme::Mint => "Mint",
            Theme::Noir => "Noir",
        }
    }

    pub fn from_index(index: usize) -> Self {
        Self::ALL.get(index).copied().unwrap_or_default()
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum HourFormat {
    #[default]
    TwentyFour,
    Twelve,
}

impl HourFormat {
    pub const fn label(self) -> &'static str {
        match self {
            HourFormat::TwentyFour => "24-hour",
            HourFormat::Twelve => "12-hour (AM/PM)",
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct Settings {
    pub theme: Theme,
    pub hour_format: HourFormat,
    pub show_seconds: bool,
    pub show_digital_time: bool,
    pub week_starts_monday: bool,
    pub highlight_today: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            theme: Theme::Nordic,
            hour_format: HourFormat::TwentyFour,
            show_seconds: true,
            show_digital_time: true,
            week_starts_monday: false,
            highlight_today: true,
        }
    }
}

impl Settings {
    /// User-specific config file location, e.g. `%APPDATA%\RustClockCalendar\settings.json`.
    pub fn path() -> Option<PathBuf> {
        #[cfg(windows)]
        let base = std::env::var_os("APPDATA").map(PathBuf::from);
        #[cfg(target_os = "macos")]
        let base = std::env::var_os("HOME")
            .map(|home| PathBuf::from(home).join("Library/Application Support"));
        #[cfg(not(any(windows, target_os = "macos")))]
        let base = std::env::var_os("XDG_CONFIG_HOME")
            .map(PathBuf::from)
            .or_else(|| std::env::var_os("HOME").map(|home| PathBuf::from(home).join(".config")));

        base.map(|dir| dir.join("RustClockCalendar").join("settings.json"))
    }

    /// Loads settings from disk, falling back to defaults if missing or invalid.
    pub fn load() -> Self {
        Self::path()
            .and_then(|path| fs::read_to_string(path).ok())
            .and_then(|json| serde_json::from_str(&json).ok())
            .unwrap_or_default()
    }

    /// Persists settings as pretty JSON, creating parent directories as needed.
    pub fn save(&self) -> std::io::Result<PathBuf> {
        let path = Self::path().ok_or_else(|| {
            std::io::Error::new(
                std::io::ErrorKind::NotFound,
                "cannot determine a user configuration directory",
            )
        })?;
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }
        let json = serde_json::to_string_pretty(self).map_err(std::io::Error::other)?;
        fs::write(&path, json)?;
        Ok(path)
    }

    pub fn reset(&mut self) {
        *self = Self::default();
    }

    pub fn format_time(&self, hour: u32, minute: u32, second: u32) -> String {
        match self.hour_format {
            HourFormat::TwentyFour => {
                if self.show_seconds {
                    format!("{hour:02}:{minute:02}:{second:02}")
                } else {
                    format!("{hour:02}:{minute:02}")
                }
            }
            HourFormat::Twelve => {
                let (h12, period) = if hour < 12 {
                    (hour, "AM")
                } else {
                    (hour - 12, "PM")
                };
                let h12 = if h12 == 0 { 12 } else { h12 };
                if self.show_seconds {
                    format!("{h12:02}:{minute:02}:{second:02} {period}")
                } else {
                    format!("{h12:02}:{minute:02} {period}")
                }
            }
        }
    }

    pub fn weekday_headers(&self) -> [&'static str; 7] {
        if self.week_starts_monday {
            ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        } else {
            ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        }
    }

    /// Column index (0-based) of the 1st of the month for the configured week start.
    pub fn first_weekday_offset(&self, year: i32, month: u32) -> i32 {
        let Some(first) = NaiveDate::from_ymd_opt(year, month, 1) else {
            return 0;
        };
        // chrono: Mon=0..Sun=6; convert to Sun=0..Sat=6 first.
        let sun0 = (first.weekday().num_days_from_monday() as i32 + 1) % 7;
        if self.week_starts_monday {
            (sun0 + 6) % 7
        } else {
            sun0
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_time_format_is_24h_with_seconds() {
        let settings = Settings::default();
        assert_eq!(settings.format_time(9, 5, 3), "09:05:03");
    }

    #[test]
    fn twelve_hour_format_handles_midnight_and_noon() {
        let mut settings = Settings::default();
        settings.hour_format = HourFormat::Twelve;
        assert_eq!(settings.format_time(0, 15, 0), "12:15:00 AM");
        assert_eq!(settings.format_time(12, 30, 0), "12:30:00 PM");
        assert_eq!(settings.format_time(18, 45, 9), "06:45:09 PM");
        settings.show_seconds = false;
        assert_eq!(settings.format_time(18, 45, 9), "06:45 PM");
    }

    #[test]
    fn week_offset_respects_week_start() {
        // 2026-12-24 is a Thursday.
        let mut settings = Settings::default();
        assert_eq!(settings.first_weekday_offset(2026, 12), 2); // Dec 1, 2026 is Tuesday
        settings.week_starts_monday = true;
        assert_eq!(settings.first_weekday_offset(2026, 12), 1);
        assert_eq!(settings.weekday_headers()[0], "Mon");
    }

    #[test]
    fn missing_fields_deserialize_to_defaults() {
        let settings: Settings = serde_json::from_str(r#"{"theme":"noir"}"#).unwrap();
        assert_eq!(settings.theme, Theme::Noir);
        assert!(settings.highlight_today);
        assert!(settings.show_seconds);
    }
}
