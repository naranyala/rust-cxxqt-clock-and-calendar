//! Persistent application configuration.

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

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum ClockStyle {
    #[default]
    Classic,
    Minimal,
    Roman,
    Chrono,
    Arc,
    Retro,
    Diver,
    Skeleton,
    Neon,
    Sunburst,
    Orbit,
    Binary,
}

impl ClockStyle {
    pub const ALL: [ClockStyle; 12] = [
        ClockStyle::Classic,
        ClockStyle::Minimal,
        ClockStyle::Roman,
        ClockStyle::Chrono,
        ClockStyle::Arc,
        ClockStyle::Retro,
        ClockStyle::Diver,
        ClockStyle::Skeleton,
        ClockStyle::Neon,
        ClockStyle::Sunburst,
        ClockStyle::Orbit,
        ClockStyle::Binary,
    ];

    pub const fn index(self) -> usize {
        match self {
            ClockStyle::Classic => 0,
            ClockStyle::Minimal => 1,
            ClockStyle::Roman => 2,
            ClockStyle::Chrono => 3,
            ClockStyle::Arc => 4,
            ClockStyle::Retro => 5,
            ClockStyle::Diver => 6,
            ClockStyle::Skeleton => 7,
            ClockStyle::Neon => 8,
            ClockStyle::Sunburst => 9,
            ClockStyle::Orbit => 10,
            ClockStyle::Binary => 11,
        }
    }

    pub const fn label(self) -> &'static str {
        match self {
            ClockStyle::Classic => "Classic",
            ClockStyle::Minimal => "Minimal",
            ClockStyle::Roman => "Roman",
            ClockStyle::Chrono => "Chrono",
            ClockStyle::Arc => "Arc",
            ClockStyle::Retro => "Retro",
            ClockStyle::Diver => "Diver",
            ClockStyle::Skeleton => "Skeleton",
            ClockStyle::Neon => "Neon",
            ClockStyle::Sunburst => "Sunburst",
            ClockStyle::Orbit => "Orbit",
            ClockStyle::Binary => "Binary",
        }
    }

    pub fn from_index(index: usize) -> Self {
        Self::ALL.get(index).copied().unwrap_or_default()
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct Settings {
    pub theme: Theme,
    pub clock_style: ClockStyle,
    pub hour_format: HourFormat,
    pub show_seconds: bool,
    pub show_digital_time: bool,
    pub week_starts_monday: bool,
    pub highlight_today: bool,
    /// Makes the outer window background transparent (with translucent cards).
    pub transparent_outer: bool,
    /// Enables OS-level blur behind the window when `transparent_outer` is enabled.
    pub blur_background: bool,
    /// Optional day of month (1..=31) used by the monthly countdown card.
    pub target_day: Option<u32>,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            theme: Theme::Nordic,
            clock_style: ClockStyle::Classic,
            hour_format: HourFormat::TwentyFour,
            show_seconds: true,
            show_digital_time: true,
            week_starts_monday: false,
            highlight_today: true,
            transparent_outer: false,
            blur_background: false,
            target_day: None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MonthlyCountdown {
    pub target_day: u32,
    pub next_date: NaiveDate,
    pub prev_date: NaiveDate,
    pub days_remaining: i64,
    pub cycle_days: i64,
    pub clamped: bool,
}

impl MonthlyCountdown {
    /// Progress through the current monthly cycle in `0.0..=1.0`.
    pub fn progress(&self) -> f64 {
        if self.cycle_days <= 0 {
            return 1.0;
        }
        let elapsed = (self.cycle_days - self.days_remaining).clamp(0, self.cycle_days);
        elapsed as f64 / self.cycle_days as f64
    }
}

fn days_in_month(year: i32, month: u32) -> u32 {
    let (next_year, next_month) = if month == 12 {
        (year + 1, 1)
    } else {
        (year, month + 1)
    };
    NaiveDate::from_ymd_opt(next_year, next_month, 1)
        .and_then(|d| d.pred_opt())
        .map(|d| d.day())
        .unwrap_or(28)
}

fn shift_month(year: i32, month: u32, delta: i32) -> (i32, u32) {
    let total = year * 12 + (month as i32 - 1) + delta;
    (total.div_euclid(12), (total.rem_euclid(12) + 1) as u32)
}

fn clamped_date(year: i32, month: u32, target_day: u32) -> NaiveDate {
    let max_day = days_in_month(year, month);
    let day = target_day.clamp(1, max_day);
    NaiveDate::from_ymd_opt(year, month, day).expect("clamped calendar date is always valid")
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

    /// Computes the monthly countdown for `target_day` relative to `today`.
    pub fn monthly_countdown(&self, today: NaiveDate) -> Option<MonthlyCountdown> {
        let target_day = self.target_day?.clamp(1, 31);
        let (year, month) = (today.year(), today.month());
        let this_month_target = clamped_date(year, month, target_day);

        let (prev_date, next_date) = if today <= this_month_target {
            let (py, pm) = shift_month(year, month, -1);
            (clamped_date(py, pm, target_day), this_month_target)
        } else {
            let (ny, nm) = shift_month(year, month, 1);
            (this_month_target, clamped_date(ny, nm, target_day))
        };

        let days_remaining = (next_date - today).num_days();
        let cycle_days = (next_date - prev_date).num_days().max(1);
        let clamped = next_date.day() != target_day;

        Some(MonthlyCountdown {
            target_day,
            next_date,
            prev_date,
            days_remaining,
            cycle_days,
            clamped,
        })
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
        assert_eq!(settings.clock_style, ClockStyle::Classic);
        assert!(settings.highlight_today);
        assert!(settings.show_seconds);
        assert!(!settings.transparent_outer);
        assert!(!settings.blur_background);
        assert_eq!(settings.target_day, None);
    }

    #[test]
    fn clock_style_roundtrips_and_indexes() {
        for style in ClockStyle::ALL {
            assert_eq!(ClockStyle::from_index(style.index()), style);
        }
        assert_eq!(ClockStyle::from_index(99), ClockStyle::Classic);
        let json = serde_json::to_string(&ClockStyle::Chrono).unwrap();
        assert_eq!(json, r#""chrono""#);
        let parsed: ClockStyle = serde_json::from_str(&json).unwrap();
        assert_eq!(parsed, ClockStyle::Chrono);
        let orbit: ClockStyle = serde_json::from_str(r#""orbit""#).unwrap();
        assert_eq!(orbit, ClockStyle::Orbit);
        assert_eq!(orbit.index(), 10);
    }

    #[test]
    fn monthly_countdown_upcoming_today_and_passed() {
        let mut settings = Settings::default();
        settings.target_day = Some(15);

        // Upcoming in same month
        let c = settings
            .monthly_countdown(NaiveDate::from_ymd_opt(2026, 12, 10).unwrap())
            .unwrap();
        assert_eq!(c.next_date, NaiveDate::from_ymd_opt(2026, 12, 15).unwrap());
        assert_eq!(c.days_remaining, 5);
        assert_eq!(c.cycle_days, 30);
        assert!(!c.clamped);

        // Exact target day
        let c = settings
            .monthly_countdown(NaiveDate::from_ymd_opt(2026, 12, 15).unwrap())
            .unwrap();
        assert_eq!(c.days_remaining, 0);
        assert_eq!(c.progress(), 1.0);

        // Passed in December -> rolls over to January next year
        let c = settings
            .monthly_countdown(NaiveDate::from_ymd_opt(2026, 12, 24).unwrap())
            .unwrap();
        assert_eq!(c.next_date, NaiveDate::from_ymd_opt(2027, 1, 15).unwrap());
        assert_eq!(c.days_remaining, 22);
        assert_eq!(c.cycle_days, 31);
    }

    #[test]
    fn monthly_countdown_clamps_short_months() {
        let mut settings = Settings::default();
        settings.target_day = Some(31);

        // Non-leap Feb 2026
        let c = settings
            .monthly_countdown(NaiveDate::from_ymd_opt(2026, 2, 10).unwrap())
            .unwrap();
        assert_eq!(c.next_date, NaiveDate::from_ymd_opt(2026, 2, 28).unwrap());
        assert_eq!(c.days_remaining, 18);
        assert!(c.clamped);

        // Leap Feb 2028
        let c = settings
            .monthly_countdown(NaiveDate::from_ymd_opt(2028, 2, 10).unwrap())
            .unwrap();
        assert_eq!(c.next_date, NaiveDate::from_ymd_opt(2028, 2, 29).unwrap());
        assert_eq!(c.days_remaining, 19);
        assert!(c.clamped);
    }
}
