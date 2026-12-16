use std::collections::HashMap;
use std::time::Duration;

use tokio::io::{AsyncBufReadExt, AsyncWriteExt, BufReader};
use tokio::net::TcpStream;
use tokio::sync::mpsc::UnboundedSender;

use crate::hub::{ConnState, Detail, Event};
use crate::icons;
use crate::layout::{ChatMessage, Kind, Source};

#[derive(Debug, PartialEq)]
pub enum IrcEvent {
    Message(ChatMessage),
    Delete(String),
    ClearUser(String),
    ClearAll,
    Ping(String),
    Joined,
    Reconnect,
    Notice(String),
    Other,
}

fn unescape_tag(v: &str) -> String {
    let mut out = String::with_capacity(v.len());
    let mut it = v.chars();
    while let Some(c) = it.next() {
        if c == '\\' {
            match it.next() {
                Some('s') => out.push(' '),
                Some(':') => out.push(';'),
                Some('\\') => out.push('\\'),
                Some('r') => out.push('\r'),
                Some('n') => out.push('\n'),
                Some(o) => out.push(o),
                None => {}
            }
        } else {
            out.push(c);
        }
    }
    out
}

pub fn parse_line(line: &str) -> IrcEvent {
    let mut rest = line.trim_end_matches(['\r', '\n']);
    let mut tags: HashMap<&str, String> = HashMap::new();
    if let Some(r) = rest.strip_prefix('@') {
        let (t, r2) = r.split_once(' ').unwrap_or((r, ""));
        for kv in t.split(';') {
            let (k, v) = kv.split_once('=').unwrap_or((kv, ""));
            tags.insert(k, unescape_tag(v));
        }
        rest = r2;
    }
    let mut prefix = "";
    if let Some(r) = rest.strip_prefix(':') {
        let (p, r2) = r.split_once(' ').unwrap_or((r, ""));
        prefix = p;
        rest = r2;
    }
    let (head, trailing) = match rest.split_once(" :") {
        Some((h, t)) => (h, Some(t)),
        None => (rest, None),
    };
    let mut parts = head.split(' ');
    let cmd = parts.next().unwrap_or("");
    match cmd {
        "PING" => IrcEvent::Ping(trailing.unwrap_or("tmi.twitch.tv").to_string()),
        "RECONNECT" => IrcEvent::Reconnect,
        "366" => IrcEvent::Joined,
        "NOTICE" => IrcEvent::Notice(trailing.unwrap_or("").to_string()),
        "PRIVMSG" => {
            let login = prefix.split('!').next().unwrap_or("").to_string();
            let mut text = trailing.unwrap_or("").to_string();
            if let Some(a) = text.strip_prefix("\u{1}ACTION ") {
                text = a.trim_end_matches('\u{1}').to_string();
            }
            let name = tags.get("display-name").filter(|s| !s.is_empty()).cloned().unwrap_or_else(|| login.clone());
            let mut msg = ChatMessage::chat(Source::Twitch, tags.get("id").cloned(), login, name, text);
            msg.badges = badges_of(tags.get("badges").map(String::as_str).unwrap_or(""));
            if let Some(bits) = tags.get("bits").and_then(|b| b.parse::<u32>().ok()).filter(|b| *b > 0) {
                msg.kind = Kind::Bits(bits);
                msg.text = strip_cheermotes(&msg.text);
            }
            IrcEvent::Message(msg)
        }
        "USERNOTICE" => usernotice(&tags, trailing.unwrap_or("")),
        "CLEARMSG" => match tags.get("target-msg-id") {
            Some(id) => IrcEvent::Delete(id.clone()),
            None => IrcEvent::Other,
        },
        "CLEARCHAT" => match trailing {
            Some(u) if !u.is_empty() => IrcEvent::ClearUser(u.to_lowercase()),
            _ => IrcEvent::ClearAll,
        },
        _ => IrcEvent::Other,
    }
}

fn num(tags: &HashMap<&str, String>, key: &str) -> u32 {
    tags.get(key).and_then(|v| v.parse().ok()).unwrap_or(0)
}

fn strip_cheermotes(text: &str) -> String {
    text.split_whitespace()
        .filter(|w| {
            let letters = w.trim_end_matches(|c: char| c.is_ascii_digit());
            !(letters.len() < w.len() && !letters.is_empty() && letters.chars().all(|c| c.is_ascii_alphabetic()))
        })
        .collect::<Vec<_>>()
        .join(" ")
}

fn usernotice(tags: &HashMap<&str, String>, text: &str) -> IrcEvent {
    let login = tags.get("login").cloned().unwrap_or_default();
    let name = tags.get("display-name").filter(|s| !s.is_empty()).cloned().unwrap_or_else(|| login.clone());
    let plan = tags.get("msg-param-sub-plan").cloned().unwrap_or_default();
    let kind = match tags.get("msg-id").map(String::as_str).unwrap_or("") {
        "sub" | "resub" => Kind::Sub { months: num(tags, "msg-param-cumulative-months"), tier: plan },
        "giftpaidupgrade" | "anongiftpaidupgrade" | "primepaidupgrade" => Kind::Sub { months: 0, tier: plan },
        "subgift" | "anonsubgift" => {
            if tags.get("msg-param-community-gift-id").is_some_and(|v| !v.is_empty()) {
                return IrcEvent::Other;
            }
            let to = tags
                .get("msg-param-recipient-display-name")
                .or_else(|| tags.get("msg-param-recipient-user-name"))
                .cloned()
                .unwrap_or_default();
            Kind::SubGift { to }
        }
        "submysterygift" | "anonsubmysterygift" => Kind::MassGift { count: num(tags, "msg-param-mass-gift-count").max(1) },
        "raid" => Kind::Raid(num(tags, "msg-param-viewerCount")),
        "announcement" => Kind::Chat,
        _ => return IrcEvent::Other,
    };
    let mut msg = ChatMessage::chat(Source::Twitch, tags.get("id").cloned(), login.to_lowercase(), name, text.to_string());
    msg.kind = kind;
    IrcEvent::Message(msg)
}

pub fn badges_of(tag: &str) -> Vec<u8> {
    const ORDER: &[(&str, u8)] = &[
        ("broadcaster", icons::BROADCASTER),
        ("moderator", icons::MODERATOR),
        ("vip", icons::VIP),
        ("staff", icons::STAFF),
        ("admin", icons::STAFF),
        ("global_mod", icons::STAFF),
        ("partner", icons::VERIFIED),
        ("founder", icons::FOUNDER),
        ("subscriber", icons::SUBSCRIBER),
        ("artist-badge", icons::ARTIST),
        ("sub-gift-leader", icons::SUB_GIFTER),
        ("sub-gifter", icons::SUB_GIFTER),
        ("bits-leader", icons::BITS),
        ("bits", icons::BITS),
        ("premium", icons::PRIME),
        ("turbo", icons::TURBO),
    ];
    let names: Vec<&str> = tag.split(',').filter_map(|b| b.split('/').next()).filter(|b| !b.is_empty()).collect();
    let mut out: Vec<u8> = Vec::new();
    for (name, icon) in ORDER {
        if names.contains(name) && !out.contains(icon) {
            out.push(*icon);
        }
    }
    out
}

pub fn clean_channel(s: &str) -> String {
    let s = s.trim();
    let s = s.rsplit('/').next().unwrap_or(s);
    s.trim_start_matches('#').trim_start_matches('@').to_lowercase()
}

pub async fn run(channel: String, tx: UnboundedSender<Event>) {
    let channel = clean_channel(&channel);
    let mut backoff = 2u64;
    loop {
        let _ = tx.send(Event::Status(Source::Twitch, ConnState::Connecting, Detail::None));
        match session(&channel, &tx).await {
            Ok(()) => backoff = 2,
            Err(e) => {
                let _ = tx.send(Event::Status(Source::Twitch, ConnState::Error, e));
            }
        }
        tokio::time::sleep(Duration::from_secs(backoff)).await;
        backoff = (backoff * 2).min(60);
    }
}

async fn session(channel: &str, tx: &UnboundedSender<Event>) -> Result<(), Detail> {
    let stream = tokio::time::timeout(Duration::from_secs(10), TcpStream::connect("irc.chat.twitch.tv:6667"))
        .await
        .map_err(|_| Detail::Timeout)?
        .map_err(|e| Detail::ConnectFailed(e.to_string()))?;
    let (r, mut w) = stream.into_split();
    let seed = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.subsec_nanos()).unwrap_or(0);
    let nick = format!("justinfan{}", 10000 + seed % 80000);
    let hello = format!("CAP REQ :twitch.tv/tags twitch.tv/commands\r\nPASS SCHMOOPIIE\r\nNICK {nick}\r\nJOIN #{channel}\r\n");
    w.write_all(hello.as_bytes()).await.map_err(|e| Detail::Io(e.to_string()))?;
    let mut lines = BufReader::new(r).lines();
    loop {
        let line = tokio::time::timeout(Duration::from_secs(400), lines.next_line())
            .await
            .map_err(|_| Detail::NoData)?
            .map_err(|e| Detail::Io(e.to_string()))?;
        let Some(line) = line else {
            return Err(Detail::ServerClosed);
        };
        match parse_line(&line) {
            IrcEvent::Ping(p) => {
                w.write_all(format!("PONG :{p}\r\n").as_bytes()).await.map_err(|e| Detail::Io(e.to_string()))?;
            }
            IrcEvent::Joined => {
                let _ = tx.send(Event::Status(Source::Twitch, ConnState::Connected, Detail::Joined(format!("#{channel}"))));
            }
            IrcEvent::Reconnect => return Ok(()),
            IrcEvent::Notice(n) => {
                let _ = tx.send(Event::Status(Source::Twitch, ConnState::Error, Detail::Notice(n)));
            }
            IrcEvent::Message(m) => {
                let _ = tx.send(Event::Message(m));
            }
            IrcEvent::Delete(id) => {
                let _ = tx.send(Event::Delete(Source::Twitch, id));
            }
            IrcEvent::ClearUser(u) => {
                let _ = tx.send(Event::ClearUser(Source::Twitch, u));
            }
            IrcEvent::ClearAll => {
                let _ = tx.send(Event::ClearSource(Source::Twitch));
            }
            IrcEvent::Other => {}
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn privmsg_with_tags() {
        let l = "@badge-info=;color=#FF0000;display-name=Lukas_VR;id=abc-123;mod=0 :lukas_vr!lukas_vr@lukas_vr.tmi.twitch.tv PRIVMSG #nyrexfur :yo der beat ist krank\r\n";
        match parse_line(l) {
            IrcEvent::Message(m) => {
                assert_eq!(m.name, "Lukas_VR");
                assert_eq!(m.login, "lukas_vr");
                assert_eq!(m.text, "yo der beat ist krank");
                assert_eq!(m.id.as_deref(), Some("abc-123"));
                assert!(m.badges.is_empty());
            }
            o => panic!("{o:?}"),
        }
    }

    #[test]
    fn badges_in_order() {
        let l = "@badges=subscriber/12,moderator/1,premium/1;display-name=Kev;id=x :kev!kev@kev.tmi.twitch.tv PRIVMSG #x :hi";
        match parse_line(l) {
            IrcEvent::Message(m) => assert_eq!(m.badges, vec![icons::MODERATOR, icons::SUBSCRIBER, icons::PRIME]),
            o => panic!("{o:?}"),
        }
        assert_eq!(
            badges_of("broadcaster/1,subscriber/3000,sub-gifter/50"),
            vec![icons::BROADCASTER, icons::SUBSCRIBER, icons::SUB_GIFTER]
        );
        assert_eq!(badges_of("vip/1,bits/1000"), vec![icons::VIP, icons::BITS]);
        assert!(badges_of("").is_empty());
    }

    #[test]
    fn action_and_escaped_name() {
        let l = "@display-name=Mira\\sFox;id=1 :mira!mira@mira.tmi.twitch.tv PRIVMSG #x :\u{1}ACTION winkt\u{1}";
        match parse_line(l) {
            IrcEvent::Message(m) => {
                assert_eq!(m.name, "Mira Fox");
                assert_eq!(m.text, "winkt");
            }
            o => panic!("{o:?}"),
        }
    }

    #[test]
    fn text_with_colon() {
        let l = ":a!a@a.tmi.twitch.tv PRIVMSG #x :link: https://x.y :)";
        match parse_line(l) {
            IrcEvent::Message(m) => {
                assert_eq!(m.text, "link: https://x.y :)");
                assert_eq!(m.name, "a");
            }
            o => panic!("{o:?}"),
        }
    }

    #[test]
    fn moderation() {
        assert_eq!(parse_line("@login=bad;target-msg-id=xyz :tmi.twitch.tv CLEARMSG #x :spam"), IrcEvent::Delete("xyz".into()));
        assert_eq!(parse_line("@ban-duration=600 :tmi.twitch.tv CLEARCHAT #x :BadUser"), IrcEvent::ClearUser("baduser".into()));
        assert_eq!(parse_line(":tmi.twitch.tv CLEARCHAT #x"), IrcEvent::ClearAll);
        assert_eq!(parse_line("PING :tmi.twitch.tv"), IrcEvent::Ping("tmi.twitch.tv".into()));
        assert_eq!(parse_line(":justinfan1.tmi.twitch.tv 366 justinfan1 #x :End of /NAMES list"), IrcEvent::Joined);
    }

    #[test]
    fn channel_cleaning() {
        assert_eq!(clean_channel(" https://www.twitch.tv/NyrexFur "), "nyrexfur");
        assert_eq!(clean_channel("#NyrexFur"), "nyrexfur");
    }

    fn ev(line: &str) -> ChatMessage {
        match parse_line(line) {
            IrcEvent::Message(m) => m,
            o => panic!("{o:?}"),
        }
    }

    #[test]
    fn subs_gifts_raids_bits() {
        let m = ev("@display-name=Kev;login=kev;msg-id=resub;msg-param-cumulative-months=5;msg-param-sub-plan=1000;id=a :tmi.twitch.tv USERNOTICE #x :hype!");
        assert_eq!(m.kind, Kind::Sub { months: 5, tier: "1000".into() });
        assert_eq!(m.text, "hype!");
        assert_eq!(m.name, "Kev");
        let m = ev("@display-name=Mira;login=mira;msg-id=sub;msg-param-sub-plan=Prime :tmi.twitch.tv USERNOTICE #x");
        assert_eq!(m.kind, Kind::Sub { months: 0, tier: "Prime".into() });
        assert_eq!(m.text, "");
        let m = ev("@display-name=Zoe;login=zoe;msg-id=subgift;msg-param-recipient-display-name=Lukas :tmi.twitch.tv USERNOTICE #x");
        assert_eq!(m.kind, Kind::SubGift { to: "Lukas".into() });
        assert_eq!(
            parse_line(
                "@login=zoe;msg-id=subgift;msg-param-community-gift-id=123;msg-param-recipient-display-name=A :tmi.twitch.tv USERNOTICE #x"
            ),
            IrcEvent::Other
        );
        let m = ev("@display-name=Zoe;login=zoe;msg-id=submysterygift;msg-param-mass-gift-count=10 :tmi.twitch.tv USERNOTICE #x");
        assert_eq!(m.kind, Kind::MassGift { count: 10 });
        let m = ev("@display-name=Big;login=big;msg-id=raid;msg-param-viewerCount=42 :tmi.twitch.tv USERNOTICE #x");
        assert_eq!(m.kind, Kind::Raid(42));
        let m = ev("@bits=100;display-name=Kev;id=b :kev!kev@kev.tmi.twitch.tv PRIVMSG #x :Cheer100 nice set");
        assert_eq!(m.kind, Kind::Bits(100));
        assert_eq!(m.text, "nice set");
        assert_eq!(parse_line("@msg-id=ritual;login=a :tmi.twitch.tv USERNOTICE #x"), IrcEvent::Other);
    }
}
