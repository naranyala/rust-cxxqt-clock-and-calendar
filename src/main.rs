#[cfg(feature = "qt")]
pub mod clock;

#[cfg(all(feature = "qt", feature = "fallback"))]
compile_error!("Enable only one GUI backend at a time: use default features (Qt/CXX-Qt) or --no-default-features --features fallback (egui fallback).");

#[cfg(feature = "qt")]
fn run_qt_gui() {
    use cxx_qt_lib::{QGuiApplication, QQmlApplicationEngine, QUrl};

    // Create the application and engine
    let mut app = QGuiApplication::new();
    let mut engine = QQmlApplicationEngine::new();

    // Load the QML path into the engine.
    // Path format: qrc:/qt/qml/<module-uri-with-slashes>/<qml-file>
    if let Some(engine) = engine.as_mut() {
        engine.load(&QUrl::from(
            "qrc:/qt/qml/com/example/clock/qml/main.qml",
        ));
    }

    // Start the app
    if let Some(app) = app.as_mut() {
        app.exec();
    }
}

#[cfg(feature = "fallback")]
mod fallback {
    use chrono::{Datelike, Local, Timelike};
    use eframe::egui::{self, Align2, Color32, FontId, Pos2, RichText, Sense, Stroke, Vec2};

    pub fn run() -> eframe::Result<()> {
        let options = eframe::NativeOptions {
            viewport: egui::ViewportBuilder::default().with_inner_size([920.0, 520.0]),
            ..Default::default()
        };
        eframe::run_native(
            "Rust Clock & Calendar (Fallback GUI)",
            options,
            Box::new(|_cc| Ok(Box::new(App::default()))),
        )
    }

    #[derive(Default)]
    struct App;

    impl eframe::App for App {
        fn update(&mut self, ctx: &egui::Context, _frame: &mut eframe::Frame) {
            ctx.request_repaint_after(std::time::Duration::from_millis(250));

            let now = Local::now();
            let hour = now.hour() as i32;
            let minute = now.minute() as i32;
            let second = now.second() as i32;
            let year = now.year();
            let month = now.month() as i32;
            let day = now.day() as i32;

            egui::CentralPanel::default().show(ctx, |ui| {
                ui.horizontal(|ui| {
                    ui.heading("Rust Analog Clock + Calendar");
                    ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                        ui.label(RichText::new("Fallback GUI (no Qt required)").small());
                    });
                });
                ui.separator();

                ui.columns(2, |cols| {
                    draw_clock_panel(&mut cols[0], hour, minute, second);
                    draw_calendar_panel(&mut cols[1], year, month, day);
                });
            });
        }
    }

    fn draw_clock_panel(ui: &mut egui::Ui, hour: i32, minute: i32, second: i32) {
        ui.group(|ui| {
            ui.label(RichText::new("Analog Clock").size(22.0).strong());
            let desired = Vec2::new(ui.available_width().max(280.0), 360.0);
            let (rect, _resp) = ui.allocate_exact_size(desired, Sense::hover());
            let painter = ui.painter_at(rect);
            let center = rect.center();
            let radius = rect.width().min(rect.height()) * 0.42;

            painter.circle_filled(center, radius + 18.0, Color32::from_rgb(24, 32, 40));
            painter.circle_stroke(
                center,
                radius,
                Stroke::new(3.0, Color32::from_rgb(127, 179, 213)),
            );
            painter.circle_filled(center, radius - 4.0, Color32::from_rgb(15, 21, 26));

            // Minute/hour marks
            for i in 0..60 {
                let angle =
                    (i as f32) * std::f32::consts::TAU / 60.0 - std::f32::consts::FRAC_PI_2;
                let outer = center + Vec2::new(angle.cos(), angle.sin()) * (radius - 6.0);
                let inner_r = if i % 5 == 0 { radius - 24.0 } else { radius - 14.0 };
                let inner = center + Vec2::new(angle.cos(), angle.sin()) * inner_r;
                let stroke = if i % 5 == 0 {
                    Stroke::new(3.0, Color32::from_rgb(232, 241, 245))
                } else {
                    Stroke::new(1.0, Color32::from_rgb(120, 140, 150))
                };
                painter.line_segment([inner, outer], stroke);
            }

            // Numbers
            for n in 1..=12 {
                let angle =
                    (n as f32) * std::f32::consts::TAU / 12.0 - std::f32::consts::FRAC_PI_2;
                let pos = center + Vec2::new(angle.cos(), angle.sin()) * (radius - 42.0);
                painter.text(
                    pos,
                    Align2::CENTER_CENTER,
                    n.to_string(),
                    FontId::proportional(16.0),
                    Color32::from_rgb(215, 227, 234),
                );
            }

            let sec = second as f32;
            let min = minute as f32 + sec / 60.0;
            let hr = ((hour % 12) as f32) + min / 60.0;

            draw_hand(
                &painter,
                center,
                hr * std::f32::consts::TAU / 12.0,
                radius * 0.55,
                6.0,
                Color32::from_rgb(242, 246, 248),
            );
            draw_hand(
                &painter,
                center,
                min * std::f32::consts::TAU / 60.0,
                radius * 0.78,
                4.0,
                Color32::from_rgb(143, 211, 255),
            );
            draw_hand(
                &painter,
                center,
                sec * std::f32::consts::TAU / 60.0,
                radius * 0.88,
                2.0,
                Color32::from_rgb(255, 123, 114),
            );

            painter.circle_filled(center, 7.0, Color32::from_rgb(255, 123, 114));
            painter.circle_stroke(center, 7.0, Stroke::new(2.0, Color32::WHITE));

            ui.add_space(8.0);
            ui.vertical_centered(|ui| {
                ui.label(
                    RichText::new(format!("{:02}:{:02}:{:02}", hour, minute, second))
                        .monospace()
                        .size(28.0),
                );
            });
        });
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

    fn draw_calendar_panel(ui: &mut egui::Ui, year: i32, month: i32, day: i32) {
        ui.group(|ui| {
            ui.label(RichText::new("Calendar").size(22.0).strong());
            ui.label(
                RichText::new(format!("{} {}", month_name(month), year))
                    .size(30.0)
                    .strong(),
            );
            ui.label(
                RichText::new(format!("Today: {:04}-{:02}-{:02}", year, month, day))
                    .color(Color32::from_rgb(159, 179, 191)),
            );
            ui.add_space(8.0);

            let headers = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
            egui::Grid::new("calendar_grid")
                .spacing(Vec2::new(6.0, 6.0))
                .show(ui, |ui| {
                    for h in headers {
                        ui.add_sized(
                            [48.0, 24.0],
                            egui::Label::new(
                                RichText::new(h)
                                    .strong()
                                    .color(Color32::from_rgb(143, 211, 255)),
                            )
                            .selectable(false),
                        );
                    }
                    ui.end_row();

                    let offset = first_day_of_month(year, month);
                    let total_days = days_in_month(year, month);
                    for cell in 0..42 {
                        let day_num = cell - offset + 1;
                        let in_month = day_num >= 1 && day_num <= total_days;
                        let is_today = in_month && day_num == day;
                        let text = if in_month {
                            day_num.to_string()
                        } else {
                            String::new()
                        };

                        let (bg, fg, stroke) = if is_today {
                            (
                                Color32::from_rgb(45, 106, 143),
                                Color32::WHITE,
                                Stroke::new(1.0, Color32::from_rgb(143, 211, 255)),
                            )
                        } else if in_month {
                            (
                                Color32::from_rgb(17, 24, 29),
                                Color32::from_rgb(215, 227, 234),
                                Stroke::new(1.0, Color32::from_rgb(42, 58, 70)),
                            )
                        } else {
                            (
                                Color32::TRANSPARENT,
                                Color32::from_rgb(85, 100, 110),
                                Stroke::new(1.0, Color32::TRANSPARENT),
                            )
                        };

                        let (rect, _) = ui.allocate_exact_size(Vec2::new(48.0, 34.0), Sense::hover());
                        ui.painter().rect(rect, 8.0, bg, stroke, egui::StrokeKind::Inside);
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

    fn month_name(month: i32) -> &'static str {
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

    fn days_in_month(year: i32, month: i32) -> i32 {
        let (next_year, next_month) = if month == 12 {
            (year + 1, 1)
        } else {
            (year, month + 1)
        };
        let first_next =
            chrono::NaiveDate::from_ymd_opt(next_year, next_month as u32, 1).unwrap();
        let last_this = first_next - chrono::Duration::days(1);
        last_this.day() as i32
    }

    fn first_day_of_month(year: i32, month: i32) -> i32 {
        // chrono weekday: Mon=0..Sun=6, we want Sun=0..Sat=6
        let d = chrono::NaiveDate::from_ymd_opt(year, month as u32, 1).unwrap();
        let mon0 = d.weekday().num_days_from_monday() as i32; // Mon=0
        (mon0 + 1) % 7
    }
}

#[cfg(not(any(feature = "qt", feature = "fallback")))]
fn main() {
    eprintln!("No GUI backend enabled.");
    eprintln!("Use one of:");
    eprintln!("  cargo run                                      # Qt/CXX-Qt GUI (default, requires Qt)");
    eprintln!("  cargo run --no-default-features --features fallback  # egui fallback (no Qt)");
}

#[cfg(feature = "qt")]
fn main() {
    run_qt_gui();
}

#[cfg(all(feature = "fallback", not(feature = "qt")))]
fn main() {
    if let Err(e) = fallback::run() {
        eprintln!("Failed to start fallback GUI: {e}");
        eprintln!("You can try the default Qt backend instead (requires Qt installed):");
        eprintln!("  cargo run");
    }
}
