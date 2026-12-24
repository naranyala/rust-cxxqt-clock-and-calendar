//! Analog clock and digital readout for the egui fallback backend.

use chrono::{DateTime, Local, Timelike};
use eframe::egui::{self, Align2, Color32, FontId, Pos2, RichText, Sense, Stroke, Vec2};

use crate::fallback::theme::Palette;
use crate::settings::Settings;

// Shared maximum height so the analog clock area and the calendar grid align exactly.
pub const MAX_PANEL_CONTENT_HEIGHT: f32 = 360.0;

/// Scales both panels to the space left by the bottom settings drawer.
pub fn panel_content_height(available: f32) -> f32 {
    (available - 24.0).clamp(150.0, MAX_PANEL_CONTENT_HEIGHT)
}

pub fn show(ui: &mut egui::Ui, now: &DateTime<Local>, settings: &Settings, palette: &Palette) {
    let content_height = panel_content_height(ui.available_height());
    let clock_face_height = content_height - 56.0;
    let hour = now.hour();
    let minute = now.minute();
    let second = now.second();

    ui.group(|ui| {
        ui.label(
            RichText::new("Analog Clock")
                .size(22.0)
                .strong()
                .color(palette.text),
        );

        let desired = Vec2::new(ui.available_width().max(240.0), content_height);
        let (rect, _) = ui.allocate_exact_size(desired, Sense::hover());
        let face_rect = egui::Rect::from_min_max(
            rect.min,
            egui::pos2(rect.max.x, rect.min.y + clock_face_height),
        );
        let time_rect = egui::Rect::from_min_max(
            egui::pos2(rect.min.x, rect.min.y + clock_face_height),
            rect.max,
        );
        let painter = ui.painter_at(rect);
        let center = face_rect.center();
        let radius = face_rect.width().min(face_rect.height()) * 0.42;

        painter.circle_filled(center, radius + 18.0, palette.panel);
        painter.circle_stroke(center, radius, Stroke::new(3.0_f32, palette.face_border));
        painter.circle_filled(center, radius - 4.0, palette.face);

        draw_marks(&painter, center, radius, palette);
        draw_numbers(&painter, center, radius, palette);

        let sec = second as f32;
        let min = minute as f32
            + if settings.show_seconds {
                sec / 60.0
            } else {
                0.0
            };
        let hr = ((hour % 12) as f32) + min / 60.0;

        draw_hand(
            &painter,
            center,
            hr * std::f32::consts::TAU / 12.0,
            radius * 0.55,
            6.0,
            palette.hour_hand,
        );
        draw_hand(
            &painter,
            center,
            min * std::f32::consts::TAU / 60.0,
            radius * 0.78,
            4.0,
            palette.minute_hand,
        );
        if settings.show_seconds {
            draw_hand(
                &painter,
                center,
                sec * std::f32::consts::TAU / 60.0,
                radius * 0.88,
                2.0,
                palette.second_hand,
            );
            painter.circle_filled(center, 7.0, palette.second_hand);
            painter.circle_stroke(center, 7.0, Stroke::new(2.0_f32, Color32::WHITE));
        } else {
            painter.circle_filled(center, 6.0, palette.minute_hand);
        }

        if settings.show_digital_time {
            painter.text(
                time_rect.center(),
                Align2::CENTER_CENTER,
                settings.format_time(hour, minute, second),
                FontId::monospace(28.0),
                palette.text,
            );
        }
    });
}

fn draw_marks(painter: &egui::Painter, center: Pos2, radius: f32, palette: &Palette) {
    for i in 0..60 {
        let angle = (i as f32) * std::f32::consts::TAU / 60.0 - std::f32::consts::FRAC_PI_2;
        let outer = center + Vec2::new(angle.cos(), angle.sin()) * (radius - 6.0);
        let inner_r = if i % 5 == 0 {
            radius - 24.0
        } else {
            radius - 14.0
        };
        let inner = center + Vec2::new(angle.cos(), angle.sin()) * inner_r;
        let stroke = if i % 5 == 0 {
            Stroke::new(3.0_f32, palette.mark_strong)
        } else {
            Stroke::new(1.0_f32, palette.mark)
        };
        painter.line_segment([inner, outer], stroke);
    }
}

fn draw_numbers(painter: &egui::Painter, center: Pos2, radius: f32, palette: &Palette) {
    for n in 1..=12 {
        let angle = (n as f32) * std::f32::consts::TAU / 12.0 - std::f32::consts::FRAC_PI_2;
        let pos = center + Vec2::new(angle.cos(), angle.sin()) * (radius - 42.0);
        painter.text(
            pos,
            Align2::CENTER_CENTER,
            n.to_string(),
            FontId::proportional(16.0),
            palette.text,
        );
    }
}

fn draw_hand(
    painter: &egui::Painter,
    center: Pos2,
    angle_rad: f32,
    len: f32,
    width: f32,
    color: Color32,
) {
    let angle = angle_rad - std::f32::consts::FRAC_PI_2;
    let tip = center + Vec2::new(angle.cos(), angle.sin()) * len;
    let tail = center - Vec2::new(angle.cos(), angle.sin()) * (len * 0.15);
    painter.line_segment([tail, tip], Stroke::new(width, color));
}
