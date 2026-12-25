use std::sync::Arc;
use std::time::Instant;

use eframe::egui::{self, Align2, Color32, CornerRadius, FontId, Pos2, Rect, RichText, Vec2};

use crate::charset::{self, ACCENT, ICON, PILL_LEVEL, PILL_RANK, PILL_TEAM, PILL_TEAM_OFF};
use crate::config::{self, Settings};
use crate::hub::{ConnState, Detail, Event, Hub};
use crate::i18n::{t, tf, Lang};
use crate::icons;
use crate::layout::{self, ChatMessage, Kind, Source};
use crate::update::{self, Updater};

const TWITCH: Color32 = Color32::from_rgb(169, 112, 255);
const TIKTOK: Color32 = Color32::from_rgb(254, 44, 85);
const SYSTEM: Color32 = Color32::from_rgb(150, 150, 160);
const BG: Color32 = Color32::from_rgb(16, 16, 20);
const TEXT: Color32 = Color32::from_rgb(236, 236, 240);
const BAR: Color32 = Color32::from_rgb(88, 54, 160);
const HINT: Color32 = Color32::from_gray(135);
const GOLD: Color32 = Color32::from_rgb(255, 199, 77);
const UPDATE_INTERVAL: f64 = 1800.0;

type Repaint = Arc<dyn Fn() + Send + Sync>;

#[derive(Clone, Copy, PartialEq, Eq)]
enum Tab {
    Chat,
    Events,
    Settings,
}

pub fn run() -> eframe::Result {
    let mut viewport =
        egui::ViewportBuilder::default().with_title("Nyrex Arm Chat").with_inner_size([560.0, 640.0]).with_min_inner_size([480.0, 480.0]);
    if let Ok(icon) = eframe::icon_data::from_png_bytes(include_bytes!("../assets/icon-256.png")) {
        viewport = viewport.with_icon(Arc::new(icon));
    }
    let options = eframe::NativeOptions { viewport, ..Default::default() };
    eframe::run_native(
        "Nyrex Arm Chat",
        options,
        Box::new(|cc| {
            let ctx = cc.egui_ctx.clone();
            let repaint: Repaint = Arc::new(move || ctx.request_repaint());
            Ok(Box::new(ArmChatApp::new(repaint)))
        }),
    )
}

struct ArmChatApp {
    hub: Hub,
    edit: Settings,
    started: Instant,
    updater: Updater,
    repaint: Repaint,
    last_check: Instant,
    bar_hidden: bool,
    install_started: bool,
    tab: Tab,
    icon_tex: Option<egui::TextureHandle>,
    test_count: u32,
}

impl ArmChatApp {
    fn new(repaint: Repaint) -> Self {
        let settings = config::load();
        let mut hub = Hub::new(settings.clone(), repaint.clone());
        if settings.auto_connect {
            hub.connect();
        }
        let updater = Updater::new();
        updater.check(true, repaint.clone());
        Self {
            hub,
            edit: settings,
            started: Instant::now(),
            updater,
            repaint,
            last_check: Instant::now(),
            bar_hidden: false,
            install_started: false,
            tab: Tab::Chat,
            icon_tex: None,
            test_count: 0,
        }
    }

    fn push_settings(&mut self) {
        let changed = {
            let mut st = self.hub.state.lock().unwrap();
            if st.settings != self.edit {
                st.settings = self.edit.clone();
                true
            } else {
                false
            }
        };
        if changed {
            config::save(&self.edit);
            self.hub.settings_changed();
        }
    }

    fn start_install(&mut self, release: update::Release) {
        self.install_started = true;
        self.bar_hidden = false;
        let settings = self.edit.clone();
        self.updater.install(release, Box::new(move || config::save(&settings)), self.repaint.clone());
    }

    fn update_bar(&mut self, ui: &mut egui::Ui) {
        let lang = self.edit.lang;
        let state = self.updater.get();
        let (text, button, progress, page) = match &state {
            update::State::Available(r) if !self.bar_hidden => {
                (tf(lang, "bar_available", &[("v", r.version.clone())]), Some(t(lang, "bar_update")), None, r.page.clone())
            }
            update::State::Downloading { release, done, total } => {
                let f = if *total > 0 { *done as f32 / *total as f32 } else { 0.0 };
                let p = format!("{:.0}", f * 100.0);
                (tf(lang, "bar_downloading", &[("v", release.version.clone()), ("p", p)]), None, Some(f), release.page.clone())
            }
            update::State::Installing(r) => (tf(lang, "bar_installing", &[("v", r.version.clone())]), None, None, String::new()),
            update::State::Failed(e) if self.install_started && !self.bar_hidden => {
                (tf(lang, "bar_failed", &[("e", fail_text(lang, e))]), Some(t(lang, "bar_retry")), None, String::new())
            }
            _ => return,
        };
        let mut clicked_main = false;
        let mut clicked_close = false;
        egui::Panel::top("update_bar").exact_size(34.0).frame(egui::Frame::new().fill(BAR)).show(ui, |ui| {
            let rect = ui.max_rect();
            let p = ui.painter().clone();
            let font = FontId::proportional(13.0);
            let bfont = FontId::proportional(12.5);
            let text_w = p.layout_no_wrap(text.clone(), font.clone(), Color32::WHITE).size().x;
            let b1 = button.clone().map(|b| {
                let w = p.layout_no_wrap(b.clone(), bfont.clone(), BAR).size().x + 24.0;
                (b, w)
            });
            let notes = t(lang, "bar_notes");
            let b2w = p.layout_no_wrap(notes.clone(), bfont.clone(), Color32::WHITE).size().x + 24.0;
            let total = text_w + 14.0 + b1.as_ref().map(|b| b.1 + 8.0).unwrap_or(0.0) + if page.is_empty() { 0.0 } else { b2w };
            let mut x = (rect.center().x - total / 2.0).max(rect.left() + 10.0);
            p.text(egui::pos2(x, rect.center().y), Align2::LEFT_CENTER, &text, font, Color32::WHITE);
            x += text_w + 14.0;
            if let Some((label, w)) = b1 {
                let br = Rect::from_min_size(egui::pos2(x, rect.center().y - 11.0), Vec2::new(w, 22.0));
                let r = ui.interact(br, ui.scope_id().with("bar_main"), egui::Sense::click());
                p.rect_filled(br, CornerRadius::same(2), if r.hovered() { Color32::from_rgb(235, 228, 255) } else { Color32::WHITE });
                p.text(br.center(), Align2::CENTER_CENTER, label, bfont.clone(), BAR);
                clicked_main = r.clicked();
                x += w + 8.0;
            }
            if !page.is_empty() {
                let br = Rect::from_min_size(egui::pos2(x, rect.center().y - 11.0), Vec2::new(b2w, 22.0));
                let r = ui.interact(br, ui.scope_id().with("bar_notes"), egui::Sense::click());
                let stroke = if r.hovered() { Color32::WHITE } else { Color32::from_white_alpha(150) };
                p.rect_stroke(br, CornerRadius::same(2), egui::Stroke::new(1.0, stroke), egui::StrokeKind::Inside);
                p.text(br.center(), Align2::CENTER_CENTER, notes, bfont, Color32::WHITE);
                if r.clicked() {
                    ui.ctx().open_url(egui::OpenUrl::new_tab(&page));
                }
            }
            if button.is_some() {
                let xr = Rect::from_center_size(rect.right_center() - Vec2::new(18.0, 0.0), Vec2::splat(22.0));
                let xresp = ui.interact(xr, ui.scope_id().with("bar_close"), egui::Sense::click());
                if xresp.hovered() {
                    p.rect_filled(xr, CornerRadius::same(2), Color32::from_white_alpha(30));
                }
                for (a, b) in [(Vec2::new(-5.0, -5.0), Vec2::new(5.0, 5.0)), (Vec2::new(-5.0, 5.0), Vec2::new(5.0, -5.0))] {
                    p.line_segment([xr.center() + a, xr.center() + b], egui::Stroke::new(1.5, Color32::WHITE));
                }
                clicked_close = xresp.on_hover_text(t(lang, "bar_later")).clicked();
            }
            if let Some(f) = progress {
                let pr = Rect::from_min_size(egui::pos2(rect.left(), rect.bottom() - 2.0), Vec2::new(rect.width() * f, 2.0));
                p.rect_filled(pr, CornerRadius::ZERO, Color32::WHITE);
            }
        });
        if clicked_close {
            self.bar_hidden = true;
        }
        if clicked_main {
            match state {
                update::State::Available(r) => self.start_install(r),
                update::State::Failed(_) => {
                    self.install_started = false;
                    self.updater.check(false, self.repaint.clone());
                }
                _ => {}
            }
        }
    }
}

fn fail_text(lang: Lang, f: &update::Fail) -> String {
    match f {
        update::Fail::Offline => t(lang, "offline"),
        update::Fail::Other(e) => e.clone(),
    }
}

fn detail_text(lang: Lang, d: &Detail) -> Option<String> {
    Some(match d {
        Detail::None => return None,
        Detail::Joined(s) => s.clone(),
        Detail::Timeout => t(lang, "d_timeout"),
        Detail::ConnectFailed(e) | Detail::Io(e) => tf(lang, "d_connect_failed", &[("e", e.clone())]),
        Detail::ServerClosed => t(lang, "d_server_closed"),
        Detail::NoData => t(lang, "d_no_data"),
        Detail::Notice(n) => n.clone(),
        Detail::UnknownFormat => t(lang, "d_unknown_format"),
        Detail::Closed(c, r) if r.is_empty() => tf(lang, "d_closed", &[("c", c.to_string())]),
        Detail::Closed(c, r) => tf(lang, "d_closed_reason", &[("c", c.to_string()), ("r", r.clone())]),
        Detail::Ended => t(lang, "d_ended"),
        Detail::NeedKey => t(lang, "d_need_key"),
        Detail::BadKey(c) => tf(lang, "d_bad_key", &[("c", c.to_string())]),
        Detail::NotLive => t(lang, "d_not_live"),
        Detail::Refused(c, r) if r.is_empty() => tf(lang, "d_refused", &[("c", c.to_string())]),
        Detail::Refused(c, r) => tf(lang, "d_refused_reason", &[("c", c.to_string()), ("r", r.clone())]),
    })
}

fn status_line(ui: &mut egui::Ui, lang: Lang, st: &(ConnState, Detail)) {
    let detail = detail_text(lang, &st.1);
    let (color, label) = match st.0 {
        ConnState::Off => (Color32::from_gray(110), t(lang, "st_off")),
        ConnState::Connecting => (Color32::from_rgb(230, 180, 60), t(lang, "st_connecting")),
        ConnState::Connected => (Color32::from_rgb(80, 200, 120), detail.unwrap_or_else(|| t(lang, "st_connected"))),
        ConnState::Error => (Color32::from_rgb(230, 80, 80), detail.unwrap_or_else(|| t(lang, "st_error"))),
    };
    let (rect, _) = ui.allocate_exact_size(Vec2::splat(10.0), egui::Sense::hover());
    ui.painter().circle_filled(rect.center(), 4.5, color);
    ui.label(RichText::new(label).color(Color32::from_gray(190)));
}

fn row_color(marker: u8) -> Color32 {
    if layout::marker_event(marker) {
        return GOLD;
    }
    match layout::marker_source(marker) {
        layout::MARK_TWITCH => TWITCH,
        layout::MARK_TIKTOK => TIKTOK,
        layout::MARK_SYSTEM => SYSTEM,
        _ => TEXT,
    }
}

fn heart(p: &egui::Painter, pos: Pos2, size: f32, color: Color32) {
    let c0 = pos + Vec2::new(0.0, -size * 0.2);
    p.circle_filled(c0 + Vec2::new(-size * 0.5, -size * 0.3), size * 0.55, color);
    p.circle_filled(c0 + Vec2::new(size * 0.5, -size * 0.3), size * 0.55, color);
    p.add(egui::Shape::convex_polygon(
        vec![c0 + Vec2::new(-size * 1.02, -size * 0.12), c0 + Vec2::new(size * 1.02, -size * 0.12), c0 + Vec2::new(0.0, size * 1.2)],
        color,
        egui::Stroke::NONE,
    ));
}

fn rgb(hex: u32) -> Color32 {
    Color32::from_rgb((hex >> 16) as u8, (hex >> 8) as u8, hex as u8)
}

fn pill_colors(kind: u8, number: u32) -> (Color32, Color32) {
    let (bg, icon) = match kind {
        PILL_RANK => (0x782434, 0xF0657F),
        PILL_TEAM_OFF => (0x828282, 0xC9C9C9),
        k if k == PILL_TEAM[0] => (0xA3612C, 0xFFCB96),
        k if k == PILL_TEAM[1] => (0xB8662A, 0xFFC285),
        k if k == PILL_TEAM[2] => (0xCC6A1F, 0xFFB570),
        _ if number >= 40 => (0x9B3240, 0xF58A9A),
        _ if number >= 30 => (0x9A6228, 0xF5C07A),
        _ if number >= 20 => (0x63489E, 0xB9A0F5),
        _ if number >= 10 => (0x2F7A64, 0x7FE0C0),
        _ => (0x45629B, 0x91A8F2),
    };
    (rgb(bg), rgb(icon))
}

fn is_pill(code: u8) -> bool {
    code == PILL_LEVEL || code == PILL_RANK || code == PILL_TEAM_OFF || PILL_TEAM.contains(&code)
}

fn icon_texture(ctx: &egui::Context) -> Option<egui::TextureHandle> {
    let data = eframe::icon_data::from_png_bytes(include_bytes!("../Unity/ArmChat/Textures/NyrexArmChat_Icons.png")).ok()?;
    let image = egui::ColorImage::from_rgba_unmultiplied([data.width as usize, data.height as usize], &data.rgba);
    Some(ctx.load_texture("icons", image, egui::TextureOptions::LINEAR))
}

fn preview(ui: &mut egui::Ui, grid: &layout::Grid, tex: Option<&egui::TextureHandle>) {
    let (rows, cols) = (grid.rows, grid.cols);
    let full = ui.available_width();
    let cell_h = ((full - 24.0) / cols as f32 * 2.5).min(22.0);
    let cell_w = cell_h / 2.5;
    let width = cell_w * cols as f32 + 24.0;
    let height = cell_h * rows as f32 + 20.0;
    let (outer, _) = ui.allocate_exact_size(Vec2::new(full, height), egui::Sense::hover());
    let rect = Rect::from_center_size(outer.center(), Vec2::new(width, height));
    let p = ui.painter_at(rect);
    p.rect_filled(rect, CornerRadius::same(8), BG);
    let font = FontId::monospace(cell_w * 1.4);
    let origin = rect.min + Vec2::new(12.0, 10.0);
    for r in 0..rows {
        let marker = grid[r * cols];
        let accent = row_color(marker);
        let y = origin.y + r as f32 * cell_h;
        if marker != 0 {
            let next_cont = r + 1 < rows && layout::marker_cont(grid[(r + 1) * cols]);
            let top = if layout::marker_cont(marker) { 0.0 } else { 0.15 };
            let bottom = if next_cont { 1.0 } else { 0.85 };
            let bar = Rect::from_min_max(
                Pos2::new(origin.x + cell_w * 0.2, y + cell_h * top),
                Pos2::new(origin.x + cell_w * 0.5, y + cell_h * bottom),
            );
            p.rect_filled(bar, CornerRadius::ZERO, accent);
        }
        let mut c = 1;
        while c < cols {
            let code = grid[r * cols + c];
            c += 1;
            if is_pill(code) {
                let start = c - 1;
                let mut text = String::new();
                while c < cols && (4..ICON).contains(&grid[r * cols + c]) && text.chars().count() < layout::PILL_TEXT_MAX {
                    text.push(charset::decode_glyph(grid[r * cols + c]));
                    c += 1;
                }
                let number: u32 = if code == PILL_LEVEL { text.parse().unwrap_or(0) } else { 0 };
                let (bg, icon_c) = pill_colors(code, number);
                let unit = cell_w * 2.0;
                let ts = 0.66;
                let x0 = origin.x + start as f32 * cell_w + unit * 0.03;
                let pw = unit * (0.07 + 0.34 + 0.04 + 0.07) + text.chars().count() as f32 * cell_w * ts;
                let rect =
                    Rect::from_min_max(Pos2::new(x0, y + cell_h * 0.5 - unit * 0.31), Pos2::new(x0 + pw, y + cell_h * 0.5 + unit * 0.31));
                p.rect_filled(rect, CornerRadius::same((unit * 0.15) as u8), bg);
                let sc = Pos2::new(x0 + unit * (0.07 + 0.17), y + cell_h * 0.5);
                let s = unit * 0.15;
                if code == PILL_LEVEL {
                    p.add(egui::Shape::convex_polygon(
                        vec![sc + Vec2::new(0.0, -s), sc + Vec2::new(s * 0.95, s * 0.85), sc + Vec2::new(-s * 0.95, s * 0.85)],
                        icon_c,
                        egui::Stroke::NONE,
                    ));
                } else if code == PILL_RANK {
                    p.circle_filled(sc + Vec2::new(0.0, s * 0.15), s * 0.85, icon_c);
                } else {
                    heart(&p, sc, s * 0.95, icon_c);
                }
                let small = FontId::proportional(cell_w * 2.0 * ts * 0.72);
                let tcolor = if code == PILL_RANK { rgb(0xFFDCE6) } else { Color32::WHITE };
                let tx = x0 + unit * (0.07 + 0.34 + 0.04);
                p.text(Pos2::new(tx, y + cell_h * 0.5), Align2::LEFT_CENTER, &text, small.clone(), tcolor);
                p.text(Pos2::new(tx + 0.6, y + cell_h * 0.5), Align2::LEFT_CENTER, &text, small, tcolor);
                continue;
            }
            if code == ICON && c < cols {
                let index = grid[r * cols + c] as f32;
                c += 1;
                if let Some(tex) = tex {
                    let side = cell_w * 2.0 * 0.92;
                    let center = Pos2::new(origin.x + (c as f32 - 1.0) * cell_w, y + cell_h * 0.5);
                    let n = 16.0;
                    let uv = Rect::from_min_size(Pos2::new((index % n) / n, (index / n).floor() / n), Vec2::splat(1.0 / n));
                    p.image(tex.id(), Rect::from_center_size(center, Vec2::splat(side)), uv, Color32::WHITE);
                }
                continue;
            }
            let (g, acc) = if code >= ACCENT { (code - ACCENT, true) } else { (code, false) };
            let ch = charset::decode_glyph(g);
            if ch == ' ' {
                continue;
            }
            let pos = Pos2::new(origin.x + (c as f32 - 0.5) * cell_w, y + cell_h * 0.5);
            let color = if acc { accent } else { TEXT };
            if ch == '♥' {
                heart(&p, pos, cell_w * 0.32, color);
            } else {
                p.text(pos, Align2::CENTER_CENTER, ch, font.clone(), color);
            }
        }
    }
}

fn event_toggle(ui: &mut egui::Ui, value: &mut bool, title: String, hint: String) {
    ui.checkbox(value, RichText::new(title.clone()).color(Color32::from_gray(225)));
    ui.indent(title, |ui| {
        ui.label(RichText::new(hint).color(HINT));
    });
    ui.add_space(2.0);
}

fn section(ui: &mut egui::Ui, title: String) {
    ui.add_space(6.0);
    ui.label(RichText::new(title).strong());
    ui.separator();
}

fn setting(ui: &mut egui::Ui, title: String, hint: String, add: impl FnOnce(&mut egui::Ui)) {
    ui.label(RichText::new(title).color(Color32::from_gray(225)));
    add(ui);
    ui.label(RichText::new(hint).color(HINT));
    ui.add_space(4.0);
}

impl eframe::App for ArmChatApp {
    fn ui(&mut self, ui: &mut egui::Ui, _frame: &mut eframe::Frame) {
        if self.last_check.elapsed().as_secs_f64() >= UPDATE_INTERVAL {
            self.last_check = Instant::now();
            self.updater.check(true, self.repaint.clone());
        }
        self.update_bar(ui);
        let lang = self.edit.lang;

        egui::CentralPanel::default().show(ui, |ui| {
            egui::ScrollArea::vertical().auto_shrink([false, false]).show(ui, |ui| {
                ui.spacing_mut().item_spacing = Vec2::new(8.0, 8.0);
                ui.heading("Nyrex Arm Chat");
                ui.add_space(4.0);

                let (twitch_st, tiktok_st, grid, osc_error, last_sent) = {
                    let st = self.hub.state.lock().unwrap();
                    (st.twitch.clone(), st.tiktok.clone(), st.grid.clone(), st.osc_error.clone(), st.last_sent)
                };
                let connected = self.hub.connected();

                ui.horizontal(|ui| {
                    for (tab, key) in [(Tab::Chat, "tab_chat"), (Tab::Events, "tab_events"), (Tab::Settings, "tab_settings")] {
                        ui.selectable_value(&mut self.tab, tab, RichText::new(t(lang, key)).size(15.0));
                    }
                });
                ui.separator();

                if self.tab == Tab::Chat {
                    egui::Grid::new("sources").num_columns(3).spacing([10.0, 8.0]).show(ui, |ui| {
                        ui.checkbox(&mut self.edit.use_twitch, RichText::new("Twitch").color(TWITCH));
                        ui.add_enabled_ui(!connected, |ui| {
                            ui.add_sized(
                                [180.0, 22.0],
                                egui::TextEdit::singleline(&mut self.edit.twitch_channel).hint_text(t(lang, "channel_hint")),
                            );
                        });
                        ui.horizontal(|ui| status_line(ui, lang, &twitch_st));
                        ui.end_row();

                        ui.checkbox(&mut self.edit.use_tiktok, RichText::new("TikTok").color(TIKTOK));
                        ui.add_enabled_ui(!connected, |ui| {
                            ui.add_sized(
                                [180.0, 22.0],
                                egui::TextEdit::singleline(&mut self.edit.tiktok_user).hint_text(t(lang, "user_hint")),
                            );
                        });
                        ui.horizontal(|ui| status_line(ui, lang, &tiktok_st));
                        ui.end_row();

                        ui.label(t(lang, "tiktok_key"));
                        ui.add_enabled_ui(!connected, |ui| {
                            ui.add_sized(
                                [180.0, 22.0],
                                egui::TextEdit::singleline(&mut self.edit.euler_key).password(true).hint_text(t(lang, "required")),
                            );
                        });
                        ui.hyperlink_to(RichText::new(t(lang, "key_note")).color(Color32::from_gray(170)), "https://www.eulerstream.com");
                        ui.end_row();
                    });

                    ui.horizontal(|ui| {
                        if connected {
                            if ui.button(t(lang, "disconnect")).clicked() {
                                self.hub.disconnect();
                            }
                        } else if ui.button(t(lang, "connect")).clicked() {
                            self.push_settings();
                            self.hub.connect();
                            self.hub.set_visible(true);
                        }
                        if ui.button(t(lang, "test")).on_hover_text(t(lang, "test_tip")).clicked() {
                            let n = self.started.elapsed().as_secs().to_string();
                            self.test_count += 1;
                            let m = if self.test_count % 2 == 0 {
                                let mut m = ChatMessage::chat(
                                    Source::TikTok,
                                    None,
                                    "test".into(),
                                    "Test".into(),
                                    tf(lang, "test_text", &[("n", n)]),
                                );
                                m.level = 12;
                                m.rank = 1;
                                m.team = Some(layout::Team { name: "Team".into(), level: 2, active: true });
                                m
                            } else {
                                let mut m = ChatMessage::chat(
                                    Source::System,
                                    None,
                                    "test".into(),
                                    "Test".into(),
                                    tf(lang, "test_text", &[("n", n)]),
                                );
                                m.badges = vec![icons::BROADCASTER];
                                m
                            };
                            let _ = self.hub.sender().send(Event::Message(m));
                        }
                        if ui.button(t(lang, "clear")).on_hover_text(t(lang, "clear_tip")).clicked() {
                            self.hub.clear();
                        }
                        if ui.button(t(lang, "resend")).on_hover_text(t(lang, "resend_tip")).clicked() {
                            self.hub.resend();
                        }
                        let visible = self.hub.state.lock().unwrap().visible;
                        let (label, tip) = if visible { ("hide_arm", "hide_arm_tip") } else { ("show_arm", "show_arm_tip") };
                        if ui.button(t(lang, label)).on_hover_text(t(lang, tip)).clicked() {
                            self.hub.set_visible(!visible);
                        }
                    });

                    if self.icon_tex.is_none() {
                        self.icon_tex = icon_texture(ui.ctx());
                    }
                    preview(ui, &grid, self.icon_tex.as_ref());

                    let mut line = tf(lang, "osc_to", &[("a", format!("{}:{}", self.edit.osc_host, self.edit.osc_port))]);
                    let mut color = Color32::from_gray(150);
                    if let Some(e) = &osc_error {
                        line = format!("{line} · {}", tf(lang, "osc_error", &[("e", e.clone())]));
                        color = Color32::from_rgb(230, 80, 80);
                    } else if let Some(at) = last_sent {
                        line = format!("{line} · {}", tf(lang, "osc_sent", &[("n", at.elapsed().as_secs().to_string())]));
                    }
                    ui.label(RichText::new(line).color(color));
                }

                if self.tab == Tab::Events {
                    ui.label(RichText::new(t(lang, "events_intro")).color(HINT));
                    section(ui, "Twitch".into());
                    event_toggle(ui, &mut self.edit.ev_subs, t(lang, "evs_subs"), t(lang, "evs_subs_hint"));
                    event_toggle(ui, &mut self.edit.ev_gifted, t(lang, "evs_gifted"), t(lang, "evs_gifted_hint"));
                    event_toggle(ui, &mut self.edit.ev_bits, t(lang, "evs_bits"), t(lang, "evs_bits_hint"));
                    event_toggle(ui, &mut self.edit.ev_raids, t(lang, "evs_raids"), t(lang, "evs_raids_hint"));
                    ui.label(RichText::new(t(lang, "evs_twitch_follow_note")).color(HINT));
                    section(ui, "TikTok".into());
                    event_toggle(ui, &mut self.edit.ev_gifts, t(lang, "evs_gifts"), t(lang, "evs_gifts_hint"));
                    event_toggle(ui, &mut self.edit.ev_follows, t(lang, "evs_follows"), t(lang, "evs_follows_hint"));
                    event_toggle(ui, &mut self.edit.ev_shares, t(lang, "evs_shares"), t(lang, "evs_shares_hint"));
                    ui.add_space(8.0);
                    if ui.button(t(lang, "test_event")).on_hover_text(t(lang, "test_event_tip")).clicked() {
                        let mut m = ChatMessage::chat(Source::Twitch, None, "test".into(), "Test".into(), String::new());
                        m.kind = Kind::Sub { months: 3, tier: "1000".into() };
                        let _ = self.hub.sender().send(Event::Message(m));
                        self.tab = Tab::Chat;
                    }
                }

                if self.tab == Tab::Settings {
                    section(ui, t(lang, "sec_display"));
                    let cols = layout::cols_for(self.edit.rows) - 1;
                    setting(
                        ui,
                        t(lang, "rows"),
                        tf(lang, "rows_hint", &[("n", self.edit.rows.to_string()), ("c", cols.to_string())]),
                        |ui| {
                            ui.add(egui::Slider::new(&mut self.edit.rows, layout::ROWS_MIN..=layout::ROWS_MAX));
                        },
                    );
                    setting(ui, t(lang, "max_rows"), tf(lang, "max_rows_hint", &[("n", self.edit.rows.to_string())]), |ui| {
                        ui.add(egui::Slider::new(&mut self.edit.max_rows, 1..=layout::ROWS_MAX));
                    });
                    setting(ui, t(lang, "icons"), t(lang, "icons_hint"), |ui| {
                        ui.checkbox(&mut self.edit.show_icons, t(lang, "show"));
                    });
                    setting(ui, t(lang, "emojis"), t(lang, "emojis_hint"), |ui| {
                        ui.checkbox(&mut self.edit.show_emojis, t(lang, "show"));
                    });
                    setting(ui, t(lang, "commands"), t(lang, "commands_hint"), |ui| {
                        ui.checkbox(&mut self.edit.hide_commands, t(lang, "hide"));
                    });
                    setting(ui, t(lang, "ignore"), t(lang, "ignore_hint"), |ui| {
                        ui.add(egui::TextEdit::multiline(&mut self.edit.ignore).desired_rows(2).desired_width(f32::INFINITY));
                    });

                    section(ui, t(lang, "sec_vrchat"));
                    setting(ui, t(lang, "address"), t(lang, "address_hint"), |ui| {
                        ui.horizontal(|ui| {
                            ui.add(egui::TextEdit::singleline(&mut self.edit.osc_host).desired_width(120.0));
                            ui.add(egui::DragValue::new(&mut self.edit.osc_port).range(1..=65535));
                        });
                    });

                    section(ui, t(lang, "sec_program"));
                    setting(ui, t(lang, "language"), t(lang, "language_hint"), |ui| {
                        egui::ComboBox::from_id_salt("lang").selected_text(self.edit.lang.name()).show_ui(ui, |ui| {
                            for l in Lang::ALL {
                                ui.selectable_value(&mut self.edit.lang, l, l.name());
                            }
                        });
                    });
                    setting(ui, t(lang, "auto_connect"), t(lang, "auto_connect_hint"), |ui| {
                        ui.checkbox(&mut self.edit.auto_connect, t(lang, "on"));
                    });

                    section(ui, t(lang, "updates"));
                    ui.label(tf(lang, "version", &[("v", update::VERSION.to_string())]));
                    ui.horizontal(|ui| {
                        let state = self.updater.get();
                        let busy =
                            matches!(state, update::State::Checking | update::State::Downloading { .. } | update::State::Installing(_));
                        if ui.add_enabled(!busy, egui::Button::new(t(lang, "check_updates"))).clicked() {
                            self.bar_hidden = false;
                            self.install_started = false;
                            self.updater.check(false, self.repaint.clone());
                        }
                        let note = match state {
                            update::State::Checking => Some((t(lang, "checking"), HINT)),
                            update::State::UpToDate => Some((t(lang, "up_to_date"), HINT)),
                            update::State::Available(r) => Some((tf(lang, "bar_available", &[("v", r.version)]), TWITCH)),
                            update::State::Failed(e) if !self.install_started => {
                                Some((tf(lang, "check_failed", &[("e", fail_text(lang, &e))]), Color32::from_rgb(230, 80, 80)))
                            }
                            _ => None,
                        };
                        if let Some((text, c)) = note {
                            ui.label(RichText::new(text).color(c));
                        }
                    });
                }
            });
        });

        self.push_settings();
        ui.ctx().request_repaint_after(std::time::Duration::from_secs(1));
    }

    fn on_exit(&mut self, _gl: Option<&eframe::glow::Context>) {
        config::save(&self.edit);
    }
}
