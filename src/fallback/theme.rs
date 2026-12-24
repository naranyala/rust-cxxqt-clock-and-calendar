//! Dark-only palettes mirroring `qml/main.qml`, shared by all fallback panels.

use eframe::egui::{Color32, Stroke, Visuals};

use crate::settings::Theme;

pub struct Palette {
    pub bg: Color32,
    pub panel: Color32,
    pub border: Color32,
    pub text: Color32,
    pub muted: Color32,
    pub accent: Color32,
    pub face: Color32,
    pub face_border: Color32,
    pub mark: Color32,
    pub mark_strong: Color32,
    pub hour_hand: Color32,
    pub minute_hand: Color32,
    pub second_hand: Color32,
    pub calendar_cell: Color32,
    pub today_bg: Color32,
    pub today_fg: Color32,
    pub empty: Color32,
}

const fn rgb(hex: u32) -> Color32 {
    Color32::from_rgb((hex >> 16) as u8, (hex >> 8) as u8, hex as u8)
}

impl Palette {
    pub fn from_theme(theme: Theme) -> Self {
        match theme {
            Theme::Nordic => Self {
                bg: rgb(0x101418),
                panel: rgb(0x182028),
                border: rgb(0x2a3a46),
                text: rgb(0xd7e3ea),
                muted: rgb(0x9fb3bf),
                accent: rgb(0x8fd3ff),
                face: rgb(0x0f151a),
                face_border: rgb(0x7fb3d5),
                mark: rgb(0x9fb3bf),
                mark_strong: rgb(0xe8f1f5),
                hour_hand: rgb(0xf2f6f8),
                minute_hand: rgb(0x8fd3ff),
                second_hand: rgb(0xff7b72),
                calendar_cell: rgb(0x11181d),
                today_bg: rgb(0x2d6a8f),
                today_fg: rgb(0xffffff),
                empty: rgb(0x55646e),
            },
            Theme::Solar => Self {
                bg: rgb(0x18130c),
                panel: rgb(0x221b12),
                border: rgb(0x463724),
                text: rgb(0xf2e4ce),
                muted: rgb(0xbfa98a),
                accent: rgb(0xe6a44c),
                face: rgb(0x14100a),
                face_border: rgb(0xc07a1a),
                mark: rgb(0x8c7758),
                mark_strong: rgb(0xe8d3b0),
                hour_hand: rgb(0xf5e8d0),
                minute_hand: rgb(0xe6a44c),
                second_hand: rgb(0xe06b5c),
                calendar_cell: rgb(0x1c160e),
                today_bg: rgb(0x8c5716),
                today_fg: rgb(0xfff5e4),
                empty: rgb(0x6b5b46),
            },
            Theme::Mint => Self {
                bg: rgb(0x0d1715),
                panel: rgb(0x14221f),
                border: rgb(0x25423b),
                text: rgb(0xd9eee8),
                muted: rgb(0x8fb5aa),
                accent: rgb(0x4fd1b5),
                face: rgb(0x0b1412),
                face_border: rgb(0x2a9d8f),
                mark: rgb(0x6d968b),
                mark_strong: rgb(0xd2ebe4),
                hour_hand: rgb(0xe6f5f0),
                minute_hand: rgb(0x4fd1b5),
                second_hand: rgb(0xe76f51),
                calendar_cell: rgb(0x101b18),
                today_bg: rgb(0x1f6d60),
                today_fg: rgb(0xffffff),
                empty: rgb(0x4c6b62),
            },
            Theme::Noir => Self {
                bg: rgb(0x0b0d10),
                panel: rgb(0x15181d),
                border: rgb(0x2a2f38),
                text: rgb(0xeceff4),
                muted: rgb(0x9aa3af),
                accent: rgb(0x88c0d0),
                face: rgb(0x0f1318),
                face_border: rgb(0x88c0d0),
                mark: rgb(0x6b7280),
                mark_strong: rgb(0xe5e7eb),
                hour_hand: rgb(0xeceff4),
                minute_hand: rgb(0x88c0d0),
                second_hand: rgb(0xbf616a),
                calendar_cell: rgb(0x101318),
                today_bg: rgb(0x5e81ac),
                today_fg: rgb(0xeceff4),
                empty: rgb(0x5b6470),
            },
        }
    }

    pub fn visuals(&self) -> Visuals {
        let mut visuals = Visuals::dark();
        visuals.window_fill = self.bg;
        visuals.panel_fill = self.bg;
        visuals.extreme_bg_color = self.face;
        visuals.widgets.noninteractive.bg_fill = self.panel;
        visuals.widgets.noninteractive.bg_stroke = Stroke::new(1.0_f32, self.border);
        visuals.widgets.noninteractive.fg_stroke = Stroke::new(1.0_f32, self.text);
        visuals.widgets.active.bg_fill = self.today_bg;
        visuals.widgets.active.fg_stroke = Stroke::new(1.0_f32, self.today_fg);
        visuals.widgets.hovered.bg_fill = self.calendar_cell;
        visuals.widgets.hovered.fg_stroke = Stroke::new(1.0_f32, self.text);
        visuals.selection.bg_fill = self.today_bg;
        visuals.selection.stroke = Stroke::new(1.0_f32, self.accent);
        visuals
    }
}
