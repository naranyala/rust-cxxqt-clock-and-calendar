//! egui fallback frontend, split into focused panels and a shared dark palette.

mod calendar_panel;
mod clock_panel;
mod settings_panel;
pub mod theme;

use std::time::Duration;

use chrono::Local;
use eframe::egui::{self, RichText};

use crate::settings::Settings;
use theme::Palette;

pub fn run() -> eframe::Result<()> {
    let options = eframe::NativeOptions {
        viewport: egui::ViewportBuilder::default()
            .with_inner_size([920.0, 620.0])
            .with_min_inner_size([720.0, 480.0]),
        ..Default::default()
    };
    eframe::run_native(
        "Rust Clock & Calendar",
        options,
        Box::new(|_cc| Ok(Box::new(App::new()))),
    )
}

struct App {
    settings: Settings,
    settings_expanded: bool,
    save_status: Option<String>,
}

impl App {
    fn new() -> Self {
        Self {
            settings: Settings::load(),
            settings_expanded: false,
            save_status: None,
        }
    }
}

impl eframe::App for App {
    fn update(&mut self, ctx: &egui::Context, _frame: &mut eframe::Frame) {
        ctx.request_repaint_after(Duration::from_millis(250));

        let palette = Palette::from_theme(self.settings.theme);
        ctx.set_visuals(palette.visuals());

        // Bottom settings drawer: collapsed by default, expands over the bottom of the
        // window so the clock and calendar above stay visible and update live.
        egui::TopBottomPanel::bottom("settings_drawer").show(ctx, |ui| {
            ui.horizontal(|ui| {
                let chevron = if self.settings_expanded { "▼" } else { "▲" };
                if ui
                    .selectable_label(false, RichText::new(format!("{chevron} Settings")).strong())
                    .clicked()
                {
                    self.settings_expanded = !self.settings_expanded;
                }
                if !self.settings_expanded {
                    ui.label(
                        RichText::new("Theme, time format, display options").color(palette.muted),
                    );
                }
                ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                    ui.label(
                        RichText::new(format!("Theme: {}", self.settings.theme.label()))
                            .color(palette.muted),
                    );
                });
            });
            if self.settings_expanded {
                ui.separator();
                settings_panel::show(ui, &mut self.settings, &palette, &mut self.save_status);
            }
        });

        // Always visible: shrinks as the settings drawer expands.
        egui::CentralPanel::default().show(ctx, |ui| {
            ui.horizontal(|ui| {
                ui.heading(RichText::new("Rust Analog Clock + Calendar").color(palette.text));
                ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                    ui.label(
                        RichText::new(format!("Live preview • {}", self.settings.theme.label()))
                            .color(palette.muted),
                    );
                });
            });
            ui.separator();

            let now = Local::now();
            ui.columns(2, |cols| {
                clock_panel::show(&mut cols[0], &now, &self.settings, &palette);
                calendar_panel::show(&mut cols[1], &now, &self.settings, &palette);
            });
        });
    }
}
