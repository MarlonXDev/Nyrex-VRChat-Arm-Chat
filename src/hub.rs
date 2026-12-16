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
use crate::layout::{self, ChatMessage, Grid, Kind, Source, CELLS};

pub const CHUNK: usize = 16;
pub const CHUNKS: usize = CELLS / CHUNK;
pub const MAX_MESSAGES: usize = 40;
pub const FULL_REFRESH: Duration = Duration::from_secs(20);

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
        self.grid = layout::build_grid(self.messages.iter(), self.settings.max_rows, self.settings.lang);
    }

    pub fn apply(&mut self, ev: Event) -> bool {
        match ev {
            Event::Message(m) => {
                let s = &self.settings;
                if (m.source == Source::Twitch && !s.use_twitch) || (m.source == Source::TikTok && !s.use_tiktok) {
                    return false;
                }
                let allowed = match &m.kind {
                    Kind::Chat => !(s.hide_commands && m.text.trim_start().starts_with('!')) && !charset::encode(&m.text).is_empty(),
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
        let before = self.grid;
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
            grid: [0; CELLS],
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

pub fn chunk_packets(ptr: u8, chars: &[u8]) -> Vec<OscPacket> {
    let mut v = Vec::with_capacity(chars.len());
    for (k, c) in chars.iter().enumerate() {
        v.push(OscPacket::Message(OscMessage {
            addr: format!("/avatar/parameters/ArmChat_C{k}"),
            args: vec![OscType::Float(charset::code_to_float(*c))],
        }));
    }
    v.push(ptr_packet(ptr));
    v
}

pub fn visible_packet(v: bool) -> OscPacket {
    OscPacket::Message(OscMessage { addr: "/avatar/parameters/ArmChat_On".into(), args: vec![OscType::Bool(v)] })
}

pub fn ptr_packet(ptr: u8) -> OscPacket {
    OscPacket::Message(OscMessage { addr: "/avatar/parameters/ArmChat_Ptr".into(), args: vec![OscType::Int(ptr as i32)] })
}

fn send(sock: &UdpSocket, target: &str, p: &OscPacket) -> Result<(), String> {
    let buf = rosc::encoder::encode(p).map_err(|e| e.to_string())?;
    sock.send_to(&buf, target).map_err(|e| e.to_string())?;
    Ok(())
}

pub fn write_chunk(sock: &UdpSocket, target: &str, index: usize, grid: &Grid, step: Duration) -> Result<(), String> {
    send(sock, target, &ptr_packet(0))?;
    std::thread::sleep(step);
    let chars = &grid[index * CHUNK..(index + 1) * CHUNK];
    for p in chunk_packets((index + 1) as u8, chars) {
        send(sock, target, &p)?;
    }
    std::thread::sleep(step * 2);
    Ok(())
}

fn writer(state: Arc<Mutex<State>>, notify: Arc<Notify>, repaint: Arc<dyn Fn() + Send + Sync>) {
    let rt = tokio::runtime::Builder::new_current_thread().enable_time().build().expect("tokio");
    let sock = UdpSocket::bind("0.0.0.0:0").expect("udp");
    let mut sent: Option<Grid> = None;
    let mut last_full = Instant::now();
    loop {
        rt.block_on(async {
            let _ = tokio::time::timeout(Duration::from_millis(1000), notify.notified()).await;
        });
        loop {
            let (target_grid, addr, step, resend, visible) = {
                let mut st = state.lock().unwrap();
                let r = st.resend;
                st.resend = false;
                let full = r || last_full.elapsed() >= FULL_REFRESH;
                let v = (st.visible_dirty || full).then_some(st.visible);
                st.visible_dirty = false;
                (
                    st.grid,
                    format!("{}:{}", st.settings.osc_host, st.settings.osc_port),
                    Duration::from_millis(st.settings.step_ms.clamp(5, 200)),
                    full,
                    v,
                )
            };
            if let Some(v) = visible {
                let _ = send(&sock, &addr, &visible_packet(v));
            }
            if resend {
                sent = None;
                last_full = Instant::now();
            }
            let next = (0..CHUNKS).rev().find(|&i| match &sent {
                Some(s) => s[i * CHUNK..(i + 1) * CHUNK] != target_grid[i * CHUNK..(i + 1) * CHUNK],
                None => true,
            });
            let Some(i) = next else {
                break;
            };
            let res = write_chunk(&sock, &addr, i, &target_grid, step);
            let mut st = state.lock().unwrap();
            match res {
                Ok(()) => {
                    let s = sent.get_or_insert([255; CELLS]);
                    s[i * CHUNK..(i + 1) * CHUNK].copy_from_slice(&target_grid[i * CHUNK..(i + 1) * CHUNK]);
                    st.osc_error = None;
                    st.last_sent = Some(Instant::now());
                }
                Err(e) => {
                    st.osc_error = Some(e);
                    drop(st);
                    std::thread::sleep(Duration::from_secs(1));
                    break;
                }
            }
            drop(st);
            repaint();
        }
        let addr = {
            let st = state.lock().unwrap();
            format!("{}:{}", st.settings.osc_host, st.settings.osc_port)
        };
        let _ = send(&sock, &addr, &ptr_packet(0));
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
            grid: [0; CELLS],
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
        assert!(!s.apply(Event::Message(m(Source::TikTok, "4", "zoe", "🔥🔥"))));
        assert!(s.apply(Event::Message(m(Source::TikTok, "5", "zoe", "nice"))));
        assert_eq!(s.messages.len(), 2);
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
        assert_eq!(s.messages.len(), 1);
        assert!(s.apply(Event::ClearUser(Source::TikTok, "zoe".into())));
        assert!(s.messages.is_empty());
        assert_eq!(s.grid, [0; CELLS]);
    }

    #[test]
    fn osc_sequence_on_wire() {
        let rx = UdpSocket::bind("127.0.0.1:0").unwrap();
        rx.set_read_timeout(Some(Duration::from_secs(2))).unwrap();
        let addr = rx.local_addr().unwrap().to_string();
        let tx = UdpSocket::bind("127.0.0.1:0").unwrap();
        let mut s = st();
        s.apply(Event::Message(m(Source::Twitch, "1", "Kev", "hi")));
        write_chunk(&tx, &addr, 22, &s.grid, Duration::from_millis(1)).unwrap();
        let mut buf = [0u8; 1024];
        let mut got: Vec<(String, OscType)> = Vec::new();
        for _ in 0..18 {
            let n = rx.recv(&mut buf).unwrap();
            let (_, p) = rosc::decoder::decode_udp(&buf[..n]).unwrap();
            if let OscPacket::Message(msg) = p {
                got.push((msg.addr, msg.args[0].clone()));
            }
        }
        assert_eq!(got[0], ("/avatar/parameters/ArmChat_Ptr".into(), OscType::Int(0)));
        assert_eq!(got[17], ("/avatar/parameters/ArmChat_Ptr".into(), OscType::Int(23)));
        let codes: Vec<u8> = got[1..17]
            .iter()
            .map(|(_, a)| {
                let f = if let OscType::Float(f) = a { *f } else { panic!() };
                let v = (f * 127.0).round() as i32;
                (if v < 0 { v + 255 } else { v }) as u8
            })
            .collect();
        assert_eq!(codes, s.grid[22 * 16..23 * 16].to_vec());
        assert_eq!(codes[8], layout::MARK_TWITCH);
        assert_eq!(codes[9], b'K' + charset::ACCENT);
    }
}
