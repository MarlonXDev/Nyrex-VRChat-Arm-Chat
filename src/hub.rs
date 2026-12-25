use std::collections::VecDeque;
use std::net::UdpSocket;
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};

use rosc::{OscMessage, OscPacket, OscType};
use tokio::runtime::Runtime;
use tokio::sync::mpsc::{unbounded_channel, UnboundedReceiver, UnboundedSender};
use tokio::sync::Notify;
use tokio::task::JoinHandle;

use crate::charset;
use crate::config::Settings;
use crate::layout::{self, ChatMessage, Grid, Kind, Source};
use crate::pack::{self, Packed, BYTES};

pub const PER_PARAM: usize = 3;
pub const PARAMS: usize = BYTES / PER_PARAM;
pub const MAX_MESSAGES: usize = 40;
pub const FULL_REFRESH: Duration = Duration::from_secs(20);
pub const SETTLE: Duration = Duration::from_millis(80);
pub const MAX_BATCH: Duration = Duration::from_millis(300);
pub const MIN_GAP: Duration = Duration::from_millis(250);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ConnState {
    Off,
    Connecting,
    Connected,
    Error,
}

#[derive(Clone, Debug, PartialEq)]
pub enum Detail {
    None,
    Joined(String),
    Timeout,
    ConnectFailed(String),
    ServerClosed,
    NoData,
    Notice(String),
    UnknownFormat,
    Closed(u16, String),
    Ended,
    NeedKey,
    BadKey(u16),
    Refused(u16, String),
    NotLive,
    Io(String),
}

#[derive(Debug)]
pub enum Event {
    Message(ChatMessage),
    Delete(Source, String),
    ClearUser(Source, String),
    ClearSource(Source),
    Status(Source, ConnState, Detail),
}

pub struct State {
    pub settings: Settings,
    pub messages: VecDeque<ChatMessage>,
    pub twitch: (ConnState, Detail),
    pub tiktok: (ConnState, Detail),
    pub grid: Grid,
    pub osc_error: Option<String>,
    pub last_sent: Option<Instant>,
    pub resend: bool,
    pub visible: bool,
    pub visible_dirty: bool,
}

impl State {
    fn rebuild(&mut self) {
        let opts = layout::Opts {
            rows: self.settings.rows,
            max_rows: self.settings.max_rows,
            lang: self.settings.lang,
            icons: self.settings.show_icons,
            emojis: self.settings.show_emojis,
        };
        self.grid = layout::build_grid(self.messages.iter(), &opts);
    }

    pub fn apply(&mut self, ev: Event) -> bool {
        match ev {
            Event::Message(m) => {
                let s = &self.settings;
                if (m.source == Source::Twitch && !s.use_twitch) || (m.source == Source::TikTok && !s.use_tiktok) {
                    return false;
                }
                let allowed = match &m.kind {
                    Kind::Chat => {
                        !(s.hide_commands && m.text.trim_start().starts_with('!')) && !charset::encode(&m.text, s.show_emojis).is_empty()
                    }
                    Kind::Sub { .. } => s.ev_subs,
                    Kind::SubGift { .. } | Kind::MassGift { .. } => s.ev_gifted,
                    Kind::Bits(_) => s.ev_bits,
                    Kind::Raid(_) => s.ev_raids,
                    Kind::Gift { .. } => s.ev_gifts,
                    Kind::Follow => s.ev_follows,
                    Kind::Share => s.ev_shares,
                };
                if !allowed || s.ignored(&m.login, &m.name) {
                    return false;
                }
                self.messages.push_back(m);
                while self.messages.len() > MAX_MESSAGES {
                    self.messages.pop_front();
                }
            }
            Event::Delete(src, id) => {
                self.messages.retain(|m| !(m.source == src && m.id.as_deref() == Some(id.as_str())));
            }
            Event::ClearUser(src, login) => {
                self.messages.retain(|m| !(m.source == src && m.login == login));
            }
            Event::ClearSource(src) => {
                self.messages.retain(|m| m.source != src);
            }
            Event::Status(src, st, text) => {
                match src {
                    Source::Twitch => self.twitch = (st, text),
                    Source::TikTok => self.tiktok = (st, text),
                    Source::System => {}
                }
                return true;
            }
        }
        let before = self.grid.clone();
        self.rebuild();
        before != self.grid
    }
}

pub struct Hub {
    pub state: Arc<Mutex<State>>,
    notify: Arc<Notify>,
    rt: Runtime,
    tx: UnboundedSender<Event>,
    conns: Vec<JoinHandle<()>>,
}

impl Hub {
    pub fn new(settings: Settings, repaint: Arc<dyn Fn() + Send + Sync>) -> Self {
        let rt = tokio::runtime::Builder::new_multi_thread().worker_threads(2).enable_all().build().expect("tokio");
        let state = Arc::new(Mutex::new(State {
            settings,
            messages: VecDeque::new(),
            twitch: (ConnState::Off, Detail::None),
            tiktok: (ConnState::Off, Detail::None),
            grid: Grid::new(layout::ROWS),
            osc_error: None,
            last_sent: None,
            resend: true,
            visible: true,
            visible_dirty: true,
        }));
        let notify = Arc::new(Notify::new());
        let (tx, rx) = unbounded_channel();
        rt.spawn(events(rx, state.clone(), notify.clone(), repaint.clone()));
        {
            let state = state.clone();
            let notify = notify.clone();
            std::thread::Builder::new().name("osc".into()).spawn(move || writer(state, notify, repaint)).expect("osc thread");
        }
        Self { state, notify, rt, tx, conns: Vec::new() }
    }

    pub fn sender(&self) -> UnboundedSender<Event> {
        self.tx.clone()
    }

    pub fn connected(&self) -> bool {
        !self.conns.is_empty()
    }

    pub fn connect(&mut self) {
        self.disconnect();
        let s = self.state.lock().unwrap().settings.clone();
        if s.use_twitch && !s.twitch_channel.trim().is_empty() {
            self.conns.push(self.rt.spawn(crate::twitch::run(s.twitch_channel.clone(), self.tx.clone())));
        }
        if s.use_tiktok && !s.tiktok_user.trim().is_empty() {
            self.conns.push(self.rt.spawn(crate::tiktok::run(s.tiktok_user.clone(), s.euler_key.clone(), self.tx.clone())));
        }
    }

    pub fn disconnect(&mut self) {
        for h in self.conns.drain(..) {
            h.abort();
        }
        let mut st = self.state.lock().unwrap();
        st.twitch = (ConnState::Off, Detail::None);
        st.tiktok = (ConnState::Off, Detail::None);
    }

    pub fn clear(&self) {
        let mut st = self.state.lock().unwrap();
        st.messages.clear();
        st.rebuild();
        drop(st);
        self.notify.notify_one();
    }

    pub fn set_visible(&self, v: bool) {
        let mut st = self.state.lock().unwrap();
        st.visible = v;
        st.visible_dirty = true;
        drop(st);
        self.notify.notify_one();
    }

    pub fn resend(&self) {
        self.state.lock().unwrap().resend = true;
        self.notify.notify_one();
    }

    pub fn settings_changed(&self) {
        let mut st = self.state.lock().unwrap();
        st.rebuild();
        drop(st);
        self.notify.notify_one();
    }
}

async fn events(mut rx: UnboundedReceiver<Event>, state: Arc<Mutex<State>>, notify: Arc<Notify>, repaint: Arc<dyn Fn() + Send + Sync>) {
    while let Some(ev) = rx.recv().await {
        let changed = state.lock().unwrap().apply(ev);
        if changed {
            notify.notify_one();
        }
        repaint();
    }
}

pub fn packed(data: &Packed, j: usize) -> u32 {
    let c = &data[j * PER_PARAM..(j + 1) * PER_PARAM];
    c[0] as u32 | (c[1] as u32) << 8 | (c[2] as u32) << 16
}

pub fn param_packet(j: usize, value: u32) -> OscPacket {
    OscPacket::Message(OscMessage {
        addr: format!("/avatar/parameters/ArmChat_P{j}"),
        args: vec![OscType::Float(value as f32 / 16_777_216.0)],
    })
}

pub fn visible_packet(v: bool) -> OscPacket {
    OscPacket::Message(OscMessage { addr: "/avatar/parameters/ArmChat_On".into(), args: vec![OscType::Bool(v)] })
}

fn send(sock: &UdpSocket, target: &str, p: &OscPacket) -> Result<(), String> {
    let buf = rosc::encoder::encode(p).map_err(|e| e.to_string())?;
    sock.send_to(&buf, target).map_err(|e| e.to_string())?;
    Ok(())
}

pub fn changed_params(data: &Packed, sent: Option<&[u32; PARAMS]>) -> Vec<(usize, u32)> {
    (0..PARAMS).map(|j| (j, packed(data, j))).filter(|(j, v)| sent.map_or(true, |s| s[*j] != *v)).collect()
}

fn writer(state: Arc<Mutex<State>>, notify: Arc<Notify>, repaint: Arc<dyn Fn() + Send + Sync>) {
    let rt = tokio::runtime::Builder::new_current_thread().enable_time().build().expect("tokio");
    let sock = UdpSocket::bind("0.0.0.0:0").expect("udp");
    let mut sent: Option<[u32; PARAMS]> = None;
    let mut last_full = Instant::now();
    let mut last_send = Instant::now() - MIN_GAP;
    loop {
        let woke = rt.block_on(async { tokio::time::timeout(Duration::from_millis(1000), notify.notified()).await.is_ok() });
        if woke {
            let first = Instant::now();
            rt.block_on(async {
                while first.elapsed() < MAX_BATCH {
                    if tokio::time::timeout(SETTLE, notify.notified()).await.is_err() {
                        break;
                    }
                }
            });
            let since = last_send.elapsed();
            if since < MIN_GAP {
                std::thread::sleep(MIN_GAP - since);
            }
        }
        let (grid, addr, full, visible) = {
            let mut st = state.lock().unwrap();
            let full = st.resend || last_full.elapsed() >= FULL_REFRESH;
            st.resend = false;
            let v = (st.visible_dirty || full).then_some(st.visible);
            st.visible_dirty = false;
            (st.grid.clone(), format!("{}:{}", st.settings.osc_host, st.settings.osc_port), full, v)
        };
        if full {
            sent = None;
            last_full = Instant::now();
        }
        let mut result = Ok(());
        if let Some(v) = visible {
            result = send(&sock, &addr, &visible_packet(v));
        }
        let changes = changed_params(&pack::pack(&grid), sent.as_ref());
        if visible.is_some() || !changes.is_empty() {
            last_send = Instant::now();
        }
        for (n, (j, value)) in changes.iter().enumerate() {
            if result.is_err() {
                break;
            }
            result = send(&sock, &addr, &param_packet(*j, *value));
            if n % 20 == 19 {
                std::thread::sleep(Duration::from_millis(2));
            }
        }
        let mut st = state.lock().unwrap();
        match result {
            Ok(()) => {
                let s = sent.get_or_insert([u32::MAX; PARAMS]);
                for (j, value) in changes {
                    s[j] = value;
                }
                st.osc_error = None;
                if visible.is_some() || !s.is_empty() {
                    st.last_sent = Some(Instant::now());
                }
            }
            Err(e) => {
                st.osc_error = Some(e);
                sent = None;
            }
        }
        drop(st);
        repaint();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn st() -> State {
        State {
            settings: Settings::default(),
            messages: VecDeque::new(),
            twitch: (ConnState::Off, Detail::None),
            tiktok: (ConnState::Off, Detail::None),
            grid: Grid::new(layout::ROWS),
            osc_error: None,
            last_sent: None,
            resend: false,
            visible: true,
            visible_dirty: false,
        }
    }

    fn m(src: Source, id: &str, login: &str, text: &str) -> ChatMessage {
        ChatMessage::chat(src, Some(id.into()), login.into(), login.into(), text.into())
    }

    #[test]
    fn filters_and_moderation() {
        let mut s = st();
        assert!(s.apply(Event::Message(m(Source::Twitch, "1", "kev", "hallo"))));
        assert!(!s.apply(Event::Message(m(Source::Twitch, "2", "kev", "!song"))));
        assert!(!s.apply(Event::Message(m(Source::Twitch, "3", "nightbot", "Folgt mir"))));
        assert!(!s.apply(Event::Message(m(Source::TikTok, "4", "zoe", "👨‍💻"))));
        assert!(s.apply(Event::Message(m(Source::TikTok, "5", "zoe", "nice"))));
        assert!(s.apply(Event::Message(m(Source::TikTok, "7", "zoe", "🔥🔥"))));
        s.settings.show_emojis = false;
        assert!(!s.apply(Event::Message(m(Source::TikTok, "8", "zoe", "🔥🔥"))));
        s.settings.show_emojis = true;
        assert_eq!(s.messages.len(), 3);
        let mut ev = m(Source::Twitch, "6", "raider", "");
        ev.kind = Kind::Raid(12);
        assert!(s.apply(Event::Message(ev.clone())));
        s.settings.ev_raids = false;
        assert!(!s.apply(Event::Message(ev)));
        let mut share = m(Source::TikTok, "7", "zoe", "");
        share.kind = Kind::Share;
        assert!(!s.apply(Event::Message(share)));
        s.messages.retain(|x| x.kind == Kind::Chat);
        s.rebuild();
        assert!(s.apply(Event::Delete(Source::Twitch, "1".into())));
        assert_eq!(s.messages.len(), 2);
        assert!(s.apply(Event::ClearUser(Source::TikTok, "zoe".into())));
        assert!(s.messages.is_empty());
        assert_eq!(s.grid, Grid::new(layout::ROWS));
    }

    #[test]
    fn packed_params_on_wire() {
        let rx = UdpSocket::bind("127.0.0.1:0").unwrap();
        rx.set_read_timeout(Some(Duration::from_secs(2))).unwrap();
        let addr = rx.local_addr().unwrap().to_string();
        let tx = UdpSocket::bind("127.0.0.1:0").unwrap();
        let mut s = st();
        s.apply(Event::Message(m(Source::Twitch, "1", "Kev", "hi")));
        let data = pack::pack(&s.grid);
        let changes = changed_params(&data, None);
        assert_eq!(changes.len(), PARAMS);
        let (j, v) = changes[pack::head_bytes(layout::ROWS) / PER_PARAM];
        send(&tx, &addr, &param_packet(j, v)).unwrap();
        let mut buf = [0u8; 256];
        let n = rx.recv(&mut buf).unwrap();
        let (_, p) = rosc::decoder::decode_udp(&buf[..n]).unwrap();
        let OscPacket::Message(msg) = p else { panic!() };
        assert_eq!(msg.addr, format!("/avatar/parameters/ArmChat_P{j}"));
        let OscType::Float(f) = msg.args[0] else { panic!() };
        assert!((0.0..1.0).contains(&f));
        let k = f * 16_777_216.0;
        assert_eq!(k.fract(), 0.0);
        assert_eq!(k as u32, v);
        let mut decoded = [0u8; BYTES];
        for (j, v) in &changes {
            for b in 0..PER_PARAM {
                decoded[j * PER_PARAM + b] = ((v >> (8 * b)) & 0xff) as u8;
            }
        }
        assert_eq!(decoded, data);
        let grid = pack::unpack(&decoded);
        assert_eq!(grid, s.grid);
        let row_start = (layout::ROWS - 1) * layout::COLS;
        assert_eq!(grid[row_start], layout::MARK_TWITCH);
        assert_eq!(grid[row_start + 1], b'K' + charset::ACCENT);
        let mut sent = [0u32; PARAMS];
        for (j, v) in &changes {
            sent[*j] = *v;
        }
        assert!(changed_params(&data, Some(&sent)).is_empty());
    }

    #[test]
    fn every_packed_value_is_exact_in_f32() {
        for v in [0u32, 1, 255, 0x00fe_fefe, 0x00ff_ffff, 0x0080_0001] {
            let f = v as f32 / 16_777_216.0;
            assert_eq!((f * 16_777_216.0) as u32, v);
        }
    }
}
