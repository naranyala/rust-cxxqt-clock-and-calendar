//! Settings page for the egui fallback backend (persists via `crate::settings`).

use eframe::egui::{self, RichText};

use crate::fallback::theme::Palette;
use crate::settings::{HourFormat, Settings, Theme};

pub fn show(
    ui: &mut egui::Ui,
    settings: &mut Settings,
    palette: &Palette,
    status: &mut Option<String>,
) {
    let mut dirty = false;

    ui.group(|ui| {
        ui.label(
            RichText::new("Settings")
                .size(22.0)
                .strong()
                .color(palette.text),
        );
        ui.label(
            RichText::new("Changes are saved automatically to your user config directory.")
                .color(palette.muted),
        );
        ui.separator();

        ui.horizontal(|ui| {
            ui.label(RichText::new("Theme").color(palette.text));
            egui::ComboBox::from_id_salt("settings_theme")
                .selected_text(settings.theme.label())
                .show_ui(ui, |ui| {
                    for theme in Theme::ALL {
                        if ui
                            .selectable_label(settings.theme == theme, theme.label())
                            .clicked()
                        {
                            settings.theme = theme;
                            dirty = true;
                        }
                    }
                });
        });

        ui.horizontal(|ui| {
            ui.label(RichText::new("Time format").color(palette.text));
            for format in [HourFormat::TwentyFour, HourFormat::Twelve] {
                if ui
                    .radio_value(&mut settings.hour_format, format, format.label())
                    .changed()
                {
                    dirty = true;
                }
            }
        });

        ui.separator();
        toggle(ui, "Show seconds", &mut settings.show_seconds, &mut dirty);
        toggle(
            ui,
            "Show digital time",
            &mut settings.show_digital_time,
            &mut dirty,
        );
        toggle(
            ui,
            "Start week on Monday",
            &mut settings.week_starts_monday,
            &mut dirty,
        );
        toggle(
            ui,
            "Highlight today in calendar",
            &mut settings.highlight_today,
            &mut dirty,
        );

        ui.separator();
        if ui.button("Reset to defaults").clicked() {
            settings.reset();
            dirty = true;
        }

        if dirty {
            *status = Some(save_status(settings));
        }
        if let Some(message) = status {
            ui.label(RichText::new(message.as_str()).small().color(palette.muted));
        }
        if let Some(path) = Settings::path() {
            ui.label(
                RichText::new(format!("Config file: {}", path.display()))
                    .small()
                    .color(palette.empty),
            );
        }
    });
}

fn toggle(ui: &mut egui::Ui, label: &str, value: &mut bool, dirty: &mut bool) {
    if ui.checkbox(value, label).changed() {
        *dirty = true;
    }
}

fn save_status(settings: &Settings) -> String {
    match settings.save() {
        Ok(path) => format!("Saved to {}", path.display()),
        Err(err) => format!("Could not save settings: {err}"),
    }
}
