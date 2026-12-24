//! Monthly calendar grid for the egui fallback backend.

use chrono::{DateTime, Datelike, Local};
use eframe::egui::{self, Align2, Color32, FontId, RichText, Sense, Stroke, Vec2};

use crate::fallback::clock_panel::panel_content_height;
use crate::fallback::theme::Palette;
use crate::settings::Settings;

pub fn show(ui: &mut egui::Ui, now: &DateTime<Local>, settings: &Settings, palette: &Palette) {
    let content_height = panel_content_height(ui.available_height());
    let (year, month, day) = (now.year(), now.month(), now.day());

    ui.group(|ui| {
        ui.label(
            RichText::new("Calendar")
                .size(22.0)
                .strong()
                .color(palette.text),
        );
        ui.label(
            RichText::new(format!("{} {}", month_name(month), year))
                .size(30.0)
                .strong()
                .color(palette.text),
        );
        ui.label(
            RichText::new(format!("Today: {:04}-{:02}-{:02}", year, month, day))
                .color(palette.muted),
        );
        ui.add_space(8.0);

        // 1 header row + 6 week rows + 6 vertical gaps == PANEL_CONTENT_HEIGHT.
        let grid_spacing = 6.0_f32;
        let header_height = 24.0_f32;
        let cell_height = (PANEL_CONTENT_HEIGHT - header_height - grid_spacing * 6.0) / 6.0;

        egui::Grid::new("calendar_grid")
            .spacing(Vec2::new(grid_spacing, grid_spacing))
            .show(ui, |ui| {
                for header in settings.weekday_headers() {
                    ui.add_sized(
                        [48.0, header_height],
                        egui::Label::new(RichText::new(header).strong().color(palette.accent))
                            .selectable(false),
                    );
                }
                ui.end_row();

                let offset = settings.first_weekday_offset(year, month);
                let total_days = days_in_month(year, month);
                for cell in 0..42 {
                    let day_num = cell - offset + 1;
                    let in_month = day_num >= 1 && day_num <= total_days;
                    let is_today = settings.highlight_today && in_month && day_num == day as i32;
                    let text = if in_month {
                        day_num.to_string()
                    } else {
                        String::new()
                    };

                    let (bg, fg, stroke) = if is_today {
                        (
                            palette.today_bg,
                            palette.today_fg,
                            Stroke::new(1.0_f32, palette.accent),
                        )
                    } else if in_month {
                        (
                            palette.calendar_cell,
                            palette.text,
                            Stroke::new(1.0_f32, palette.border),
                        )
                    } else {
                        (
                            Color32::TRANSPARENT,
                            palette.empty,
                            Stroke::new(1.0_f32, Color32::TRANSPARENT),
                        )
                    };

                    let (rect, _) =
                        ui.allocate_exact_size(Vec2::new(48.0, cell_height), Sense::hover());
                    ui.painter()
                        .rect(rect, 8.0, bg, stroke, egui::StrokeKind::Inside);
                    ui.painter().text(
                        rect.center(),
                        Align2::CENTER_CENTER,
                        text,
                        FontId::proportional(15.0),
                        fg,
                    );

                    if (cell + 1) % 7 == 0 {
                        ui.end_row();
                    }
                }
            });
    });
}

fn month_name(month: u32) -> &'static str {
    match month {
        1 => "January",
        2 => "February",
        3 => "March",
        4 => "April",
        5 => "May",
        6 => "June",
        7 => "July",
        8 => "August",
        9 => "September",
        10 => "October",
        11 => "November",
        12 => "December",
        _ => "Unknown",
    }
}

fn days_in_month(year: i32, month: u32) -> i32 {
    let (next_year, next_month) = if month == 12 {
        (year + 1, 1)
    } else {
        (year, month + 1)
    };
    let first_next = chrono::NaiveDate::from_ymd_opt(next_year, next_month, 1).unwrap();
    (first_next - chrono::Duration::days(1)).day() as i32
}
